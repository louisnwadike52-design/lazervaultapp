import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lazervault/src/features/crypto_pay/domain/crypto_quote_preview.dart';
import 'package:lazervault/src/features/crypto_pay/presentation/crypto_coverage_dialog.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

/// WHAT WILL BE SOLD, AT WHAT RATE, AND WHAT FINISHES THE JOB.
///
/// Shown on Continue, before the PIN pad, for every service that takes crypto.
/// It answers the three questions a customer has at that moment and could not
/// previously answer at all:
///
///   * what rate am I converting at?
///   * how much of my coin does that cost?
///   * will any of my naira be used, and how much?
///
/// ## Why it is shown even when the coin covers it
///
/// The earlier dialog appeared only when the coin was SHORT, so a customer
/// paying entirely from crypto — the ordinary case — went from Continue
/// straight to the PIN pad having never seen a rate. Selling an asset without
/// being shown its price is not something a customer should have to accept,
/// and it is not what any exchange does.
///
/// ## Why the figures carry a caveat
///
/// They are derived from a price snapshot. The binding rate comes from the
/// exchange when the conversion runs and WILL differ, in both directions.
/// Stating that beside the numbers is the standard for this product; burying
/// it, or omitting it and charging something else, is how a correct payment
/// still feels like a bait and switch.
Future<CoverageChoice> showCryptoConversionSheet(
  BuildContext context, {
  required CryptoQuotePreview preview,
  required CryptoCoverage coverage,

  /// The floor, in kobo, so the sheet can NAME it. A limit the customer is
  /// told about without its number is not a limit they can act on.
  int minFiatMinor = 0,

  /// Whether this surface's amount can actually be edited.
  ///
  /// FALSE FOR A FIXED PRICE, and three surfaces have one: a cable package, a
  /// data plan and a tagged invoice total. Offering "Change amount" there
  /// would name an action the customer cannot take — the same defect as the
  /// missing button, pointing the other way. The copy drops the suggestion
  /// too, rather than telling them to do something impossible.
  bool canChangeAmount = false,

  /// Whether the naira wallet alone covers the WHOLE amount — relevant ONLY on
  /// the below-minimum sheet, where the crypto is too small to sell and paying
  /// from the wallet is the fallback. assessCoverage returns belowMinimum
  /// BEFORE it checks the wallet, so this is the one coverage fact the enum
  /// cannot carry. When false, "Pay from wallet" is a dead end (PIN then a
  /// server refusal), so the sheet offers a plain exit and points at the only
  /// move that can work — raising the amount — instead.
  bool walletCoversAmount = false,
}) async {
  final short = coverage == CryptoCoverage.insufficient;
  // The wallet alone is enough. Said BEFORE the PIN, because under the
  // `shortfall` fund mode the server refuses this after it — which is how a
  // customer came to see "Transfer Failed" on a transfer that had neither
  // failed nor charged them.
  final walletCovers = coverage == CryptoCoverage.walletAlreadyCovers;
  // TOO SMALL TO CONVERT. The server refuses this with `below_minimum`, but
  // only after a coin, a split and a PIN — so the rule is stated here, and
  // there is no Confirm to press.
  final belowMin = coverage == CryptoCoverage.belowMinimum;
  final result = await showAppBottomSheet<CoverageChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // A DELIBERATE DECISION, so it does not close by accident. Tapping outside
    // would read as "no" on a screen whose whole purpose is an explicit yes,
    // and the customer has already pressed Continue once.
    isDismissible: false,
    enableDrag: false,
    builder: (ctx) => _ConversionSheet(
        preview: preview,
        short: short,
        walletCovers: walletCovers,
        belowMin: belowMin,
        minFiatMinor: minFiatMinor,
        canChangeAmount: canChangeAmount,
        walletCoversAmount: walletCoversAmount),
  );
  // A sheet closed by the system back gesture is a cancellation, never a yes.
  return result ?? CoverageChoice.cancel;
}

const _brand = Color.fromARGB(255, 78, 3, 208);
const _ink = Color(0xFF111827);
const _muted = Color(0xFF6B7280);
const _faint = Color(0xFF9CA3AF);
const _danger = Color(0xFFD92D20);

String _naira(int minor) {
  final major = (minor / 100).toStringAsFixed(2);
  return '₦${major.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+\.)'),
    (m) => '${m[1]},',
  )}';
}

class _ConversionSheet extends StatelessWidget {
  const _ConversionSheet({
    required this.preview,
    required this.short,
    this.walletCovers = false,
    this.belowMin = false,
    this.minFiatMinor = 0,
    this.canChangeAmount = false,
    this.walletCoversAmount = false,
  });

  final CryptoQuotePreview preview;
  final bool short;

  /// The wallet alone already covers the payment. Not a failure and not a
  /// blocker — an informed choice, because converting is optional here.
  final bool walletCovers;

  /// The payment is under the floor a sell requires.
  final bool belowMin;

