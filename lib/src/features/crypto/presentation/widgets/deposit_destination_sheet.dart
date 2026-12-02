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
/// Linked banks first, because they carry the better assurance: Mono verified
/// the holder name and full account number at link time, and banking-service
/// re-resolves the id against the paying user at payout. A typed account is
/// name-enquired once and never checked again, which is why it sits behind a
/// separate entry AND an operator switch.
class DepositDestinationSheet extends StatelessWidget {
  const DepositDestinationSheet({
    super.key,
    required this.openBanking,
    required this.verification,
    required this.allowTypedAccount,
  });

  final OpenBankingCubit openBanking;
  final AccountVerificationCubit verification;

  /// Mirrors crypto.deposit_routing.allow_unlinked_nuban. When false the typed
  /// entry is ABSENT rather than disabled: the server refuses it outright, so
  /// offering a greyed row would invite a customer to find out why.
  final bool allowTypedAccount;

  static Future<DepositDestinationChoice?> show(
    BuildContext context, {
    required OpenBankingCubit openBanking,
    required AccountVerificationCubit verification,
    required bool allowTypedAccount,
  }) {
    return showAppBottomSheet<DepositDestinationChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DepositDestinationSheet(
        openBanking: openBanking,
        verification: verification,
        allowTypedAccount: allowTypedAccount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      // CAPPED AT 90% OF THE SCREEN.
      //
      // isScrollControlled lets a sheet grow to the full height, and with a
      // long list of linked banks this one did — arriving at the very top of
      // the screen with no ground visible above it, which reads as a page
      // that has replaced the screen rather than a sheet over it. Leaving a
      // tenth of the screen uncovered keeps the thing behind it visible, so
      // the sheet still looks dismissable and tapping away is discoverable.
      //
      // A MAXIMUM, not a fixed height: a sheet with two banks in it should
      // still be short. Only the long case is capped.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: const Color(0xFF14121C),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  builder: (context, state) => _accounts(context, state),
                ),
              ),
            ),
            if (allowTypedAccount) ...[
              SizedBox(height: 8.h),
              _typedEntry(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _accounts(BuildContext context, OpenBankingState state) {
    if (state is OpenBankingLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (state is! LinkedAccountsLoaded) {
      // Not an error state: the sheet can be opened before the fetch lands, and
      // the typed entry below (when allowed) is still usable.
      return _empty(
        'We could not read your linked banks just now.',
        allowTypedAccount
            ? 'You can still send to another bank below.'
            : 'Pull down on the previous screen to try again.',
      );
    }
    // ACTIVE ACCOUNTS ONLY. An inactive or reauthorize-pending link is refused
    // by banking-service at payout (LINKED_ACCOUNT_INACTIVE), so offering one
    // here would store an instruction guaranteed to fail — after the crypto
    // has already been sold.
    final usable = state.accounts.where((a) => a.isActive).toList();
    if (usable.isEmpty) {
      // A DEAD END IS NOT AN EMPTY STATE, and the two cases are genuinely
      // different, so they are worded differently.
      //
      // WHY THERE IS NO "LINK A BANK" BUTTON HERE. Linking runs a
      // virtual-account gate and a CONNECTION-FEE consent before Mono Connect
      // (showBankConnectionFeeNotice — the chokepoint every link flow on the
      // platform shares). Reimplementing that in this sheet would be a second
      // copy of a fee-bearing flow, which is the duplication root CLAUDE.md
      // forbids; and the one screen that owns it needs a funding account this
      // sheet does not have. So the copy names the exact path instead of
      // telling the customer to go and find a screen.
      return _empty(
        'You have no linked bank yet.',
        allowTypedAccount
            ? 'Use “Send to another bank” below to enter an account number, '
                'or link a bank first from Withdraw → Link a bank.'
            : 'Link one from Withdraw → Link a bank, then come back here. '
                'Only linked banks can receive these payouts.',
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: usable.length,
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (_, i) => _accountRow(context, usable[i]),
    );
  }

  Widget _accountRow(BuildContext context, LinkedBankAccount account) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => Navigator.of(context).pop(
        DepositDestinationChoice.linked(
          linkedAccountId: account.id,
          accountName: account.accountName,
          displayBank: account.bankName,
          displayNumber: maskAccountNumber(account.accountNumber),
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(Icons.account_balance_rounded,
                size: 18.sp, color: const Color(0xFF9F7AEA)),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(account.bankName,
                      style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                  SizedBox(height: 2.h),
                  Text(
                    '${account.accountName} · '
                    '${maskAccountNumber(account.accountNumber)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        color: Colors.white.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 20.sp, color: Colors.white.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }

  Widget _typedEntry(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () async {
        final choice = await DepositTypedAccountSheet.show(
          context,
          cubit: verification,
        );
        if (choice != null && context.mounted) {
          Navigator.of(context).pop(choice);
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Icon(Icons.add_circle_outline_rounded,
                size: 18.sp, color: const Color(0xFF9F7AEA)),
            SizedBox(width: 12.w),
            Text('Send to another bank',
                style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF9F7AEA))),
          ],
        ),
      ),
    );
  }

  Widget _empty(String title, String hint) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 18.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          SizedBox(height: 4.h),
          Text(hint,
              style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  height: 1.4,
                  color: Colors.white.withValues(alpha: 0.6))),
        ],
      ),
    );
  }
}
