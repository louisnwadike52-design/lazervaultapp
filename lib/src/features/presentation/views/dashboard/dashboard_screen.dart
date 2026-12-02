import 'dart:async';
import 'dart:io';
import 'package:lazervault/src/features/fraud_detection/presentation/fraud_freeze_flow.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/types/screen.dart';
import 'package:lazervault/src/features/presentation/views/bottom_nav_menu.dart';
import 'package:lazervault/src/features/ai_chats/presentation/view/ai_chats_screen.dart';
import 'package:lazervault/src/features/widgets/themed_drawer.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:lazervault/src/features/dashboard/managers/voice_setup_manager.dart';
import 'package:lazervault/src/features/dashboard/widgets/voice_setup_prompt_modal.dart';
import 'package:lazervault/src/features/voice/managers/voice_activation_manager.dart';
import 'package:lazervault/src/features/voice_session/widgets/voice_command_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/notifications/notification_navigator.dart';
import 'package:lazervault/core/services/pending_chat_navigation.dart';
import 'package:lazervault/core/services/account_manager.dart';
import 'package:lazervault/core/services/panic_balance_service.dart';
import 'package:lazervault/core/services/endpoint_registry.dart';
import 'package:lazervault/core/services/secure_storage_service.dart';
import 'package:shake/shake.dart';
import 'package:lazervault/src/features/lifestyle/presentation/screens/lifestyle_screen.dart';
import 'package:lazervault/src/features/widgets/dashboard/dashboard.dart';
import 'package:lazervault/src/features/profile/cubit/profile_cubit.dart';
import 'package:lazervault/src/features/statistics/cubit/statistics_cubit.dart';
import 'package:lazervault/core/services/app_update_service.dart';
import 'package:lazervault/core/services/app_patch_service.dart';
import 'package:lazervault/src/features/app_update/cubit/app_update_cubit.dart';
import 'package:lazervault/src/features/app_update/widgets/update_modal.dart';
import 'package:lazervault/src/features/app_update/widgets/forced_update_screen.dart';
import 'package:lazervault/src/core/services/analytics_service.dart';
import 'package:lazervault/src/features/onboarding/dashboard_walkthrough.dart';
import 'package:lazervault/src/features/pending_actions/data/pending_payments_prompt_gate.dart';
import 'package:lazervault/src/features/pending_actions/domain/pending_action.dart';
import 'package:lazervault/src/features/pending_actions/presentation/cubit/pending_actions_cubit.dart';
import 'package:lazervault/src/features/pending_actions/presentation/widgets/pending_payments_prompt_sheet.dart';
import 'package:lazervault/src/features/presentation/views/dashboard/dashboard_tabs.dart';
import 'package:lazervault/core/config/locale_gating.dart';
import 'package:lazervault/core/services/locale_manager.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/rating/presentation/app_rating_sheet.dart';
import 'package:lazervault/src/features/support/data/support_api.dart';
import 'package:lazervault/core/widgets/system_bottom_inset.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

/// Set to `true` to show the voice banking setup bottom sheet when the dashboard loads.
const bool _kShowVoiceSetupDashboardPrompt = false;

class DashboardScreen extends StatefulWidget {
  static final List<Screen> tabItems = [
    ScreenName.dashboard,
    ScreenName.statistics,
    ScreenName.aiChat,
    ScreenName.moveMoney,
    ScreenName.lifeStyle,
  ].map((name) => Screen(name: name)).toList();

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final TextEditingController nameController = TextEditingController();

  /// Drives the in-app update surface (banner / one-time modal / forced gate).
  /// The check is local + non-blocking (cached config + PackageInfo).
  late final AppUpdateCubit _updateCubit = serviceLocator<AppUpdateCubit>();
  Screen activeScreen = const Screen(name: ScreenName.dashboard);
  late TabController _tabController;
  int _currentIndex = 0;
  bool isDrawerOpen = false;

  /// The currently-active bottom-nav tab index, exposed to tab children that
  /// need to react to becoming visible. The AI Chat tab (index 2) listens to
  /// this so it can scroll its conversation to the bottom every time the user
  /// opens it — TabBarView keeps the page alive, so its initState only fires
  /// once and wouldn't otherwise re-scroll on re-entry.
  final ValueNotifier<int> _activeTab = ValueNotifier<int>(0);

  /// Watches the active region so a tab that becomes unavailable is left.
  StreamSubscription<String>? _currencySub;

