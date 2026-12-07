import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

import '../../../open_banking/cubit/open_banking_cubit.dart';
import '../../../open_banking/cubit/open_banking_state.dart';
import '../../../open_banking/domain/entities/linked_bank_account.dart';
import '../../../recipients/presentation/cubit/account_verification_cubit.dart';
import 'deposit_destination_choice.dart';
import 'deposit_typed_account_sheet.dart';

/// Chooses where a routed deposit's naira goes.
///
/// # ONE LIST OF TILES, NOT A LIST PLUS A STRAY LINK
///
/// This sheet used to render linked banks as rows and then put "Send to
/// another bank" at the very bottom as a bare text link. With no linked banks
/// — which is most people, since linking is a separate fee-bearing flow — the
/// result was a near-empty sheet with one faint purple line stranded at the
/// foot of the screen, far from the explanation of what it was for.
///
/// Two layout faults made it worse, and both are fixed here:
///
///  1. `_empty()`'s inner Column was left at the default MainAxisSize.max, so
///     inside the Flexible it expanded to the 90% cap and the sheet filled the
///     screen with blank space whatever it actually contained.
///  2. The add entry sat OUTSIDE the scrollable, pinned under it, so it read
///     as a footer rather than as one of the choices.
///
/// Now every destination — linked, already-added, or new — is a tile of the
/// same shape in one scrolling list, and the sheet is as tall as its content.
///
/// # WHAT IS OFFERED, AND IN WHAT ORDER
///
/// Linked banks first: Mono verified the holder at link time and
/// banking-service re-resolves the id against the paying user at payout.
/// Accounts added by number come second — name-enquired when added and
/// re-enquired at every payout, but never tied to the customer's identity the
/// way a Mono link is. The "add" tile is last because it is the only one that
/// is not already a usable answer.
class DepositDestinationSheet extends StatelessWidget {
  const DepositDestinationSheet({
    super.key,
    required this.openBanking,
    required this.verification,
    required this.allowTypedAccount,
    this.knownTyped = const [],
    this.selected,
  });

  final OpenBankingCubit openBanking;
  final AccountVerificationCubit verification;

  /// Mirrors crypto.deposit_routing.allow_unlinked_nuban. When false the typed
  /// tile is ABSENT rather than disabled: the server refuses it outright, so
  /// offering a greyed row would invite a customer to find out why.
  final bool allowTypedAccount;

  /// Accounts this customer has ALREADY added by number, so they are picked
  /// rather than retyped.
  ///
  /// Derived from their own stored routing preferences — the default and any
  /// per-asset override — because that is where typed destinations already
  /// live. Deliberately NOT their saved-payee book: that is people they SEND
  /// money to, and this is a standing instruction for money arriving, so
  /// offering a friend's account as a one-tap destination would be a hazard
  /// rather than a convenience.
  final List<DepositDestinationChoice> knownTyped;

  /// The destination currently in force, ticked so the sheet answers "where is
  /// it going now?" without the customer having to remember.
  final DepositDestinationChoice? selected;