  /// That floor, in kobo.
  final int minFiatMinor;

  /// Whether the caller owns an editable amount to send the customer back to.
  final bool canChangeAmount;

  /// Below-min only: whether the naira wallet alone covers the whole amount.
  /// When false, "Pay from wallet" cannot succeed, so it is not offered.
  final bool walletCoversAmount;

  @override
  Widget build(BuildContext context) {
    final coin = preview.label;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Icon(
                  belowMin
                      ? Icons.do_not_disturb_on_outlined
                      : short
                          ? Icons.error_outline_rounded
                          : walletCovers
                              ? Icons.account_balance_wallet_outlined
                              : Icons.swap_horiz_rounded,
                  size: 20.sp,
                  // Not danger red: nothing is wrong. A red sheet here reads
                  // as a failure, which is the exact misreading this fixes.
                  // Not danger for belowMin either: a floor is a rule, not a
                  // fault, and nothing has gone wrong for the customer.
                  color: short ? _danger : _brand,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    belowMin
                        ? 'Too small to pay with $coin'
                        : short
                            ? '$coin is not enough'
                            : walletCovers
                                ? 'Your wallet already covers this'
                                : 'Paying with $coin',
                    style: GoogleFonts.inter(
                      fontSize: 16.5.sp,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),

            // THE RATE, FIRST. It is the number the customer came here for.
            if (preview.unitPriceMinor != null)
              _Row(
                label: 'Rate',
                value: '1 $coin ≈ ${_naira(preview.unitPriceMinor!.round())}',
              ),
            if (preview.sellQuantity != null && !short && !belowMin)
              _Row(
                label: 'You sell',
                value: '≈ ${preview.sellQuantity} $coin',
              ),

            Divider(height: 20.h, color: const Color(0xFFF3F4F6)),

            // THE SPLIT. Both legs are named when both are used, so "primary"
            // and "secondary" on the receipt afterwards are not a surprise.
            _Row(
              label: preview.isSplit ? 'From $coin' : 'Paying',
              value: _naira(preview.fromCryptoMinor),
              strong: !preview.isSplit,
            ),
            if (preview.isSplit)
              _Row(
                label: 'From your wallet',
                value: _naira(preview.fromWalletMinor),
              ),
            if (preview.isSplit) SizedBox(height: 2.h),
            _Row(
              label: 'Total',
              value: _naira(preview.amountMinor),
              strong: true,
            ),

            SizedBox(height: 12.h),
            if (belowMin && walletCoversAmount)
              Text(
                minFiatMinor > 0
                    ? 'Paying with crypto starts at ${_naira(minFiatMinor)}, '
                        'and this payment is ${_naira(preview.amountMinor)}. '
                        'There is nothing small enough to sell, so pay from '
                        'your wallet instead'
                        '${canChangeAmount ? ' or raise the amount.' : '.'}'
                    : 'This payment is too small to fund by selling $coin. '
                        'Pay from your wallet instead'
                        '${canChangeAmount ? ', or raise the amount.' : '.'}',
                style: GoogleFonts.inter(
                    fontSize: 12.5.sp, height: 1.45, color: _muted),
              )
            else if (belowMin)
              // Below the floor AND the wallet cannot cover it either, so there
              // is no way to pay this as it stands — do NOT promise "pay from
              // your wallet", which would dead-end at the PIN with a refusal.
              // The only move that can work is raising the amount so the crypto
              // clears the floor; on a fixed-price surface there is none, so say
              // to add naira.
              Text(
                minFiatMinor > 0
                    ? 'Paying with crypto starts at ${_naira(minFiatMinor)}, '
                        'and this payment is ${_naira(preview.amountMinor)} — '
                        'too small to sell $coin, and your wallet does not have '
                        'enough to cover it either. '
                        '${canChangeAmount ? 'Raise the amount, or add naira to your wallet.' : 'Add naira to your wallet to continue.'}'
                    : 'This payment is too small to fund by selling $coin, and '
                        'your wallet cannot cover it either. '
                        '${canChangeAmount ? 'Raise the amount, or add naira to your wallet.' : 'Add naira to your wallet to continue.'}',
                style: GoogleFonts.inter(
                    fontSize: 12.5.sp, height: 1.45, color: _muted),
              )
            else if (walletCovers)
              Text(
                'Your wallet has enough for this payment on its own, so you '
                'do not have to sell any $coin. Continue to pay with $coin '
                'anyway, or go back to pay from your wallet.',
                style: GoogleFonts.inter(
                    fontSize: 12.5.sp, height: 1.45, color: _muted),
              )
            else if (short)
              Text(
                'Your $coin is worth about ${_naira(preview.coinValueMinor)} '
                'and your wallet cannot cover the remaining '
                '${_naira(preview.amountMinor - preview.fromCryptoMinor)}. '
                'Pick a coin with more in it, or go back and change the '
                'amount.',
                style: GoogleFonts.inter(
                    fontSize: 12.5.sp, height: 1.45, color: _muted),
              )
            else if (preview.isSplit)
              Text(
                'Your $coin does not cover all of this, so the remaining '
                '${_naira(preview.fromWalletMinor)} comes from your wallet '
                'when the payment runs.',
                style: GoogleFonts.inter(
                    fontSize: 12.5.sp, height: 1.45, color: _muted),
              ),

            SizedBox(height: 10.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 13.sp, color: _faint),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    // THE CAVEAT, BESIDE THE NUMBERS. Crypto prices move
                    // between this screen and the conversion; the exchange
                    // sets the binding rate. Said plainly rather than in
                    // small print nobody reads.
                    preview.stale
                        ? 'We could not refresh the price just now, so this '
                            'rate may be out of date. The final amounts are '
                            'set by the exchange when the payment runs.'
                        : 'This rate is indicative. Crypto prices move, so '
                            'the final amount of $coin sold is set by the '
                            'exchange when the payment runs.',
                    style: GoogleFonts.inter(
                        fontSize: 11.sp, height: 1.4, color: _faint),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // BELOW THE FLOOR: NO CONFIRM, AND NO 'CHANGE COIN'.
            //
            // The floor is in NAIRA, so it is the same for every asset — a coin
            // picker here would send the customer round a loop that cannot end
            // anywhere different. The only two real moves are to pay the way
            // that works, or to leave.
            //
            // `cancel` is the choice that returns to paying from the wallet:
            // confirm_crypto_payment treats it as backing out of crypto, which
            // is exactly what the primary button here promises.
            if (belowMin)
              // BOTH WAYS FORWARD GET A BUTTON.
              //
              // The copy above has always named two — "pay from your wallet
              // instead, or change the amount" — and only the first had one,
              // so a customer who wanted to pay with crypto was offered a
              // single button that quietly abandoned it. The floor is a rule
              // about the AMOUNT, so raising the amount is the move that makes
              // crypto work; naming an option and then not offering it is how
              // a dead end reads as a refusal.
              //
              // "Change amount" is the PRIMARY and sits on the right: it is
              // the one that keeps the customer's actual choice alive. Paying
              // from the wallet is still one tap, just no longer the only one.
              Row(
                children: [
                  Expanded(
                    // "Pay from wallet" ONLY when the wallet can actually cover
                    // the whole amount — otherwise it dead-ends at a PIN-then-
                    // refusal, so the slot becomes a plain "Go back" exit (the
                    // Row must never collapse to nothing, which it would if this
                    // button were simply dropped on a fixed-price surface).
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(
                          walletCoversAmount
                              ? CoverageChoice.payFromWallet
                              : CoverageChoice.cancel),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        side: const BorderSide(color: Color(0xFFD1D5DB)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: Text(walletCoversAmount ? 'Pay from wallet' : 'Go back',
                          style: GoogleFonts.inter(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF111827))),
                    ),
                  ),
                  // ONLY WHERE IT LEADS SOMEWHERE. Three surfaces price the
                  // payment themselves — a cable package, a data plan, a
                  // tagged invoice — and on those the customer cannot change
                  // the amount at all. Offering the button there would name an
                  // action they cannot take, which is the same defect as the
                  // missing button pointing the other way.
                  if (canChangeAmount) ...[
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context)
                            .pop(CoverageChoice.changeAmount),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brand,
                          padding: EdgeInsets.symmetric(vertical: 13.h),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r)),
                        ),
                        child: Text('Change amount',
                            style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                    ),
                  ],
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.of(context).pop(CoverageChoice.pickAnother),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        side: const BorderSide(color: Color(0xFFD1D5DB)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: Text('Change coin',
                          style: GoogleFonts.inter(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                              color: _ink)),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    // NO "CONTINUE" WHEN THERE IS NOTHING TO CONTINUE TO.
                    //
                    // When neither the coin nor the wallet covers it, the
                    // payment cannot run. Offering a confirm button would be a
                    // refusal with extra steps — and a tap that spends a PIN
                    // attempt to learn what this sheet already said.
                    child: short
                        ? OutlinedButton(
                            onPressed: () => Navigator.of(context)
                                .pop(CoverageChoice.cancel),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 13.h),
                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r)),
                            ),
                            child: Text('Go back',
                                style: GoogleFonts.inter(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: _ink)),
                          )
                        : ElevatedButton(
                            onPressed: () => Navigator.of(context)
                                .pop(CoverageChoice.proceed),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _brand,
                              padding: EdgeInsets.symmetric(vertical: 13.h),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r)),
                            ),
                            child: Text('Confirm',
                                style: GoogleFonts.inter(
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                  ),
                ],
              ),
            SizedBox(height: 4.h),
            Center(
              child: TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(CoverageChoice.cancel),
                child: Text('Cancel',
                    style: GoogleFonts.inter(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w500,
                        color: _muted)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.inter(fontSize: 12.5.sp, color: _muted)),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: strong ? 14.sp : 13.sp,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
                color: _ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