  void _handleOnTabChange(int index) {
    // Refuse a destination this region cannot use.
    //
    // Guarding HERE rather than only on the nav button covers every way a tab
    // can be entered — a nav tap, a deep link's `initialTab`, and the
    // "return to Beam" a receipt screen performs on close. Blocking only the
    // button would leave those other routes walking straight into a screen
    // with no working rail behind it.
    if (!LocaleGating.navAllowed(dashboardTabLabel(index))) {
      _showRegionUnavailable(dashboardTabLabel(index));
      return;
    }
    setState(() {
      _currentIndex = index;
      activeScreen = Screen(name: DashboardScreen.tabItems[index].name);
    });
    // Notify tab children (e.g. AI Chat) that the active tab changed so they
    // can react to becoming visible. Set even when the index is unchanged is
    // harmless (ValueNotifier only fires on a real value change).
    _activeTab.value = index;

    // Adjacent tabs slide; distant ones jump.
    //
    // TabBarView cannot animate across a gap without first warping to a page
    // next to the destination, so animating 4 → 1 paints an unrelated tab for
    // a frame before the real one arrives. That warp is the flicker users see
    // as "it goes somewhere else first". A jump has no intermediate state.
    if ((_tabController.index - index).abs() > 1) {
      _tabController.index = index;
    } else {
      _tabController.animateTo(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Open the dashboard on a specific bottom-nav tab when navigated with an
  /// `initialTab` argument (e.g. the LazerBeam receipt returns to the Beam tab,
  /// index 3). Reuses the same `Get.arguments`-map convention as
  /// `openVoiceSheet`. No animation — this runs on the first frame.
  void _applyInitialTab() {
    final args = Get.arguments;
    if (args is! Map) return;
    final raw = args['initialTab'];
    if (raw is! int || raw < 0 || raw >= DashboardScreen.tabItems.length)
      return;
    // A deep link must not land on a destination this region cannot use.
    //
    // This path assigns _currentIndex DIRECTLY instead of going through
    // _handleOnTabChange, so the guard there did not cover it: a LazerBeam
    // receipt closing with initialTab:3 would have opened a non-NGN user
    // straight onto the disabled Beam tab, past the check meant to stop
    // exactly that. Fall back to the dashboard rather than refusing to
    // navigate — the user asked to go somewhere and deserves to arrive.
    if (!LocaleGating.navAllowed(dashboardTabLabel(raw))) {
      return;
    }
    if (raw == _currentIndex) return;
    setState(() {
      _currentIndex = raw;
      activeScreen = Screen(name: DashboardScreen.tabItems[raw].name);
    });
    _activeTab.value = raw;
    _tabController.index = raw;
  }

  static const MethodChannel _settingsChannel =
      MethodChannel('com.lazervault.app/settings');

  /// Back handling for the dashboard (the authenticated home / root route).
  /// It must NEVER finish the task → cold relaunch → passcode/login gate (which
  /// the user perceives as "Back logged me out"). Precedence:
  ///   1. Not on the first tab → Back returns to the dashboard tab.
  ///   2. On the root tab → send the app to the BACKGROUND (Android), keeping
  ///      the live session so re-opening (within the inactivity window) resumes
  ///      straight onto the dashboard. iOS has no OS Back button, so this is a
  ///      no-op there. The Scaffold drawer, being deeper in the tree, still
  ///      closes itself on Back before this handler runs.
  Future<void> _handleDashboardBack(bool didPop) async {
    if (didPop) return;
    if (_currentIndex != 0) {
      _handleOnTabChange(0);
      return;
    }
    if (Platform.isAndroid) {
      try {
        await _settingsChannel.invokeMethod('moveTaskToBack');
      } catch (_) {
        // Best-effort — never crash the app shell on a Back press.
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: DashboardScreen.tabItems.length, vsync: this);
    _tabController.addListener(_onTabChanged);

    // Leave a tab that the NEW region cannot use.
    //
    // Switching region does not move the user, so someone sitting on Beam or
    // Lifestyle when they switch to a non-NGN account stayed on a screen that
    // is now disabled everywhere else in the nav — reachable, dimmed in the
    // bar, and backed by rails that cannot complete. Nothing else would have
    // moved them off it. Also rebuilds so the dimming and locks re-resolve.
    try {
      _currencySub = serviceLocator<LocaleManager>().currencyStream.listen((_) {
        if (!mounted) return;
        if (!LocaleGating.navAllowed(dashboardTabLabel(_currentIndex))) {
          _handleOnTabChange(0);
        } else {
          setState(() {});
        }
      });
    } catch (_) {
      // Locale service unavailable (early startup, widget test): the nav
      // simply does not react to a region change, which is the pre-existing
      // behaviour and never worth failing the dashboard over.
    }

    // Panic Balance trigger: shaking the phone twice toggles the decoy (the
    // other trigger is a long-press on the balance). Requiring two shakes avoids
    // accidental toggles from a single jolt. Gated on the user's shake-trigger
    // switch; toggle() also no-ops until the feature is set up, so a stray shake
    // never surprises anyone. See the fields above for why we count ourselves.
    _shakeDetector = ShakeDetector.autoStart(
      onPhoneShake: (_) {
        final panic = serviceLocator<PanicBalanceService>();
        if (!panic.shakeTriggerEnabled) {
          _panicShakeCount =
              0; // don't carry a stale first shake across disable
          return;
        }
        final now = DateTime.now().millisecondsSinceEpoch;
        // Start (or restart) the sequence on the first shake, or if the window
        // since the first shake has elapsed.
        if (_panicShakeCount == 0 ||
            now - _firstPanicShakeMs > _kPanicShakeWindowMs) {
          _panicShakeCount = 1;
          _firstPanicShakeMs = now;
          return;
        }
        // Second qualifying shake within the window → toggle once, then reset so
        // the next toggle requires two fresh shakes again.
        _panicShakeCount = 0;
        _firstPanicShakeMs = 0;
        panic.toggle();
      },
    );

    // Best-effort: sync the Panic Balance config from the server (so AI-set
    // presets appear here and edits propagate). Never blocks; local is the
    // source of truth for display.
    final panic = serviceLocator<PanicBalanceService>();
    panic.configureSync(
      baseUrl: EndpointRegistry.instance.httpCore,
      accessTokenProvider: () =>
          serviceLocator<SecureStorageService>().getAccessToken(),
    );
    panic.syncFromServer();

    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _applyInitialTab();
      // If a push or a deep link was tapped while signed out (cold start), the
      // dashboard is the first authenticated screen — open the stashed
      // destination now (pushed on top, so Back returns here). This is what
      // makes "tap the notification, log in, land on the right page" work for
      // every notification type, not just chat.
      PendingChatNavigation.instance.consumeAndNavigate();
      PendingDeepLink.instance.consumeAndNavigate();
      // Shorebird OTA: if a Dart-only patch was downloaded in the background,
      // gently nudge a restart to apply it. No-op on non-Shorebird builds.
      _maybeNudgePatchRestart();
      // Kick off a background check+download so a newer patch is staged for the
      // NEXT restart (auto_update:false → never applied mid-session). Fire-and-
      // forget; safe no-op on plain store builds.
      serviceLocator<AppPatchService>().checkAndDownloadUpdate();
      // Fraud freeze is security-critical: resolve it FIRST and let it own the
      // screen, so voice-setup / update modals can't stack on top of it. The
      // other prompts (which check _fraudModalActive) fire only once it's done.
      await _maybeCheckFraudFreeze();
      if (!mounted) return;
      _checkAndShowVoiceSetup();
      _checkAutoOpenVoiceSheet();
      // Background app-update check (store version). Never blocks launch.
      _updateCubit.checkNow();
      // Pending payables (tags / invoices / split bills): refresh the tile
      // badges, then offer the launch prompt. Last in the sequence so it can
      // never land on top of the fraud freeze or the voice setup sheet.
      _refreshPendingActions(thenPrompt: true);
    });
  }

  /// True while the pending-payments sheet is on screen, so a resume can't
  /// stack a second copy behind the first.
  bool _pendingPromptActive = false;

  /// Reload the cross-service pending-payment counts. When [thenPrompt] is set
  /// and anything is outstanding, offer the launch sheet once the counts are
  /// in. Fire-and-forget: a failure here must never affect the dashboard.
  Future<void> _refreshPendingActions({bool thenPrompt = false}) async {
    final cubit = serviceLocator<PendingActionsCubit>();
    await cubit.refresh();
    if (!thenPrompt || !mounted) return;
    await _maybeShowPendingPaymentsPrompt(cubit.state);
    if (!mounted) return;
    await _maybeAskForRating();
  }

  /// Offer the rating prompt, LAST and only when nothing else interrupted.
  ///
  /// Ordering is the whole design here. The update modal and the pending-
  /// payments sheet both ask the customer to DO something; a rating asks them
  /// for a favour. Stacking a favour on top of an interruption is how a prompt
  /// gets dismissed on reflex and then resented, so this runs after the others
  /// have had their turn and only if none of them is on screen.
  ///
  /// The schedule itself is the SERVER's: this asks "may I?" and renders. A
  /// device-side interval would be reset by clearing app storage, and the
  /// cadence is an operator decision that should not need a release to change.
  ///
  /// Fire-and-forget and never throws — the rating prompt is the least
  /// important thing on this screen.
  Future<void> _maybeAskForRating() async {
    try {
      // Another sheet is already up. Try again next launch rather than
      // queueing behind it.
      if (ModalRoute.of(context)?.isCurrent != true) return;

      final api = SupportApi(serviceLocator<SecureStorageService>());
      // The server cannot see account age from support-service, so the app
      // supplies it. It can only ever COST us a prompt, never defeat the
      // interval, the snooze or the post-rating quiet — those are computed
      // from rows only the server writes.
      final created =
          serviceLocator<AuthenticationCubit>().currentProfile?.user.createdAt;
      final ageDays = created == null
          ? 0
          : DateTime.now().toUtc().difference(created.toUtc()).inDays;
      if (ageDays <= 0) return;

      if (!await api.shouldAskForRating(accountAgeDays: ageDays)) return;
      if (!mounted) return;
      await showAppRatingSheet(context);
    } catch (_) {
      // Never surfaces. See above.
    }
  }

  Future<void> _maybeShowPendingPaymentsPrompt(
    PendingActionsSnapshot snapshot,
  ) async {
    if (_pendingPromptActive || _fraudModalActive || !mounted) return;
    var actions = snapshot.all;
    if (actions.isEmpty) return;

    // Never invite a payment that cannot succeed. On a frozen account every
    // debit is rejected server-side, and the split-bill / invoice / tag pay
    // screens only surface that AFTER the user has entered their tx-PIN — so a
    // prompt offering four "Pay" buttons would walk them into four dead ends.
    // The tile badges still show what is owed; this only withholds the
    // invitation to act on it.
    //
    // Withholds the PAYMENTS only. A frozen wallet is no reason to hide a
    // family invitation or a connection request: none of them move money, and
    // accepting one is often exactly what an affected user needs to do next.
    // Before categories existed this suppressed the whole prompt, which
    // silently buried every request behind an unrelated account state.
    try {
      if (serviceLocator<AccountManager>().isActiveAccountFrozen) {
        actions = actions
            .where((a) => a.category == PendingActionCategory.request)
            .toList();
        if (actions.isEmpty) return;
      }
    } catch (_) {
      // Locator not ready — fall through and show the prompt rather than
      // silently swallowing a real reminder.
    }

    final gate = PendingPaymentsPromptGate();
    final ids = actions.map((a) => a.id).toSet();
    if (!await gate.shouldShow(ids)) return;
    if (!mounted) return;

    await gate.markShown();
    // Offered only from the third showing: switching off a money reminder
    // before you know what it does is a decision the app should not invite.
    final canOptOut = await gate.canOfferOptOut();
    if (!mounted) return;
    _pendingPromptActive = true;
    AnalyticsService.instance.trackPendingPaymentsPrompt(
      outcome: 'shown',
      pendingCount: actions.length,
    );
    try {
      await showAppBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => PendingPaymentsPromptSheet(
          actions: actions,
          onNeverShowAgain: canOptOut
              ? () async {
                  AnalyticsService.instance.trackPendingPaymentsPrompt(
                    outcome: 'never_show_again',
                    pendingCount: actions.length,
                  );
                  await gate.setEnabled(false);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                }
              : null,
          onPay: (action) {
            AnalyticsService.instance.trackPendingPaymentsPrompt(
              outcome: 'pay',
              pendingCount: actions.length,
              source: action.source.name,
            );
            // Close the sheet BEFORE routing: pushing a payment screen under a
            // modal leaves the user paying behind a scrim they then have to
            // dismiss to get back.
            Navigator.pop(sheetContext);
            Get.toNamed(action.route, arguments: action.routeArguments)
                // Whatever happened in there, the counts may have changed.
                ?.then((_) => _refreshPendingActions());
          },
          onLater: () {
            Navigator.pop(sheetContext);
            gate.snooze(ids);
            AnalyticsService.instance.trackPendingPaymentsPrompt(
              outcome: 'later',
              pendingCount: actions.length,
            );
          },
        ),
      );
    } finally {
      _pendingPromptActive = false;
    }
  }

  /// True while the fraud freeze modal is on screen — other land-time modals
  /// (voice setup, optional-update) check this so they don't stack on top of the
  /// security-critical unfreeze dialog.
  bool _fraudModalActive = false;

  /// If the account is frozen for suspicious activity, surface the freeze modal
  /// with a tx-PIN self-unfreeze the moment the user lands on the dashboard (and
  /// again on resume, in case an enforce-block froze it mid-session). Guarded so
  /// it never stacks on itself; best-effort (a status-call failure is silent).
  Future<void> _maybeCheckFraudFreeze() async {
    if (_fraudModalActive || !mounted) return;
    _fraudModalActive = true;
    try {
      await checkAndShowFraudFreeze(context);
    } finally {
      _fraudModalActive = false;
    }
  }

  /// Show a non-blocking snackbar when a downloaded OTA code-push patch is staged
  /// for the next restart. Best-effort; silent when nothing is pending.
  Future<void> _maybeNudgePatchRestart() async {
    final ready =
        await serviceLocator<AppPatchService>().isPatchReadyForRestart();
    if (!ready || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF1F1F1F),
        duration: Duration(seconds: 6),
        content: Text(
          'Update ready, fully close and reopen the app to apply it.',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Re-check on resume so an admin bump (or crossing the min-build line while
    // backgrounded) surfaces without requiring a cold start.
    if (state == AppLifecycleState.resumed) {
      _updateCubit.checkNow();
      // Check-on-resume: stage any newer OTA patch for the next restart. Safe
      // no-op on non-Shorebird builds; never swaps code in the current session.
      serviceLocator<AppPatchService>().checkAndDownloadUpdate();
      // Re-check fraud freeze on resume: an enforce-block can freeze the account
      // mid-session (e.g. a transfer bounced while backgrounded), and the modal
      // must re-surface without a cold start. Guarded so it never stacks.
      _maybeCheckFraudFreeze();
      // Refresh the pending-payment badges — a tag raised while the app was
      // backgrounded should be visible on return. Counts only: the prompt
      // itself stays a once-per-launch event so resuming never nags.
      _refreshPendingActions();
    }
  }

  ShakeDetector? _shakeDetector;

  // Panic Balance shake trigger: two deliberate shakes toggle the decoy. We do
  // the counting ourselves (the `shake` package is left at minimumShakeCount:1
  // so it reports every individual shake) because the package never resets its
  // own counter after firing — that would let a single stray jolt flip the
  // decoy back moments after a genuine double-shake, revealing the real balance
  // in exactly the unsafe moment this feature exists to guard against. We reset
  // our count on every toggle, so each toggle needs two fresh shakes and a lone
  // bump never triggers one.
  int _panicShakeCount = 0;
  int _firstPanicShakeMs = 0;
  static const int _kPanicShakeWindowMs = 1500;

  /// Check if voice setup is needed and show modal prompt
  Future<void> _checkAndShowVoiceSetup() async {
    if (!_kShowVoiceSetupDashboardPrompt) return;

    // Skip setup prompt if we're auto-opening the voice sheet (enrollment just completed)
    if (_autoOpenVoiceSheetRequested) return;

    // Don't stack on top of the security-critical fraud freeze dialog.
    if (_fraudModalActive) return;

    final setupManager = VoiceSetupManager(
      voiceManager: VoiceActivationManager(),
    );

    final status = await setupManager.checkVoiceSetupStatus();
    final skipCount = await setupManager.getSkipCount();

    if (!mounted) return;

    switch (status) {
      case VoiceSetupStatus.pending:
        _showVoiceSetupModal(canDismiss: true, skipCount: skipCount);
        break;
      case VoiceSetupStatus.mandatory:
        _showVoiceSetupModal(canDismiss: false, skipCount: skipCount);
        break;
      case VoiceSetupStatus.dismissed:
      case VoiceSetupStatus.completed:
      case VoiceSetupStatus.notApplicable:
        // Do nothing
        break;
    }
  }

  bool _autoOpenVoiceSheetRequested = false;

  /// Auto-open voice command sheet if navigated with openVoiceSheet argument
  /// (e.g., after completing voice enrollment via "Start Conversation" button)
  void _checkAutoOpenVoiceSheet() {
    final args = Get.arguments;
    if (args is Map && args['openVoiceSheet'] == true) {
      _autoOpenVoiceSheetRequested = true;
      // Delay to let dashboard fully render and avoid collision with voice setup modal
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted || !_autoOpenVoiceSheetRequested) return;
        _autoOpenVoiceSheetRequested = false;
        _openVoiceCommandSheet();
      });
    }
  }