  static Future<DepositDestinationChoice?> show(
    BuildContext context, {
    required OpenBankingCubit openBanking,
    required AccountVerificationCubit verification,
    required bool allowTypedAccount,
    List<DepositDestinationChoice> knownTyped = const [],
    DepositDestinationChoice? selected,
  }) {
    return showAppBottomSheet<DepositDestinationChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DepositDestinationSheet(
        openBanking: openBanking,
        verification: verification,
        allowTypedAccount: allowTypedAccount,
        knownTyped: knownTyped,
        selected: selected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      // A MAXIMUM, not a height. A sheet with two banks in it should still be
      // short; only the long case is capped, so the ground stays visible above
      // it and tapping away remains discoverable.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 20.h),
        decoration: BoxDecoration(
          color: const Color(0xFF14121C),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 14.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            Text('Where should the money go?',
                style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
            SizedBox(height: 6.h),
            Text(
              'We sell the coin as it arrives and send the naira here. '
              'The transfer fee comes out of the proceeds.',
              style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  height: 1.4,
                  color: Colors.white.withValues(alpha: 0.6)),
            ),
            SizedBox(height: 16.h),
            Flexible(
              child: BlocProvider.value(
                value: openBanking,
                child: BlocBuilder<OpenBankingCubit, OpenBankingState>(
                  builder: (context, state) => _list(context, state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One scrolling list carrying every choice, so the add tile travels with
  /// the banks instead of being pinned to the floor.
  Widget _list(BuildContext context, OpenBankingState state) {
    final children = <Widget>[];

    if (state is OpenBankingLoading) {
      children.add(Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: const Center(child: CircularProgressIndicator()),
      ));
    } else {
      // ACTIVE ACCOUNTS ONLY. An inactive or reauthorize-pending link is
      // refused by banking-service at payout (LINKED_ACCOUNT_INACTIVE), so
      // offering one would store an instruction guaranteed to fail — after the
      // crypto has already been sold.
      final linked = state is LinkedAccountsLoaded
          ? state.accounts.where((a) => a.isActive).toList()
          : const <LinkedBankAccount>[];

      if (linked.isNotEmpty) {
        children
          ..add(_sectionLabel('Your linked banks'))
          ..addAll(_spaced(linked.map((a) => _linkedTile(context, a))));
      }

      if (knownTyped.isNotEmpty) {
        children
          ..add(_sectionLabel(linked.isEmpty
              ? 'Accounts you have added'
              : 'Added by account number'))
          ..addAll(_spaced(knownTyped.map((c) => _typedTile(context, c))));
      }

      if (linked.isEmpty && knownTyped.isEmpty) {
        children.add(_nothingYet(state));
      }
    }

    if (allowTypedAccount) {
      children
        ..add(SizedBox(height: 4.h))
        ..add(_addTile(context));
    }

    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      children: children,
    );
  }

  Iterable<Widget> _spaced(Iterable<Widget> tiles) sync* {
    for (final t in tiles) {
      yield t;
      yield SizedBox(height: 8.h);
    }
  }

  Widget _sectionLabel(String text) => Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Text(text.toUpperCase(),
            style: GoogleFonts.inter(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Colors.white.withValues(alpha: 0.45))),
      );

  Widget _linkedTile(BuildContext context, LinkedBankAccount account) {
    final choice = DepositDestinationChoice.linked(
      linkedAccountId: account.id,
      accountName: account.accountName,
      displayBank: account.bankName,
      displayNumber: maskAccountNumber(account.accountNumber),
    );
    return _tile(
      context,
      icon: Icons.account_balance_rounded,
      title: account.bankName,
      subtitle: '${account.accountName} · '
          '${maskAccountNumber(account.accountNumber)}',
      badge: 'Linked',
      isSelected: selected?.linkedAccountId == account.id,
      onTap: () => Navigator.of(context).pop(choice),
    );
  }

  Widget _typedTile(BuildContext context, DepositDestinationChoice c) {
    return _tile(
      context,
      icon: Icons.account_balance_wallet_rounded,
      title: c.displayBank.isNotEmpty ? c.displayBank : 'Bank account',
      subtitle: '${c.accountName} · ${c.displayNumber}',
      isSelected: selected?.accountNumber != null &&
          selected?.accountNumber == c.accountNumber,
      onTap: () => Navigator.of(context).pop(c),
    );
  }

  Widget _addTile(BuildContext context) {
    return _tile(
      context,
      icon: Icons.add_rounded,
      title: 'Add a bank by account number',
      subtitle: 'We find the bank and confirm the name',
      accentTitle: true,
      onTap: () async {
        final choice = await DepositTypedAccountSheet.show(
          context,
          cubit: verification,
        );
        if (choice != null && context.mounted) {
          Navigator.of(context).pop(choice);
        }
      },
    );
  }

  /// Every row in this sheet, so a bank and the add action read as the same
  /// kind of thing — which is the point of the redesign.
  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
    bool isSelected = false,
    bool accentTitle = false,
  }) {
    const accent = Color(0xFF9F7AEA);
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: isSelected
              ? Border.all(color: accent.withValues(alpha: 0.5))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18.sp, color: accent),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: accentTitle ? accent : Colors.white)),
                      ),
                      if (badge != null) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(badge,
                              style: GoogleFonts.inter(
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.6))),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: Colors.white.withValues(alpha: 0.6))),
                ],
              ),
            ),
            Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                size: 20.sp,
                color: isSelected
                    ? accent
                    : Colors.white.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }

  /// Shown only when there is genuinely nothing to pick yet.
  ///
  /// MainAxisSize.min, which the version this replaces omitted — inside the
  /// Flexible above, a default-max Column expanded to the 90% cap and produced
  /// the screen-height sheet of blank space this redesign was reported for.
  ///
  /// There is no "link a bank" button here on purpose: linking runs a
  /// virtual-account gate and a CONNECTION-FEE consent before Mono Connect,
  /// and reimplementing that would be a second copy of a fee-bearing flow. The
  /// copy names the path instead.
  Widget _nothingYet(OpenBankingState state) {
    final unreadable = state is! LinkedAccountsLoaded;
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              unreadable
                  ? 'We could not read your linked banks just now.'
                  : 'No bank account yet.',
              style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          SizedBox(height: 4.h),
          Text(
            allowTypedAccount
                ? 'Add one below with just the account number, and we will find '
                    'the bank and confirm the name. You can also link a bank '
                    'from Withdraw → Link a bank.'
                : 'Link one from Withdraw → Link a bank, then come back here. '
                    'Only linked banks can receive these payouts.',
            style: GoogleFonts.inter(
                fontSize: 12.sp,
                height: 1.4,
                color: Colors.white.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
