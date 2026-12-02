import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/core/utils/destination_account_number.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';
import 'package:lazervault/core/widgets/bank_picker_sheet.dart';

import '../../../recipients/domain/entities/account_suggestion.dart';
import '../../../recipients/presentation/cubit/account_verification_cubit.dart';
import '../../../recipients/presentation/cubit/account_verification_state.dart';
import 'deposit_destination_choice.dart';

part 'deposit_typed_account_sheet_body.dart';

/// Adds a payout bank by ACCOUNT NUMBER FIRST, the same way send funds does.
///
/// # WHY THE NUMBER COMES FIRST
///
/// The previous version asked for the bank, then the number. That is the order
/// the data is stored in, not the order a person has it: someone reading an
/// account number off a phone screen knows the digits and often has to think
/// about which bank the number belongs to — and for the wallet banks (OPay,
/// PalmPay, Moniepoint) the number IS a phone number, so the bank is the part
/// they are least sure of. Asking for it first puts the hardest question
/// before the easiest.
///
/// So: type the number, we resolve the bank and the holder's name, and the
/// bank selector appears ONLY when resolution cannot answer, or when the
/// customer wants to overrule it. This is `add_recipient.dart`'s flow and the
/// resolution is literally the same cubit call, so the two cannot drift.
///
/// # THE NAME IS STILL THE POINT
///
/// A typed account is name-enquired here and the payout does not ask the
/// customer again, so a mistyped digit that lands on a real account becomes a
/// standing instruction to pay a stranger. Continue stays disabled until a
/// resolved name is on screen — that reading is the one human check in the
/// chain. (banking-service re-enquires at payout and refuses if the name no
/// longer matches this one, but it can only compare against what was confirmed
/// here.)
///
/// # TEN **OR ELEVEN** DIGITS
///
/// The old sheet hardcoded `length != 10`, so an 11-digit wallet number could
/// never be verified at all — the same defect send funds hit and fixed. Both
/// now use `isCompleteDestinationAccount`, the one shared rule.
class DepositTypedAccountSheet extends StatefulWidget {
  const DepositTypedAccountSheet({super.key, required this.cubit});

  final AccountVerificationCubit cubit;

  static Future<DepositDestinationChoice?> show(
    BuildContext context, {
    required AccountVerificationCubit cubit,
  }) {
    return showAppBottomSheet<DepositDestinationChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DepositTypedAccountSheet(cubit: cubit),
    );
  }

  @override
  State<DepositTypedAccountSheet> createState() =>
      _DepositTypedAccountSheetState();
}

class _DepositTypedAccountSheetState extends State<DepositTypedAccountSheet> {
  final _number = TextEditingController();
  Timer? _debounce;

  /// Candidate banks for the number typed, once it is complete.
  List<AccountSuggestion> _suggestions = const [];
  bool _resolving = false;

  /// The bank selector is HIDDEN until resolution fails or the customer asks
  /// for it. Revealing it up front would restore the bank-first flow this
  /// sheet exists to replace.
  bool _bankFieldRevealed = false;

  /// Set once a bank is settled — by auto-apply, by tapping a candidate, or by
  /// the manual picker.
  String? _bankCode;
  String? _bankName;

  @override
  void dispose() {
    _debounce?.cancel();
    _number.dispose();
    super.dispose();
  }

  String get _digits => destinationAccountDigits(_number.text);
  bool get _complete => isCompleteDestinationAccount(_number.text);

  void _onNumberChanged(String value) {
    _debounce?.cancel();
    setState(() {
      // Editing the number invalidates everything resolved from the old one.
      // Leaving a stale name on screen is how a customer confirms a holder
      // that belongs to a different account.
      _suggestions = const [];
      _bankCode = null;
      _bankName = null;
      _resolving = isCompleteDestinationAccount(value);
      if (!isCompleteDestinationAccount(value)) _bankFieldRevealed = false;
    });
    widget.cubit.reset();
    if (!isCompleteDestinationAccount(value)) return;
    // Debounced because each resolution fans out a name enquiry per candidate
    // bank; firing on every keystroke of the last digit would spend several
    // provider calls to answer the same question.
    _debounce = Timer(const Duration(milliseconds: 400), _resolve);
  }

  Future<void> _resolve() async {
    final typed = _digits;
    final found = await widget.cubit.suggestBanks(accountNumber: typed);
    if (!mounted || _digits != typed) return;

    // A LAZERVAULT MATCH IS NOT A BANK PAYOUT.
    //
    // A Lazervault receiving number is a real NUBAN at a partner bank, so the
    // name enquiry resolves it perfectly — and paying it out would send money
    // over NIBSS, with a fee, to land back in a wallet it never had to leave.
    // Keeping the naira in the wallet is already a FIRST-CLASS MODE on the
    // routing screen ("Sell to my Lazervault wallet", no transfer fee), so
    // offering it here as a bank would be the expensive way to pick the
    // cheaper option that is one tap away.
    final banks = found.where((s) => !s.isLazervault).toList(growable: false);

    setState(() {
      _suggestions = banks;
      _resolving = false;
      // Nothing resolved → the manual picker is the fallback, exactly as in
      // send funds.
      if (banks.isEmpty) _bankFieldRevealed = true;
    });

    // EXACTLY ONE → apply it. Asking someone to tap the single answer already
    // resolved is a step that cannot change the outcome.
    //
    // Deliberately NOT extended to several: different banks share an account
    // number and each resolves to a DIFFERENT holder, so taking the first
    // would silently aim the payout at the wrong person. Ambiguity is when a
    // human should choose. Either way the name is shown before Continue.
    if (banks.length == 1) _apply(banks.first);
  }

  void _apply(AccountSuggestion s) {
    setState(() {
      _bankCode = s.bankCode;
      _bankName = s.bankName;
      _suggestions = const [];
    });
    // Seed the cubit so the confirmed name comes from the same verification
    // path a manual pick would use, rather than from the suggestion alone.
    widget.cubit.verifyAccount(
      bankCode: s.bankCode,
      accountNumber: _digits,
      bankName: s.bankName,
    );
  }

  Future<void> _pickBank() async {
    final picked = await BankPickerSheet.show(context, country: 'NG');
    if (picked == null || !mounted) return;
    setState(() {
      _bankCode = picked['code'];
      _bankName = picked['name'];
      _suggestions = const [];
      _bankFieldRevealed = true;
    });
    if (_complete) {
      widget.cubit.verifyAccount(
        bankCode: _bankCode!,
        accountNumber: _digits,
        bankName: _bankName ?? '',
      );
    }
  }

  void _confirm(String resolvedName) {
    Navigator.of(context).pop(
      DepositDestinationChoice.typed(
        bankCode: _bankCode!,
        accountNumber: _digits,
        accountName: resolvedName,
        displayBank: _bankName ?? '',
        displayNumber: maskAccountNumber(_digits),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _buildSheet(context);
}
