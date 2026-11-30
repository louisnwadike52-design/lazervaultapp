part of 'crypto_screen.dart';

/// The Crypto Tools entry for deposit routing.
///
/// A top-level function in a part file rather than another method on
/// _CryptoScreenState: crypto_screen.dart is already 2,900+ lines, and the
/// guidance is that a file comes out of an edit no longer than it went in. The
/// part shares this library's imports and private scope, so the compiled
/// program is identical to inlining it (CLAUDE.md §4, Dart).
///
/// Returns an EMPTY widget when the gate is off rather than a disabled card.
/// crypto-service refuses to route for a customer it has not enabled, so a
/// greyed card would invite someone to find out why — and the gate defaults
/// OFF, so a settings poll that failed leaves the card absent, which is the
/// safe direction for a control that authorises unattended payouts.
Widget cryptoDepositRoutingCard(BuildContext context) {
  if (!cryptoDepositRoutingVisible(context)) {
    return const SizedBox.shrink();
  }
  return GestureDetector(
    onTap: () => Get.to(() => const DepositRoutingScreen()),
    child: Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child:
                Icon(Icons.call_split_rounded, color: Colors.teal, size: 24.sp),
          ),
          const Spacer(),
          Text(
            'Deposit routing',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Keep deposits, or cash out to your bank',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The settings button in the crypto page's top bar.
///
/// Opens deposit routing, which is the only customer-facing crypto setting
/// today: where an arriving deposit goes. Kept as a gear rather than a named
/// button so a second setting can join it later without the icon lying.
///
/// GATED, like the card. Returning an empty widget rather than a disabled one
/// for the same reason: crypto-service refuses to route for a customer it has
/// not enabled, so a greyed gear would invite somebody to find out why. The
/// gate defaults OFF, so a settings poll that failed leaves it absent — the
/// safe direction for a control that authorises unattended selling.
///
/// SizedBox.shrink() and NOT a zero-width gap: the row's trailing SizedBox
/// belongs to the search button before it, so an absent gear leaves the bar
/// exactly as it was.
Widget cryptoSettingsButton(BuildContext context) {
  if (!cryptoDepositRoutingVisible(context)) {
    return const SizedBox.shrink();
  }
  return Padding(
    padding: EdgeInsets.only(left: 8.w),
    child: Container(
      height: 34.h,
      width: 34.w,
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: 'Deposit settings',
        icon: Icon(Icons.settings_outlined, color: Colors.white, size: 17.sp),
        onPressed: () => Get.to(() => const DepositRoutingScreen()),
      ),
    ),
  );
}