  /// Open the voice command bottom sheet directly (enrollment already verified)
  void _openVoiceCommandSheet() {
    // Self-sizing sheet (DraggableScrollableSheet: 90% → full screen).
    showAppGetBottomSheet(
      VoiceCommandSheet(skipActivationCheck: true),
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      enterBottomSheetDuration: const Duration(milliseconds: 300),
      exitBottomSheetDuration: const Duration(milliseconds: 200),
    );
  }

  /// Gated entry point for EXPLICITLY opening the voice agent (the dashboard
  /// quick-action sheet's "Voice agent" item, post-refresh, etc.). Runs the
  /// SAME enrollment check + setup-modal follow-up as the proactive
  /// [_checkAndShowVoiceSetup] so these paths can't bypass setup and drop the
  /// user into a voice session they haven't enrolled for. Only opens the voice
  /// command sheet when enrollment is complete.
  Future<void> _openVoiceAgentGated() async {
    if (!mounted) return;
    final setupManager = VoiceSetupManager(
      voiceManager: VoiceActivationManager(),
    );
    final status = await setupManager.checkVoiceSetupStatus();
    final skipCount = await setupManager.getSkipCount();
    if (!mounted) return;

    switch (status) {
      case VoiceSetupStatus.completed:
      case VoiceSetupStatus.notApplicable:
        _openVoiceCommandSheet();
        break;
      case VoiceSetupStatus.mandatory:
        _showVoiceSetupModal(canDismiss: false, skipCount: skipCount);
        break;
      case VoiceSetupStatus.pending:
      case VoiceSetupStatus.dismissed:
        // Not enrolled — even if the proactive prompt was recently skipped, an
        // explicit tap to use voice should still route through setup.
        _showVoiceSetupModal(canDismiss: true, skipCount: skipCount);
        break;
    }
  }

