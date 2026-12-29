part of 'crypto_screen.dart';

/// The settings button in the crypto page's top bar.
///
/// Opens deposit routing, which is the only customer-facing crypto setting
/// today: where an arriving deposit goes. Kept as a gear rather than a named
/// button so a second setting can join it later without the icon lying.
///
/// GATED, like the receive-screen CTA. Returning an empty widget rather than a disabled one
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
