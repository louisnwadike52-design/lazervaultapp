import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';
import 'package:lazervault/core/widgets/bank_picker_sheet.dart';

import '../../../recipients/presentation/cubit/account_verification_cubit.dart';
import '../../../recipients/presentation/cubit/account_verification_state.dart';
import 'deposit_destination_choice.dart';

/// Collects a bank and an account number, resolves the holder's name, and
/// returns the destination only once that name is on screen.
///
/// THE NAME IS THE POINT OF THIS SHEET. A typed account is name-enquired ONCE,
/// here, and the payout does not ask the customer again — so a digit typed
/// wrong that happens to be a real account becomes a standing instruction to
/// pay a stranger. The Continue button stays disabled until a name has been
/// resolved and shown, which is the only moment the customer can catch it.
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
  final TextEditingController _number = TextEditingController();
  String? _bankCode;
  String? _bankName;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _verifyIfReady() {
    final code = _bankCode;
    // Ten digits is the NUBAN length; enquiring on fewer spends a provider
    // call on an answer that cannot be right.
    if (code == null || _number.text.trim().length != 10) return;
    widget.cubit.verifyAccount(
      bankCode: code,
      accountNumber: _number.text.trim(),
      bankName: _bankName ?? '',
    );
  }

  Future<void> _pickBank() async {
    final picked = await BankPickerSheet.show(context, country: 'NG');
    if (picked == null || !mounted) return;
    setState(() {
      _bankCode = picked['code'];
      _bankName = picked['name'];
    });
    _verifyIfReady();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.cubit,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: const Color(0xFF14121C),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Send to another bank',
                  style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              SizedBox(height: 6.h),
              Text(
                'We check the account name once, now. The payout will not ask '
                'you again, so make sure the name below is who you mean.',
                style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: 0.6)),
              ),
              SizedBox(height: 16.h),
              _field(
                label: _bankName ?? 'Choose a bank',
                onTap: _pickBank,
                chosen: _bankName != null,
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _number,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                onChanged: (_) {
                  setState(() {});
                  _verifyIfReady();
                },
                style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Account number',
                  hintStyle: GoogleFonts.inter(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.35)),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              BlocBuilder<AccountVerificationCubit, AccountVerificationState>(
                builder: (context, state) => _resolution(state),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required VoidCallback onTap,
    required bool chosen,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      color: chosen
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.35))),
            ),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 20.sp, color: Colors.white.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }

  /// The resolution area: a spinner, the resolved name with Continue, or the
  /// provider's own refusal. Continue exists ONLY in the resolved case.
  Widget _resolution(AccountVerificationState state) {
    if (state is AccountVerificationLoading) {
      return Row(children: [
        SizedBox(
            width: 14.w,
            height: 14.w,
            child: const CircularProgressIndicator(strokeWidth: 2)),
        SizedBox(width: 10.w),
        Text('Checking the account…',
            style: GoogleFonts.inter(
                fontSize: 12.sp, color: Colors.white.withValues(alpha: 0.6))),
      ]);
    }
    if (state is AccountVerificationFailure) {
      return Text(
        state.userMessage.trim().isNotEmpty
            ? state.userMessage
            : 'We could not check that account.',
        style: GoogleFonts.inter(
            fontSize: 12.sp, height: 1.4, color: const Color(0xFFFF8A80)),
      );
    }
    if (state is AccountVerificationSuccess) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(state.accountName,
              style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          SizedBox(height: 2.h),
          Text('${state.bankName} · ${maskAccountNumber(state.accountNumber)}',
              style: GoogleFonts.inter(
                  fontSize: 12.sp, color: Colors.white.withValues(alpha: 0.6))),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              onPressed: () => Navigator.of(context).pop(
                DepositDestinationChoice.typed(
                  bankCode: state.bankCode,
                  accountNumber: state.accountNumber,
                  accountName: state.accountName,
                  displayBank: state.bankName,
                  displayNumber: maskAccountNumber(state.accountNumber),
                ),
              ),
              child: Text('Use this account',
                  style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