  /// Show voice setup modal bottom sheet
  void _showVoiceSetupModal({required bool canDismiss, int? skipCount}) {
    showAppBottomSheet(
      context: context,
      isDismissible: canDismiss,
      enableDrag: canDismiss,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceSetupPromptModal(
        canDismiss: canDismiss,
        skipCount: skipCount,
        onSetupNow: () {
          Navigator.pop(context);
          Get.toNamed(AppRoutes.voiceActivationPrompt);
        },
        onSetupLater: canDismiss
            ? () async {
                final setupManager = VoiceSetupManager(
                  voiceManager: VoiceActivationManager(),
                );
                await setupManager.incrementSkipCount();
                if (mounted) {
                  Navigator.pop(context);
                }
              }
            : null,
      ),
    );
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
    } else {
      _handleOnTabChange(_tabController.index);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _currencySub?.cancel();
    _updateCubit.close();
    _shakeDetector?.stopListening();
    _activeTab.dispose();
    _tabController.dispose();
    super.dispose();
  }

  /// Open the platform store for an update.
  Future<void> _openUpdateStore(AppUpdateInfo info) =>
      _updateCubit.service.openStore(info);

  /// Show the one-time optional modal for [info] if it hasn't been shown for
  /// this latest build yet, then mark it seen.
  Future<void> _maybeShowUpdateModal(AppUpdateInfo info) async {
    // Defer the optional-update modal while the fraud freeze dialog owns the
    // screen — it'll resurface on the next check once the freeze is handled.
    if (_fraudModalActive) return;
    final should = await _updateCubit.service.shouldShowOptionalModal(info);
    if (!should || !mounted) return;
    // SAME ORDER AS THE STARTUP GATE: push the sheet, then mark.
    //
    // This marked BEFORE showing, which spends the one-time prompt even when
    // the sheet never renders — the failure the gate's own comment was written
    // about, just on the other path. showModalBottomSheet pushes synchronously
    // and throws synchronously, so holding the Future first means we only mark
    // once it is genuinely on screen, and a throw leaves the prompt owed.
    //
    // The two paths share one SharedPreferences token, so they must agree on
    // when a prompt counts as seen or one of them will keep re-offering what
    // the other already showed.
    final shown = showUpdateModal(
      context,
      info: info,
      onUpdate: () => _openUpdateStore(info),
    );
    await _updateCubit.service.markOptionalModalSeen(info);
    await shown;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back on the dashboard must not exit → cold relaunch → login gate.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _handleDashboardBack(didPop),
      child: BlocProvider<AppUpdateCubit>.value(
        value: _updateCubit,
        child: BlocConsumer<AppUpdateCubit, AppUpdateState>(
          // Show the one-time optional modal whenever an optional update surfaces;
          // shouldShowOptionalModal() de-dupes so it only appears once per build.
          listenWhen: (prev, curr) => curr is AppUpdateOptional,
          listener: (context, state) {
            if (state is AppUpdateOptional) {
              _maybeShowUpdateModal(state.info);
            }
          },
          builder: (context, updateState) {
            // Below the minimum supported build → block the whole app with a
            // non-dismissible gate (replaces the dashboard entirely).
            if (updateState is AppUpdateForced) {
              return ForcedUpdateScreen(
                info: updateState.info,
                onUpdate: () => _openUpdateStore(updateState.info),
              );
            }
            // NO inline banner. An optional update is announced by the
            // one-time modal (see the listener above), which the user
            // dismisses on their terms.
            //
            // The banner used to sit in the column ABOVE the dashboard, so it
            // pushed the entire screen — balance card included — down by its
            // own height and reflowed the layout the moment a release landed.
            // A promotional strip is not worth displacing the thing people
            // opened the app to see, and it duplicated the modal that had
            // already told them.
            return DashboardWalkthrough.wrapShowcase(
                builder: (context) => DefaultTabController(
                      initialIndex: _currentIndex,
                      length: DashboardScreen.tabItems.length,
                      child: Scaffold(
                        backgroundColor: Colors.white,
                        drawer: ThemedDrawer(),
                        onDrawerChanged: (isOpened) {
                          setState(() {
                            isDrawerOpen = isOpened;
                          });
                        },
                        // The bottom nav is toured item-by-item for the high-value items.
                        // Rather than reach into the adaptive nav bar for per-item keys,
                        // overlay five equal transparent slots across it — only the toured
                        // ones carry a coach-mark (IgnorePointer, so real taps still reach
                        // the nav once the tour is done).
                        bottomNavigationBar: Stack(
                          children: [
                            _buildAdaptiveBottomNav(),
                            DashboardWalkthrough.bottomNavTourTargets(),
                          ],
                        ),
                        body: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  TabBarView(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    controller: _tabController,
                                    children: DashboardScreen.tabItems
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      // Pass tab-switch + voice-open callbacks to the dashboard
                                      // tab so the swipe-down quick-actions sheet can drive them.
                                      if (entry.key == 0) {
                                        return _buildDashboardTab();
                                      }
                                      // Pass tab-switch callback to the lifestyle tab so SprayMe
                                      // bottom nav can jump back to any dashboard tab.
                                      if (entry.key == 4) {
                                        return _buildLifestyleTab();
                                      }
                                      // AI Chat tab: hand it the active-tab notifier so it scrolls
                                      // its conversation to the bottom every time it's opened.
                                      if (entry.key == 2) {
                                        return AiChats(
                                            activeTab: _activeTab,
                                            chatTabIndex: 2);
                                      }
                                      return entry.value.widget;
                                    }).toList(),
                                  ),
                                  if (_currentIndex >= 2)
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      // + the system navigation bar. extendBody
                                      // runs this strip to the bottom of the
                                      // WINDOW, which on an edge-to-edge
                                      // Android is below the nav buttons; a
                                      // fixed 80 left a transparent band
                                      // between the strip and the bar above it.
                                      //
                                      // viewPadding, not padding: the Scaffold
                                      // removes bottom padding from its body,
                                      // so padding reads 0 here.
                                      height: 80 +
                                          MediaQuery.viewPaddingOf(context)
                                              .bottom,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Color(0xFF1E1E1E),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        extendBody: _currentIndex >= 2,
                      ),
                    ));
          },
        ),
      ),
    );
  }

  Widget _buildAdaptiveBottomNav() {
    // Use curved navigation for AI Chat tab (index 2)
    if (_currentIndex >= 2) {
      // FLUSH AT THE BOTTOM, matching the tab bar below — see the note there.
      // This was wrapped in SystemBottomInset; the operator reported the
      // result as lifted too high and asked for it back at the bottom.
      return Theme(
        data: Theme.of(context).copyWith(
          iconTheme: IconThemeData(color: Colors.white),
        ),
        // NO GRADIENT SCRIM BEHIND THE BAR.
        //
        // This was a transparent→#1E1E1E LinearGradient wrapped round the bar
        // to blend it into the page. On the Nova chat it did the opposite: the
        // gradient is painted by a Container SIZED TO THE BAR, so the dark half
        // sat over the message composer as a visible band with a hard edge —
        // reported as an overlapping background at the bottom of the screen.
        //
        // The bar already paints its own #1E1E1E ground (`color:` below) and
        // declares `backgroundColor: Colors.transparent`, so the blend added
        // nothing the bar was not already doing — only the overlap.
        child: CurvedNavigationBar(
          index: _currentIndex,
          height: 58.0,
          items: [
            _buildCurvedNavItem(0),
            _buildCurvedNavItem(1),
            _buildCurvedNavItem(2),
            _buildCurvedNavItem(3),
            _buildCurvedNavItem(4),
          ],
          color: Color(0xFF1E1E1E),
          buttonBackgroundColor: Colors.blue.withValues(alpha: 0.2),
          backgroundColor: Colors.transparent,
          animationCurve: Curves.easeInOut,
          animationDuration: Duration(milliseconds: 300),
          onTap: _handleOnTabChange,
          // Refuse the visual move for a destination this region cannot use.
          //
          // _handleOnTabChange already blocks the navigation, but without
          // this the curved bar still slides its highlight onto the tab it
          // did not open — the indicator ends up on Beam while Lifestyle is
          // still on screen, which looks like a broken nav rather than a
          // withheld feature.
          letIndexChange: (index) =>
              LocaleGating.navAllowed(dashboardTabLabel(index)),
        ),
      );
    }

    // Use MotionTabBar for other tabs. The bar paints itself white
    // (tabBarColor), so the inset strip has to match or the gap under it
    // shows the page through.
    //
    // SITTING FLUSH AT THE BOTTOM, BY INSTRUCTION.
    //
    // This was wrapped in SystemBottomInset so the bar would clear the
    // phone's navigation buttons under Android 15's edge-to-edge layout. The
    // operator reported the result as the bar "lifted too high" — twice, in
    // the same words they used for the original complaint — and asked for it
    // back at the bottom.
    //
    // They are the one looking at the device, so the inset is gone from here.
    // MotionTabBar's own `useSafeArea` still defaults to TRUE and is left
    // alone, so the package applies whatever its own SafeArea resolves to and
    // nothing is added on top of it.
    //
    // SystemBottomInset is NOT deleted: the bottom sheets and action bars that
    // use it were never part of this complaint, and it is the right tool the
    // day this needs revisiting on a three-button device.
    return BottomNavMenu(
      initialIndex: _currentIndex,
      onTabChange: _handleOnTabChange,
    );
  }

  Widget _buildCurvedNavItem(int index) {
    // A destination this region cannot use is shown DIMMED with a small lock,
    // not hidden.
    //
    // Hidden would be cleaner-looking and worse: the nav is addressed by index
    // (deep links and receipt returns pass `initialTab`), so removing an entry
    // would silently retarget those links at whatever slid into its place. And
    // a user who had been using Beam needs to see that it still exists and is
    // withheld here, rather than conclude the app lost it.
    final enabled = LocaleGating.navAllowed(_getTabLabel(index));
    final baseColor = index == _currentIndex
        ? Colors.blue
        : Colors.white.withValues(alpha: 0.7);
    final color = enabled ? baseColor : Colors.white.withValues(alpha: 0.28);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(_getIconData(index), size: 24, color: color),
              if (!enabled)
                Positioned(
                  right: -5,
                  top: -3,
                  child: Icon(
                    Icons.lock_rounded,
                    size: 11,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
            ],
          ),
          if (index != _currentIndex) ...[
            SizedBox(height: 4),
            Text(
              _getTabLabel(index),
              style: TextStyle(
                color: enabled
                    ? Colors.white.withValues(alpha: 0.7)
                    : Colors.white.withValues(alpha: 0.28),
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getIconData(int index) => dashboardTabIcon(index);

  /// Explains why a destination is unavailable in this region.
  ///
  /// A snack bar rather than silence: a nav item that simply does not respond
  /// reads as the app being broken, and the user has no way to learn that
  /// switching back to their Naira account is the fix.
  void _showRegionUnavailable(String what) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(LocaleGating.reasonFor(what)),
          backgroundColor: const Color(0xFF1E1E1E),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  Widget _buildLifestyleTab() {
    return NewLifestyleScreen(onSwitchTab: _handleOnTabChange);
  }

  /// Builds the dashboard tab with quick-action callbacks wired in. Mirrors
  /// the providers from [Screen.dashboard] so the dashboard tree has the same
  /// dependencies as the rest of the app.
  Widget _buildDashboardTab() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => serviceLocator<ProfileCubit>()..getUserProfile(),
        ),
        BlocProvider.value(
          value: serviceLocator<StatisticsCubit>(),
        ),
      ],
      child: Dashboard(
        onSwitchToAiChat: () {
          if (!mounted) return;
          // AI chat lives at index 2 of [DashboardScreen.tabItems].
          if (_currentIndex == 2) return;
          _handleOnTabChange(2);
        },
        onOpenVoiceAgent: () {
          if (!mounted) return;
          _openVoiceAgentGated();
        },
        onOpenProfile: () {
          if (!mounted) return;
          Get.toNamed(AppRoutes.profileSettings);
        },
      ),
    );
  }

  /// Nav labels come from the shared destination list so this bar and the
  /// MotionTabBar can never disagree about what a tab is called.
  String _getTabLabel(int index) => dashboardTabLabel(index);
}
