import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:lazervault/core/types/app_routes.dart';

/// Route-level guard for a service hidden on THIS platform — today crypto on
/// iOS for a non-whitelisted user, which Apple's crypto rules require.
///
/// WHY A ROUTE GUARD, NOT A CHECK ON EACH HUB
///
/// Crypto is reached from more than its tile: a notification tap, a cold-start
/// deep link, an AI-chat chip, the account-hold resolver and the Pay-with-
/// Crypto "buy" CTA all `Get.toNamed(AppRoutes.crypto)` without passing the
/// dashboard grid. Hiding the tile closes one door; wrapping the ROUTE closes
/// every one of them at once, including callers added later — a screen
/// registered through [AppRouter] cannot be reached without going through its
/// own `page:` builder.
///
/// WHY NOT [FeatureGateGuard]
///
/// That guard renders a `<service> is not available` page. For a platform-
/// hidden service that is the wrong message: naming crypto to a non-whitelisted
/// iOS user announces the very feature the gate exists to conceal. So this
/// guard builds the real screen only when the platform allows it and otherwise
/// redirects away WITHOUT constructing it (its cubits never open their streams
/// or fire a first request) and WITHOUT showing any label.
class PlatformServiceGuard extends StatelessWidget {
  /// True when the service may show on this device for the current user. Passed
  /// as a thunk so it is re-evaluated on every build (the whitelist/flag can
  /// change between a cold-start deep link and a later navigation).
  final bool Function() visible;

  /// The real screen, built lazily so a hidden service constructs nothing.
  final WidgetBuilder builder;

  const PlatformServiceGuard({
    super.key,
    required this.visible,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    if (visible()) return builder(context);
    // Navigating during build throws, so defer a frame. Prefer a pop so a
    // legitimate in-app push returns where it came from; fall back to the
    // dashboard when this is the first/only route (a cold-start deep link).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        if (Navigator.of(context).canPop()) {
          Get.back();
        } else {
          Get.offAllNamed(AppRoutes.dashboard);
        }
      } catch (_) {}
    });
    // A bare dark surface for the one frame before the redirect — no label,
    // nothing that reveals what was being guarded.
    return const Scaffold(backgroundColor: Color(0xFF0A0A0A));
  }
}
