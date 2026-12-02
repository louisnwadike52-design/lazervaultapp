import 'package:flutter/material.dart';
import 'package:lazervault/core/services/post_reset_handoff.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/utils/verification_gate_routing.dart';
import 'package:lazervault/core/services/login_flow_resolver.dart';
import 'package:lazervault/src/features/authentication/domain/repositories/i_auth_repository.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_state.dart';
import 'package:lazervault/src/features/authentication/presentation/views/login_otp_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/two_factor_verification_screen.dart';
import 'package:lazervault/src/features/profile/cubit/profile_cubit.dart';
import 'package:lazervault/src/features/widgets/user_avatar.dart';
import 'package:lazervault/src/features/ai_chats/presentation/widgets/fullscreen_image_viewer.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/services/secure_storage_service.dart';
import 'package:lazervault/core/utils/double_shake_detector.dart';
import 'package:lazervault/src/features/authentication/presentation/widgets/voice_login_sheet.dart';
import 'package:lazervault/src/features/authentication/presentation/widgets/account_locked_modal.dart';
import 'package:lazervault/src/features/authentication/presentation/widgets/existing_user_passcode_cta.dart';
import 'package:lazervault/src/features/voice/managers/voice_activation_manager.dart';
import 'package:lazervault/core/services/haptics_service.dart';
import 'package:lazervault/core/services/biometric_service.dart';
import 'package:lazervault/core/shared_widgets/face_id_icon.dart';
import 'package:lazervault/core/shared_widgets/fingerprint_icon.dart';
import 'package:lazervault/src/features/widgets/oauth_sign_in_buttons.dart';
import 'package:lazervault/core/utils/logger.dart';
import 'package:lazervault/src/features/authentication/presentation/utils/session_login_completer.dart';
import 'package:lazervault/src/features/authentication/presentation/widgets/biometric/biometric_setup_dialog.dart';
import 'package:lazervault/core/widgets/shake_widget.dart';
import 'package:lazervault/core/widgets/passcode_dots.dart';
import 'package:lazervault/core/widgets/passcode_keypad.dart';
import 'dart:io' show Platform;
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import 'package:lazervault/src/features/support/presentation/locked_out_support.dart';
import 'package:lazervault/src/features/authentication/presentation/utils/post_login_navigator.dart';

class PasscodeSignIn extends StatefulWidget {
  const PasscodeSignIn({super.key});

  @override
  State<PasscodeSignIn> createState() => _PasscodeSignInState();
}

class _PasscodeSignInState extends State<PasscodeSignIn>
    with
        WidgetsBindingObserver,
        SessionLoginCompleter,
        SingleTickerProviderStateMixin {
  final int _passcodeLength = 6;

  // Revolut-style "wrong passcode" shake: the dots row shakes + a heavy haptic
  // fires whenever a new passcode error arrives. _lastError de-dupes so we
  // shake once per distinct error, not on every rebuild.
  final GlobalKey<ShakeWidgetState> _passcodeShakeKey =
      GlobalKey<ShakeWidgetState>();
  String? _lastError;

  final _secureStorage = serviceLocator<FlutterSecureStorage>();
  final BiometricService _bio = BiometricService();

  bool _biometricFlowInProgress = false; // guards against re-entrant taps
  bool _autoPromptAttempted = false; // auto-logon fires the OS prompt once only
  bool _canCheckBiometrics =
      false; // device supports + has an enrolled biometric
  bool _canEnrollBiometric = false; // sensor present but nothing enrolled yet
  bool _biometricEnabled =
      false; // opted-in for the device's biometric in Settings
  bool _voiceEnabled =
      false; // voice login opted-in via Settings → Biometric Login
  // Google/Apple sign-in on this lock screen. Settings-toggleable (default
  // on); platform availability is gated separately by [OAuthProviders].
  bool _googleLoginOn = true;
  bool _appleLoginOn = true;
  // True while a Google/Apple sign-in is in flight from this screen. The chosen
  // provider account may be a DIFFERENT user than the cached one, so the loading
  // scrim drops the personalised greeting while this is set.
  bool _socialInProgress = false;
  // User's choice in Settings → Biometric Login: fire the OS prompt as this
  // screen appears, or wait for a tap on the biometric button. The stored
  // default is AUTOMATIC; this field starts false only so the first frame,
  // before the async read lands, cannot prompt on a preference we have not
  // read yet.
  bool _biometricAutoPrompt = false;
  // Escape hatch for automatic mode — see [_onShakeEscape].
  bool _shakeEscapeEnabled = false;

  /// Swipe up on the lock screen to offer the biometric. See [_swipeUpReady].
  bool _swipeUpEnabled = false;

  /// How far the hint has been dragged up, in logical pixels.
  ///
  /// The gesture used to bind onVerticalDragEnd ONLY, so nothing moved while
  /// the finger did — a swipe that fell short of the velocity threshold looked
  /// identical to a screen that had ignored you, and the natural response is to
  /// stab at it again rather than swipe harder.
  double _swipeOffset = 0;

  /// Springs [_swipeOffset] back to rest when a swipe is released without
  /// completing. Bouncy on purpose: the overshoot is what reads as "I felt
  /// that, it just wasn't enough".
  late final AnimationController _swipeSpring;
  Animation<double>? _swipeSpringAnim;

  /// The furthest the hint travels, however hard the drag. Small — this is an
  /// acknowledgement, not a drawer being opened.
  static const double _swipeMaxTravel = 56;
  DoubleShakeDetector? _shakeEscape;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;
  IconData _biometricIcon = Icons.fingerprint;
  String _biometricTooltip = 'Use Biometrics';
  BiometricType? _availableBiometricType;

  // Stored user data
  String? _storedFirstName;
  String? _storedLastName;
  String? _storedAvatarUrl;

  // One-shot guard: the AuthenticationSuccess listener can re-fire because the
  // post-login getUserProfile() → AuthenticationCubit.updateCurrentUser() loop
  // re-emits AuthenticationSuccess. Without this the dashboard route was pushed
  // multiple times ("dashboard slides in multiple times"). Navigate exactly once.
  bool _navigated = false;

  // True when this account/platform is passwordless (phone+passcode): there is
  // no email/password to fall back to, so the alternate login is email+passcode
  // and recovery is a phone-OTP passcode reset. Driven by the active platform
  // mode (the user's "if active is phone and passcode") OR a stored phone
  // account, so a phone account still shows the right CTAs even if an admin
  // later flips the platform to email mode.
  // Default from the canonical flow (default phone_passcode → passwordless);
  // corrected from the mirrored has_password flag once storage loads.
  bool _isPasswordless = !FeatureFlags.isEmailPasswordLogin;

  @override
  void initState() {
    super.initState();
    _swipeSpring = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(() {
        if (_swipeSpringAnim != null) {
          setState(() => _swipeOffset = _swipeSpringAnim!.value);
        }
      });
    WidgetsBinding.instance.addObserver(this);
    // Detect capability first, then (once) auto-fire the OS biometric prompt for
    // opted-in returning users — the admin-toggleable "auto logon". Chained off
    // the detection future so the readiness flags are populated before we decide.
    _checkBiometricCapabilities().then((_) => _maybeAutoLogon());
    _loadStoredUserData();
    _refreshAuthMode();
    // Armed for the whole time the lock screen is up, not just after the
    // prompt fires: the shake has to work whether the user is staring at the
    // OS sheet or has just dismissed it. The gate below decides whether a
    // shake means anything, so this costs nothing when it does not.
    _shakeEscape = DoubleShakeDetector(
      enabled: _shakeEscapeArmed,
      onDoubleShake: _onShakeEscape,
    )..start();

    // Initialize passcode login state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthenticationCubit>().startPasscodeLogin();
      // Reflect an armed self-lock / emergency lock proactively (countdown).
      maybeShowSelfLockOnLaunch(context);
    });
  }

  @override
  void dispose() {
    _swipeSpring.dispose();
    WidgetsBinding.instance.removeObserver(this);
    // Release the accelerometer with the screen. Leaving it subscribed would
    // keep sampling for the rest of the session, and a shake on the dashboard
    // would silently rewrite a login setting.
    _shakeEscape?.dispose();
    _shakeEscape = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    // Re-detect biometric capability when returning to the lock screen: the
    // user may have just enrolled a fingerprint/face in the OS settings (e.g.
    // via our "Set up" prompt), or removed one — so the button reflects reality
    // without needing an app restart. Detection only; we never auto-prompt on
    // resume (dismissing the OS prompt itself fires a resume, which would loop).
    if (state == AppLifecycleState.resumed && mounted) {
      _checkBiometricCapabilities();
    }
  }

  Future<void> _checkBiometricCapabilities() async {
    // Centralized detection: distinguishes enrolled vs not-enrolled vs
    // no-hardware (Android via native BiometricManager, iOS via local_auth).
    final status = await _bio.status();

    // Only offer biometric unlock for methods the user opted into in
    // Settings → Biometric Login (opt-in, per method).
    final store = serviceLocator<SecureStorageService>();
    final faceOn = await store.getFaceLoginEnabled();
    final fingerprintOn = await store.getFingerprintLoginEnabled();
    final voiceOn = await store.getVoiceLoginEnabled();
    // Read BOTH so the choice can be resolved once the modality is known —
    // status() decides which one actually unlocks this device, and asking for
    // the wrong method's preference would apply a setting the user made about
    // the other one.
    final autoPromptFace = await store.getBiometricAutoPrompt(isFace: true);
    final autoPromptFinger = await store.getBiometricAutoPrompt(isFace: false);
    final shakeEscape = await store.getBiometricShakeEscape();
    final swipeUp = await store.getBiometricSwipeUp();
    final googleOn = await store.getGoogleLoginEnabled();
    final appleOn = await store.getAppleLoginEnabled();

    if (!mounted) return;

    setState(() {
      _voiceEnabled = voiceOn;
      _googleLoginOn = googleOn;
      _appleLoginOn = appleOn;
      _shakeEscapeEnabled = shakeEscape;
      _swipeUpEnabled = swipeUp;
      // Hardware present but nothing enrolled → we still let the button show so
      // the tap can send the user to OS enrollment.
      _canEnrollBiometric = status.canEnroll;
      // NOTE: Android reports face unlock as strong/weak (NOT BiometricType.face),
      // so a strong/weak-only device is treated as "fingerprint" here.
      if (status.isAvailable && status.hasFace) {
        _availableBiometricType = BiometricType.face;
        _biometricIcon = Icons.face;
        _biometricTooltip = 'Face ID';
        _canCheckBiometrics = true;
        // Enabled when the user opted into Face ID. On the (rare) device that
        // also exposes fingerprint, a fingerprint opt-in counts too — the OS
        // prompt uses whichever modality is enrolled, so either preference
        // should unlock rather than dead-ending on "Face ID not set up".
        _biometricEnabled = faceOn || (status.hasFingerprint && fingerprintOn);
        // Follow the opt-in that is actually carrying the unlock. On a face
        // device where only fingerprint was enabled, the fingerprint
        // preference is the one the user expressed about this gesture.
        _biometricAutoPrompt = faceOn ? autoPromptFace : autoPromptFinger;
      } else if (status.isAvailable && status.hasFingerprint) {
        _availableBiometricType = BiometricType.fingerprint;
        _biometricIcon = Icons.fingerprint;
        _biometricTooltip = 'Fingerprint';
        _canCheckBiometrics = true;
        _biometricEnabled = fingerprintOn;
        _biometricAutoPrompt = autoPromptFinger;
      } else {
        _availableBiometricType = null;
        _canCheckBiometrics = false;
        _biometricEnabled = false;
        _biometricAutoPrompt = false;
      }
    });
  }

  Future<void> _loadStoredUserData() async {
    try {
      // Defense-in-depth: the passcode LOCK screen is only meaningful for a
      // returning user cached on this device. If a fresh user reached it (e.g.
      // via AppRoutes.loginEntry), redirect to the correct full-login screen for
      // the mode instead of dead-ending on a lock with no identity to unlock.
      // A RESET BY SOMEBODY ELSE MUST NOT LAND ON THIS USER'S LOCK SCREEN.
      //
      // This device can hold user A's cached profile while user B completes a
      // reset on it — a shared phone, or a handset that changed hands. Without
      // this check B finishes their reset and is shown A's name and avatar
      // over a passcode pad that will never accept B's new passcode: confusing,
      // a small disclosure of who last used the phone, and a dead end.
      //
      // Peeked rather than consumed: the full login screen we bounce to is
      // what actually uses the value to pre-fill itself.
      final pendingReset = PostResetHandoff.peek();
      if (pendingReset != null && !await _cachedIdentityMatches(pendingReset)) {
        debugPrint('🔒 passcode lock → login: a reset completed for a '
            'different account than the one cached here');
        if (mounted) Get.offNamed(AppRoutes.freshLoginEntry);
        return;
      }

      if (!await LoginFlowResolver.hasCachedReturningUser(
          storage: _secureStorage)) {
        // Log WHICH signal was missing so a wrongful bounce-to-login is
        // diagnosable instead of silent (the previous behaviour gave no clue).
        final phone = await _secureStorage.read(key: 'stored_phone');
        final email = await _secureStorage.read(key: 'stored_email');
        final uid = await _secureStorage.read(key: 'user_id');
        final method = await _secureStorage.read(key: 'login_method');
        final hasPass = await _secureStorage.read(key: 'has_passcode');
        debugPrint('🔒 passcode lock → login: not a cached returning user '
            '(phone=${phone?.isNotEmpty}, email=${email?.isNotEmpty}, '
            'userId=${uid?.isNotEmpty}, login_method=$method, '
            'has_passcode=$hasPass)');
        if (mounted) Get.offNamed(AppRoutes.freshLoginEntry);
        return;
      }

      final firstName = await _secureStorage.read(key: 'user_first_name');
      final lastName = await _secureStorage.read(key: 'user_last_name');
      final avatarUrl = await _secureStorage.read(key: 'user_avatar_url');
      final preferred =
          await _secureStorage.read(key: 'preferred_login_method');
      final hasPassword = await _secureStorage.read(key: 'has_password');

      if (mounted) {
        setState(() {
          _storedFirstName = firstName;
          _storedLastName = lastName;
          _storedAvatarUrl = avatarUrl;
          // Offer the "use email/password" fallback ONLY when the account
          // EXPLICITLY prefers email (and actually has a password) or the whole
          // platform is in email mode. In the phone_passcode default we keep the
          // passcode screen passwordless — the alternate CTA is "switch user", not
          // "use email/password" — even if the account also happens to have a
          // password. This stops the email fallback from showing under the
          // phone_passcode default.
          final prefersEmail =
              preferred == 'email_password' && hasPassword == 'true';
          _isPasswordless =
              !(prefersEmail || FeatureFlags.isEmailPasswordLogin);
        });
      }
    } catch (e) {
      print('Error loading stored user data: $e');
    }
  }

  /// Whether the account just reset is the one cached on this device.
  ///
  /// Compared on DIGITS for a phone — the cache may hold `+2348…` while the
  /// reset flow carries `2348…` or the other way about, and a literal
  /// comparison would call the same person a different one — and
  /// case-insensitively for an email.
  ///
  /// Unknown means MATCH. If the cache holds nothing to compare against, the
  /// checks below already decide what to do, and treating "cannot tell" as a
  /// mismatch would bounce a legitimate returning user off their own lock
  /// screen.
  Future<bool> _cachedIdentityMatches(PostResetIdentity pending) async {
    try {
      if (pending.isEmail) {
        final email = (await _secureStorage.read(key: 'stored_email'))?.trim();
        if (email == null || email.isEmpty) return true;
        return email.toLowerCase() == pending.identifier.toLowerCase();
      }
      final phone = await _secureStorage.read(key: 'stored_phone');
      if (phone == null || phone.trim().isEmpty) return true;
      String digits(String v) => v.replaceAll(RegExp(r'[^0-9]'), '');
      final a = digits(phone);
      final b = digits(pending.identifier);
      if (a.isEmpty || b.isEmpty) return true;
      // One may carry the dialing code and the other not, so compare on the
      // shorter tail rather than demanding equal length.
      final n = a.length < b.length ? a.length : b.length;
      return a.substring(a.length - n) == b.substring(b.length - n);
    } catch (_) {
      // A storage read that throws is not evidence of a different user.
      return true;
    }
  }

  bool get _hasAvatar =>
      _storedAvatarUrl != null && _storedAvatarUrl!.isNotEmpty;

  /// Opens the profile picture full-screen (Hero animation in; tap/close/swipe
  /// to animate back to position). Only when a real avatar is set.
  void _openAvatarFullScreen() {
    final url = _storedAvatarUrl;
    if (url == null || url.isEmpty) return;
    final isRemote = url.startsWith('http://') || url.startsWith('https://');
    FullScreenImageViewer.open(
      context,
      mediaUrl: isRemote ? url : null,
      localPath: isRemote ? null : url,
      heroTag: 'passcode-avatar',
    );
  }

  // Note: the key-tap haptic now fires inside the shared PasscodeKeypad, so
  // these callbacks must NOT also call Haptics.keyTap() (would double-buzz).
  void _onNumberPressed(String number) {
    context.read<AuthenticationCubit>().passcodeLoginDigitEntered(number);
  }

  void _onBackspacePressed() {
    context.read<AuthenticationCubit>().passcodeLoginBackspace();
  }

  /// Auto-logon: the instant the lock screen mounts, fire the native OS biometric
  /// prompt ONCE for a returning user who already opted into biometric login and
  /// has an enrolled sensor. This is a convenience trigger only — it reuses the
  /// exact same [_onBiometricPressed] path a manual tap would, so it can never
  /// bypass the OS secure-enclave check. It silently no-ops (leaving the passcode
  /// keypad) when biometric isn't ready, when the admin flag is off, or when a
  /// login is already under way. Only ever called from initState (never on
  /// lifecycle resume) so dismissing the OS sheet — which fires a resume — can't
  /// loop it, and [_autoPromptAttempted] guards a second attempt within the session.
  Future<void> _maybeAutoLogon() async {
    if (_autoPromptAttempted || !mounted) return;
    // Platform kill-switch first (admin-toggled, no redeploy), then the USER's
    // choice. The admin flag can only ever take auto-logon away; it cannot
    // turn it on for someone who asked to unlock by tapping.
    if (!FeatureFlags.autoBiometricLoginOnLaunch) return;
    if (!_biometricAutoPrompt) return;
    // Only proceed to the native prompt when fully READY: enrolled sensor AND
    // opted-in for Lazervault. Never auto-open the OS-setup / enable-in-app
    // guidance dialogs — those must be user-initiated so launch never nags.
    if (!_biometricEnabled ||
        !_canCheckBiometrics ||
        _availableBiometricType == null) {
      return;
    }
    // Biometric unlock is only a LOCAL gate over the cached session — it rotates
    // the stored `refresh_token`. If the user is genuinely LOGGED OUT (no cached
    // session), auto-prompting would pop Face ID and then dead-end on "Sign in
    // required". So only auto-logon when there's a session to unlock; otherwise
    // leave the passcode keypad for a real re-auth.
    final refresh = await _secureStorage.read(key: 'refresh_token');
    if (!mounted || refresh == null || refresh.isEmpty) return;
    // Don't hijack a self-lock countdown or an in-flight authentication.
    final authState = context.read<AuthenticationCubit>().state;
    if (authState is PasscodeLoginInProgress && authState.isAuthenticating) {
      return;
    }
    _autoPromptAttempted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onBiometricPressed();
    });
  }

  /// Whether a double shake right now should mean anything.
  ///
  /// Every condition here is one where switching automatic off would be a
  /// no-op or a surprise:
  ///   • the user turned the escape off in Settings;
  ///   • automatic is already off, so there is nothing to escape from;
  ///   • no usable biometric, so automatic never fires anyway and the option
  ///     is not even shown in Settings — the two must agree;
  ///   • the app is not on screen. A shake in a pocket or bag must not rewrite
  ///     a security preference. `inactive` counts as on-screen because that is
  ///     what iOS reports while the Face ID sheet covers the app, and that is
  ///     precisely the moment someone reaches for this.
  bool _shakeEscapeArmed() {
    if (!mounted) return false;
    if (!_shakeEscapeEnabled || !_biometricAutoPrompt) return false;
    if (!_biometricEnabled || !_canCheckBiometrics) return false;
    return _lifecycle == AppLifecycleState.resumed ||
        _lifecycle == AppLifecycleState.inactive;
  }

  /// Shake twice on the lock screen to fall back to tap-to-unlock.
  ///
  /// Automatic mode can corner someone: the OS sheet opens on arrival, and on a
  /// face that will not verify (a bad angle, a mask, a twin, sunglasses) it
  /// re-arms over the keypad, while the setting that would stop it sits behind
  /// the login they cannot finish. This is the way out that needs no login.
  ///
  /// It persists, because an escape that lasted one screen would have to be
  /// repeated at every launch. That makes an accidental shake a real setting
  /// change, so it is announced and undoable rather than silent.
  Future<void> _onShakeEscape() async {
    if (!_shakeEscapeArmed()) return;
    // Change the preference for the method that is actually prompting here,
    // not both — silencing fingerprint because a face would not verify would
    // be a setting the user never asked for.
    final isFace = _availableBiometricType == BiometricType.face;
    await serviceLocator<SecureStorageService>()
        .setBiometricAutoPrompt(false, isFace: isFace);
    if (!mounted) return;
    setState(() {
      _biometricAutoPrompt = false;
      // Belt and braces: the auto-prompt is a one-shot per session, but if it
      // has not fired yet this stops it firing after the user just asked it
      // not to.
      _autoPromptAttempted = true;
    });
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          behavior: SnackBarBehavior.floating,
          content: const Text(
            'Automatic unlock turned off. Tap the biometric button to unlock.',
          ),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () async {
              await serviceLocator<SecureStorageService>()
                  .setBiometricAutoPrompt(true, isFace: isFace);
              if (!mounted) return;
              // Restore the preference only. We deliberately do NOT re-fire the
              // prompt: the user is already here with the keypad open, and
              // popping the OS sheet on an UNDO tap is the surprise this whole
              // feature exists to prevent. It applies from the next launch.
              setState(() => _biometricAutoPrompt = true);
            },
          ),
        ),
      );
  }

  /// Whether a swipe up should offer the biometric right now.
  ///
  /// Deliberately independent of the auto-prompt mode: a swipe is an EXPLICIT
  /// request, so someone who chose "when I tap" to stop the sheet opening by
  /// itself should still be able to ask for it.
  bool get _swipeUpReady =>
      _swipeUpEnabled &&
      _biometricEnabled &&
      _canCheckBiometrics &&
      _availableBiometricType != null;

  /// Follow the finger while it drags upward.
  ///
  /// Resistance grows with distance, so the hint eases toward a ceiling rather
  /// than tracking 1:1 — a control that slides as far as you pull reads as
  /// draggable furniture, and this is a hint, not a panel.
  void _onSwipeUpdate(DragUpdateDetails d) {
    if (!_swipeUpReady) return;
    if (_swipeSpring.isAnimating) _swipeSpring.stop();
    // Negative dy is up. Downward drags are ignored rather than pushing the
    // hint below its resting place, which would just look broken.
    final next = _swipeOffset - d.delta.dy;
    final clamped = next.clamp(0.0, _swipeMaxTravel * 1.6);
    // Diminishing returns past the halfway mark.
    setState(() => _swipeOffset = clamped <= _swipeMaxTravel
        ? clamped
        : _swipeMaxTravel + (clamped - _swipeMaxTravel) * 0.35);
  }

  /// Release without completing: spring back with a bounce.
  void _springBack() {
    if (_swipeOffset == 0) return;
    _swipeSpringAnim = Tween<double>(begin: _swipeOffset, end: 0).animate(
      // elasticOut overshoots past rest and settles — the "bounce" that tells
      // the user the gesture was received and simply did not reach far enough.
      CurvedAnimation(parent: _swipeSpring, curve: Curves.elasticOut),
    );
    _swipeSpring
      ..reset()
      ..forward();
  }

  void _onSwipeUp(DragEndDetails d) {
    if (!_swipeUpReady) {
      _springBack();
      return;
    }
    // Upward only, and fast enough to be deliberate. A slow drift while
    // reaching for a keypad digit must not pop the OS sheet. Negative Y is up.
    const threshold = -320.0;
    final fastEnough =
        d.primaryVelocity != null && d.primaryVelocity! <= threshold;
    // A slow, DELIBERATE drag past the ceiling counts too. Velocity alone
    // rejected the careful swipe of someone holding the phone one-handed, who
    // had clearly asked for the biometric.
    final farEnough = _swipeOffset >= _swipeMaxTravel;
    if (!fastEnough && !farEnough) {
      _springBack();
      return;
    }
    // Settle the hint first so it is not left mid-air behind the OS sheet.
    _springBack();
    // _onBiometricPressed already guards re-entrancy and in-flight auth.
    _onBiometricPressed();
  }

  /// A one-line affordance. An invisible gesture helps nobody — if the swipe
  /// is armed, say so, using the name of the biometric this device actually
  /// has rather than a generic "biometrics".
  Widget _swipeUpHint() {
    final label = _availableBiometricType == BiometricType.face
        ? 'Face ID'
        : 'Fingerprint';
    // Progress toward the threshold, 0..1 — drives every cue below so they
    // move together instead of three effects arriving at different moments.
    final t = (_swipeOffset / _swipeMaxTravel).clamp(0.0, 1.0);
    return Transform.translate(
      offset: Offset(0, -_swipeOffset),
      child: Padding(
        padding: EdgeInsets.only(bottom: 14.h),
        child: Opacity(
          // Brightens as it travels, so the hint confirms the gesture is landing
          // before the user has committed to it.
          opacity: 0.55 + 0.45 * t,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                // The chevron leads the label slightly — the same cue a pull-to-
                // refresh gives, so the direction reads without being labelled.
                offset: Offset(0, -6 * t),
                child: Icon(Icons.keyboard_arrow_up_rounded,
                    color: Colors.white.withValues(alpha: 0.55 + 0.45 * t),
                    size: 18.sp + 4.sp * t),
              ),
              SizedBox(width: 4.w),
              Text(
                'Swipe up for $label',
                style: GoogleFonts.inter(
                  color: Colors.white.withValues(alpha: 0.55 + 0.45 * t),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shown only when ALL three agree: the OS can complete it
  /// ([OAuthProviders]), the admin left it enabled ([FeatureFlags], from
  /// GetAuthenticationConfig), and the user didn't hide it in Settings
  /// (_googleLoginOn/_appleLoginOn).
  bool get _showGoogleSignIn =>
      OAuthProviders.googleAvailable &&
      FeatureFlags.isGoogleLoginEnabled &&
      _googleLoginOn;
  bool get _showAppleSignIn =>
      OAuthProviders.appleAvailable &&
      FeatureFlags.isAppleLoginEnabled &&
      _appleLoginOn;

  /// Voice sign-in shows only when the admin toggle is ON (default OFF). The
  /// user's own enrolment is checked when the mic is tapped, not here — an
  /// enabled-but-unenrolled user is walked through enrolment by _onVoicePressed.
  bool get _showVoiceSignIn => FeatureFlags.isVoiceLoginEnabled;

  bool get _biometricActionAvailable =>
      (_canCheckBiometrics && _availableBiometricType != null) ||
      (Platform.isAndroid && _canEnrollBiometric);

  /// The visible alternate-auth buttons, in display order (Google, biometric,
  /// voice, Apple). Any may be absent; [_spacedRow] joins them evenly.
  List<Widget> _alternateAuthActions(ColorScheme colorScheme) {
    return [
      if (_showGoogleSignIn)
        GoogleRoundIconButton(size: 34.w, onPressed: _onGooglePressed),
      if (_biometricActionAvailable)
        _buildIconButton(
          icon: _biometricIcon,
          child: _availableBiometricType == BiometricType.face
              ? FaceIdIcon(size: 26.sp, color: Colors.white)
              : FingerprintIcon(size: 26.sp, color: Colors.white),
          onPressed: _onBiometricPressed,
          iconColor: Colors.white,
          colorScheme: colorScheme,
          tooltip: _biometricTooltip,
        ),
      if (_showVoiceSignIn)
        _buildIconButton(
          icon: Icons.mic_none_outlined,
          onPressed: _onVoicePressed,
          iconColor: Colors.white,
          colorScheme: colorScheme,
          tooltip: 'Voice login',
        ),
      if (_showAppleSignIn)
        AppleRoundIconButton(size: 34.w, onPressed: _onApplePressed),
    ];
  }

  /// Interleave a fixed 14.w gap between visible actions (no leading/trailing).
  List<Widget> _spacedRow(List<Widget> actions) {
    final out = <Widget>[];
    for (var i = 0; i < actions.length; i++) {
      if (i > 0) out.add(SizedBox(width: 14.w));
      out.add(actions[i]);
    }
    return out;
  }

  /// Google/Apple from the lock screen sign in as WHOEVER the provider
  /// verifies — the cubit + backend resolve the account; a mismatch with the
  /// remembered user on this screen simply logs into the verified account.
  /// The AuthenticationLoading/Success/2FA states ride this screen's existing
  /// BlocConsumer, so navigation and gates match a passcode login.
  void _onGooglePressed() {
    // A social sign-in may resolve to a DIFFERENT account than the cached one on
    // this lock screen (the user can pick any Google account = a switch), so
    // from here on the loading scrim must drop the cached "Hey <name>" greeting
    // until the backend tells us who actually signed in.
    setState(() => _socialInProgress = true);
    context.read<AuthenticationCubit>().signInWithGoogle();
  }

  void _onApplePressed() {
    setState(() => _socialInProgress = true);
    context.read<AuthenticationCubit>().signInWithApple();
  }

  void _onBiometricPressed() async {
    final currentState = context.read<AuthenticationCubit>().state;
    final isAuthenticating = currentState is PasscodeLoginInProgress &&
        currentState.isAuthenticating;
    if (isAuthenticating) return;
    // Re-entrancy guard: a double-tap must not stack two sheets/dialogs.
    if (_biometricFlowInProgress) return;
    _biometricFlowInProgress = true;
    try {
      await _runBiometricFlow();
    } finally {
      _biometricFlowInProgress = false;
    }
  }

  Future<void> _runBiometricFlow() async {
    // Re-detect fresh: the user may have just enrolled/removed a biometric in
    // the OS since this screen was built, so the decision tree acts on reality.
    await _checkBiometricCapabilities();
    if (!mounted) return;

    final label = _availableBiometricType == BiometricType.face
        ? 'Face ID'
        : 'Fingerprint';

    // Observability: record the detection decision so a store device that never
    // reaches the OS prompt is diagnosable in Loki.
    AppLogger.event('biometric_login', 'flow_start',
        screen: 'passcode_lock',
        fields: {
          'can_check': _canCheckBiometrics,
          'type': _availableBiometricType?.name ?? 'none',
          'enabled': _biometricEnabled,
        });

    // 1) No usable, enrolled sensor → modal guiding OS setup (screen lock +
    // enrol). Covers both "sensor present, nothing enrolled" and "no sensor".
    if (!_canCheckBiometrics || _availableBiometricType == null) {
      await _showOsSetupDialog(label);
      return;
    }

    // 2) Enrolled in the OS but not switched on for Lazervault → point at the
    // passcode keypad (Settings needs a live session to arm it).
    if (!_biometricEnabled) {
      await _showEnableInAppDialog(label);
      return;
    }

    // 3) Ready → fire the NATIVE OS prompt DIRECTLY. No wrapper sheet, no scan
    // animation, no artificial success delay — the whole point is speed: the
    // instant the OS (secure enclave) approves, we sign in. We only ever get a
    // yes/no from the OS; there is no in-app match to render.
    final reason = _availableBiometricType == BiometricType.face
        ? 'Look at your device to sign in to Lazervault'
        : 'Place your finger on the sensor to sign in to Lazervault';
    final result = await _bio.authenticate(reason: reason);
    if (!mounted) return;
    AppLogger.event('biometric_login', 'os_prompt_outcome',
        screen: 'passcode_lock', fields: {'outcome': result.outcome.name});
    switch (result.outcome) {
      case BiometricAuthOutcome.success:
        // OS approved → log in immediately.
        await _completeBiometricLogin();
        break;
      case BiometricAuthOutcome.notEnrolled:
      case BiometricAuthOutcome.passcodeNotSet:
        // Enrolment/screen-lock removed since detection → OS-setup guidance.
        await _showOsSetupDialog(label);
        break;
      case BiometricAuthOutcome.failed:
        // Cancelled or didn't match — the OS already gave its own feedback and
        // the passcode keypad is right in front of the user. Say nothing.
        break;
      case BiometricAuthOutcome.lockedOut:
      case BiometricAuthOutcome.permanentlyLockedOut:
      case BiometricAuthOutcome.notAvailable:
      case BiometricAuthOutcome.error:
        _showErrorSnackbar(
            label,
            BiometricService.messageFor(result, label: label.toLowerCase()) ??
                'Please use your passcode.');
        break;
    }
  }

  /// Modal: hardware present but nothing enrolled (or no device passcode).
  Future<void> _showOsSetupDialog(String label) async {
    final action = await BiometricSetupDialog.show(
      context,
      kind: BiometricSetupKind.notEnrolledInOs,
      label: label,
    );
    if (action == BiometricSetupAction.primary) {
      await _bio.openOsEnrollment();
      // didChangeAppLifecycleState re-detects on return, flipping the button live.
    }
  }

  /// Enrolled in the OS but biometric login isn't switched on for Lazervault
  /// yet. It can ONLY be turned on from an authenticated session (Settings →
  /// Biometric Login arms the durable token from the live session), so from
  /// this pre-login screen we do NOT deep-link to the settings toggle — that
  /// screen can't do anything without a session and would dead-end. Instead we
  /// point the user at the passcode keypad that's already in front of them;
  /// after they sign in once they can enable $label in Settings.
  Future<void> _showEnableInAppDialog(String label) async {
    _showErrorSnackbar('$label not turned on yet',
        'Sign in with your passcode, then turn on $label in Settings → Biometric Login.');
  }

  void _onVoicePressed() async {
    final currentState = context.read<AuthenticationCubit>().state;
    final isAuthenticating = currentState is PasscodeLoginInProgress &&
        currentState.isAuthenticating;
    if (isAuthenticating) return;

    // "Voice = password": the cached identity (from a prior login on this
    // device) tells us WHO to verify + mint for; the voice IS the credential.
    // We need user_id (to look up the voiceprint) + the account phone (to mint
    // via the trusted admin path). Unlike the old flow, this does NOT need a
    // still-valid cached session — the minted session is fresh.
    final userId = await _secureStorage.read(key: 'user_id');
    final phone = await _secureStorage.read(key: 'stored_phone');
    if (!mounted) return;
    if (userId == null || userId.isEmpty) {
      _showErrorSnackbar('Voice Login',
          'Please log in with your passcode first to set up voice login.');
      return;
    }
    if (phone == null || phone.isEmpty) {
      // Voice login mints via the phone-based admin path; phone-primary
      // (passwordless) accounts always cache a phone. Rare email-only accounts
      // have none → guide to the passcode.
      _showErrorSnackbar('Voice Login',
          'Voice login needs a phone number on your account. Use your passcode.');
      return;
    }

    // SINGLE SOURCE OF TRUTH: the SERVER voiceprint (shared with the voice
    // agents), not the local `voice_login_enabled` flag. Enrolled anywhere
    // (login setup OR a voice agent, on any device) ⇒ usable here.
    final mgr = VoiceActivationManager();
    final enrolled = await mgr.isVoiceEnrolled(userId);
    if (!mounted) return;

    if (!enrolled) {
      // Not enrolled yet → enroll right here via the SAME flow the voice agents
      // use (enroll-on-first-use). Its completion syncs the login preference +
      // status cache. If the user backs out, don't proceed.
      final activated = await mgr.activateVoice(context, userId);
      if (!activated || !mounted) return;
    } else if (!_voiceEnabled) {
      // Enrolled on the server but the local "offer voice at login" preference
      // was off (e.g. enrolled via a voice agent) → self-heal it so the two
      // flows agree.
      try {
        await serviceLocator<SecureStorageService>().setVoiceLoginEnabled(true);
      } catch (_) {}
      _voiceEnabled = true;
    }

    // SERVER-attested voice login → a REAL, fresh session (the server verifies
    // the voiceprint + mints; a tampered client can't bypass it).
    final result =
        await VoiceLoginSheet.show(context, userId: userId, phone: phone);
    if (result == null || !result.hasSession || !mounted) return;

    // Persist the freshly-minted tokens, THEN complete login using them (this
    // is what makes voice a primary credential — it works even if the old
    // cached session was expired/revoked).
    await _secureStorage.write(key: 'access_token', value: result.accessToken!);
    await _secureStorage.write(
        key: 'refresh_token', value: result.refreshToken!);
    await _secureStorage.write(key: 'user_id', value: result.userId ?? userId);
    if (!mounted) return;
    await _completeBiometricLogin();
  }

  /// Shared post-biometric/voice success path.
  ///
  /// IMPORTANT: fingerprint/Face-ID/voice are only a LOCAL gate — they don't
  /// identify a user by themselves. The actual account is the one whose session
  /// (refresh_token) is cached on this device from the last passcode login. So
  /// we (1) rotate that cached session with the backend (catches a revoked
  /// device/session), then (2) HYDRATE the real user profile from the rotated
  /// token. Without step 2 the app opened on a valid session but with no
  /// in-memory profile → the dashboard greeted a nameless "guest".
  ///
  /// `refreshProfile()` emits AuthenticationSuccess, which this screen's
  /// BlocConsumer listener handles exactly like a passcode login (loads the
  /// ProfileCubit, runs the signup-resume / verification / transaction-PIN
  /// gates, then navigates) — so biometric login lands as the REAL user and
  /// takes the same post-login path.
  Future<void> _completeBiometricLogin() async {
    // The whole "load profile via the cached session → hydrate → BlocConsumer
    // navigates" tail (+ network-vs-revoked classification) lives in the shared
    // SessionLoginCompleter mixin, reused by the email sign-in screen too.
    final outcome = await completeSessionLogin(flow: 'biometric_login');
    if (!mounted) return;
    switch (outcome) {
      case SessionLoginOutcome.success:
        break; // AuthenticationSuccess → BlocConsumer runs gates + navigates.
      case SessionLoginOutcome.revoked:
        _showErrorSnackbar(
            'Sign in required', 'Please sign in with your passcode.');
        break;
      case SessionLoginOutcome.network:
        _showErrorSnackbar('Connection problem',
            'Couldn\'t reach Lazervault. Check your connection and try again.');
        break;
    }
  }

  /// Refresh the active platform auth mode from the backend so the "Sign Up"
  /// CTA routes to the PHONE signup — this is a passcode screen, so that is the
  /// flow the user is in, whatever the platform default says — even
  /// if the cached value is stale (e.g. first launch after an admin flip).
  Future<void> _refreshAuthMode() async {
    try {
      final res = await serviceLocator<IAuthRepository>()
          .getAuthenticationMode()
          .timeout(const Duration(seconds: 3));
      res.fold((_) {}, (mode) {
        FeatureFlags.setAuthenticationMode(mode);
        if (mounted) setState(() {});
      });
    } catch (_) {/* best-effort — keep cached value */}
  }

  /// Bottom CTA. Passwordless (phone+passcode) accounts "Switch User" via a
  /// phone+passcode login for a DIFFERENT user (which updates the cached user);
  /// email/password accounts switch via the full email+password login.
  void _switchToAlternateLogin() {
    if (_isPasswordless) {
      Get.toNamed(AppRoutes.phonePasscodeLogin);
    } else {
      // offAllNamed clears the stack, which is normally how a RESUMPTION
      // looks — so without saying otherwise the destination would offer
      // "log in as <previous user>" to somebody who just asked for a
      // different account. See ExistingUserPasscodeCta.
      Get.offAllNamed(
        AppRoutes.emailSignIn,
        arguments: {ExistingUserPasscodeCta.switchUserArg: true},
      );
    }
  }

  /// "Forgot your passcode?": passwordless accounts reset via a phone-OTP flow;
  /// email/password accounts recover by logging in with their password first.
  void _onForgotPasscode() {
    if (_isPasswordless) {
      Get.toNamed(AppRoutes.forgotPasscodePhone);
    } else {
      Get.toNamed(AppRoutes.emailSignIn,
          arguments: {'fromForgotPasscode': true});
    }
  }

  void _showErrorSnackbar(String title, String message) {
    if (mounted && Get.isSnackbarOpen == false) {
      Get.snackbar(
        title,
        message,
        backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: EdgeInsets.all(15.w),
        borderRadius: 10.r,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final availableHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;

    // Determine display name
    String displayName = 'Welcome Back 👋';
    if (_storedFirstName != null && _storedFirstName!.isNotEmpty) {
      displayName = 'Hey ${_storedFirstName!} 👋';
    }

    return BlocConsumer<AuthenticationCubit, AuthenticationState>(
      // Only react on a real transition INTO AuthenticationSuccess. The
      // re-entrant getUserProfile→updateCurrentUser loop re-emits it, which
      // previously re-ran the dashboard navigation (multiple slide-ins).
      listenWhen: (prev, curr) {
        // React only on a genuine transition INTO a terminal state, so a re-emit
        // of the same success/failure never re-runs navigation or re-shows the
        // error snackbar (matches email_sign_in_screen).
        if (curr is AuthenticationSuccess)
          return prev is! AuthenticationSuccess;
        if (curr is AuthenticationFailure)
          return prev is! AuthenticationFailure;
        return true;
      },
      listener: (context, state) {
        if (state is LoginTwoFactorRequired) {
          // 2FA enabled: collect the 2FA code (self-contained screen + cubit).
          // On SUCCESS the 2FA screen does offAllNamed (this route is torn down,
          // mounted==false below). On BACK-OUT it returns here with the app-wide
          // cubit still parked in LoginTwoFactorRequired — re-arm a clean
          // PasscodeLoginInProgress so the keypad shows and digits work again
          // (otherwise the lock screen is stuck on a spinner). Capture the cubit
          // synchronously so we don't touch context across the async gap.
          final authCubit = context.read<AuthenticationCubit>();
          // NAVIGATION IS NOW THE 2FA SCREEN'S JOB, NOT THIS ONE'S.
          //
          // The 2FA screen is pushed with the SAME app-wide cubit, so this
          // route stays mounted underneath and its listener fires again on the
          // AuthenticationSuccess that verifying emits. Both then called
          // goAfterLogin — the same destination, so never a wrong landing, but
          // two offAllNamed calls whose order depends on whether the bloc
          // stream's microtask beats the screen's `await` continuation.
          //
          // Claiming _navigated here hands ownership over for good: this
          // listener stops routing the moment the handoff happens, and the 2FA
          // screen is the single owner. It has to be the one that keeps it —
          // the PHONE login screen has no AuthenticationCubit listener at all,
          // so 2FA from that path would go nowhere if the screen stopped
          // navigating.
          _navigated = true;
          Get.to(() => BlocProvider.value(
                value: serviceLocator<AuthenticationCubit>(),
                child: TwoFactorVerificationScreen(
                  twoFactorToken: state.twoFactorToken,
                  method: state.method,
                ),
              ))?.then((_) {
            // Backed out without verifying: take ownership back, or the keypad
            // would be live again with navigation permanently disabled.
            if (mounted) {
              _navigated = false;
              authCubit.startPasscodeLogin();
            }
          });
          return;
        }
        if (state is LoginStepUpRequired) {
          // Risk-based step-up: collect the OTP (self-contained screen).
          // Same re-arm-on-return as the 2FA branch above.
          final authCubit = context.read<AuthenticationCubit>();
          // Same handoff as the 2FA branch above, for the same reason: the OTP
          // screen scopes the SAME app-wide cubit, so this route stays mounted
          // and would route again on the AuthenticationSuccess that verifying
          // the step-up emits — while login_otp_screen also calls
          // goAfterLogin.
          _navigated = true;
          Get.to(() => LoginOtpScreen(
                stepUpToken: state.stepUpToken,
                method: state.method,
                destination: state.destination,
                expiresInSeconds: state.expiresInSeconds,
                knownDevice: state.knownDevice,
              ))?.then((_) {
            if (mounted) {
              _navigated = false;
              authCubit.startPasscodeLogin();
            }
          });
          return;
        }
        if (state is AuthenticationSuccess) {
          // Navigate exactly once — guards against any late re-emission slipping
          // past listenWhen (e.g. before this route is torn down by offAllNamed).
          if (_navigated) return;
          _navigated = true;
          // Load user profile after successful authentication
          context.read<ProfileCubit>().getUserProfile();
          final user = state.profile.user;
          // Backend-authoritative resume: if the BACKEND says this user's signup
          // is incomplete (users.current_signup_step / signup_status, returned in
          // the login response), drop them at the right step rather than the
          // dashboard — robust to quitting mid-onboarding / reinstalling, since
          // it does not depend on local signup-draft state. Same logic the email
          // sign-in uses, so resumption is identical on both login surfaces.
          // One router for every auth surface. The branches that used to live
          // here — backend resume, the phone re-verification gate, the
          // transaction-PIN gate — are all in resolvePostLoginRoute now, along
          // with the identity-verification gate this screen never had. See
          // post_login_navigator.dart for why the inputs travel together too.
          goAfterLogin(user);
        } else if (state is AuthenticationFailure) {
          // A social sign-in (Google/Apple) failed. The cubit already surfaced
          // the error snackbar; re-arm the keypad so the lock screen returns
          // from the loading scrim instead of spinning forever, and clear the
          // social flag so the cached greeting comes back.
          if (_socialInProgress) {
            _socialInProgress = false;
            context.read<AuthenticationCubit>().startPasscodeLogin();
          }
        } else if (state is PasscodeLoginInProgress) {
          // Back on the keypad (e.g. a cancelled social sheet re-emitted this) —
          // the personalised greeting is correct again.
          if (_socialInProgress) _socialInProgress = false;
          if (state.errorMessage != null && state.errorMessage != _lastError) {
            _lastError = state.errorMessage;
            // Login blocked because email verification is required + pending →
            // guide to the (public) email-verify screen, which returns to login.
            final lockUntil = parseAccountLockUntil(state.errorMessage);
            if (lockUntil != null) {
              // Account is locked (self-lock or failed-login lockout) → show a
              // blocking countdown modal instead of a wrong-passcode shake.
              showAccountLockedModal(context, lockUntil,
                  selfLock: isSelfLock(state.errorMessage),
                  fraudFreeze: isFraudFreeze(state.errorMessage));
            } else if (state.errorMessage!
                .toLowerCase()
                .contains('email_not_verified')) {
              // ROUTING, NOT A BANNER — so it must survive a repeat.
              //
              // _lastError exists to shake the dots once per distinct error
              // rather than on every rebuild. Navigation was later folded
              // inside that same guard, which made it de-dupe on the MESSAGE
              // TEXT. Get.toNamed PUSHES the verification screen on top, so
              // this widget is never disposed and _lastError survives; when
              // the user came back and re-entered their passcode the refusal
              // was byte-identical, the guard swallowed it, and because
              // email_not_verified maps to suppressBanner there was no
              // snackbar either. The screen did nothing at all, for ever.
              // (Reported 2026-11-19 by a user stuck on exactly this.)
              //
              // Clearing _lastError when the pushed route pops re-arms the
              // branch, so every return-and-retry routes again. The shake's
              // own de-dupe is untouched.
              // Through the shared helper, which also carries the address
              // auth-service attached to the refusal — without it this screen
              // opened the code field with no inbox named and no address to
              // resend to.
              routeToVerificationGate(
                state.errorMessage,
                returnTo: AppRoutes.passcodeLogin,
                onReturn: () {
                  if (mounted) _lastError = null;
                },
              );
            } else {
              // Wrong passcode → shake the dots + a heavy haptic, once per error.
              _passcodeShakeKey.currentState?.shake();
              Haptics.error();
            }
          } else if (state.errorMessage == null) {
            _lastError = null;
          }
        }
      },
      builder: (context, state) {
        // Between states: at mount (before startPasscodeLogin lands in its
        // post-frame callback) and again once a biometric unlock succeeds,
        // through to the route swap. It used to be a bare scrim with a small
        // unlabelled loader, which after Face ID read as "the app went black
        // and then the dashboard appeared". Same scrim — so there is no jump
        // to or from the keypad — with the greeting kept and the wait named.
        if (state is! PasscodeLoginInProgress) {
          return Stack(
            children: [
              Positioned.fill(
                child: Container(color: Colors.black.withValues(alpha: 0.65)),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LazerVaultLoader.small(),
                    SizedBox(height: 18.h),
                    Text(
                      // Drop the cached "Hey <name>" during a social sign-in:
                      // the account isn't known until the provider + backend
                      // resolve it, and it may be a different user (a switch).
                      _socialInProgress ? 'Just a moment 👋' : displayName,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      _socialInProgress
                          ? 'Signing you in with your account…'
                          : 'Signing you in…',
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final passcodeState = state;
        final enteredPasscode = passcodeState.enteredPasscode;
        final isAuthenticating = passcodeState.isAuthenticating;

        return Stack(
          children: [
            Positioned.fill(
              child: Container(color: Colors.black.withValues(alpha: 0.65)),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: availableHeight,
                    ),
                    child: Column(
                      // OS-lock-screen layout: the identity + passcode dots are
                      // pinned to the TOP, and the keypad + its actions are
                      // anchored to the BOTTOM (the keypad sits low like a system
                      // keyboard). The flexible gap between the two groups is what
                      // visually separates the "who you are" zone from the "enter
                      // your code" zone. On short screens the content grows past
                      // the viewport and the SingleChildScrollView scrolls, so
                      // nothing is ever clipped.
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // ================= TOP ZONE: identity + dots =================
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              // Smaller top inset so the identity block sits just
                              // below the status bar without crowding it.
                              padding: EdgeInsets.only(top: 16.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Per spec: passcode screen shows the app logo on
                                  // a brand-purple halo when no profile picture is
                                  // set (NOT initials — we don't want to flash a
                                  // stranger's initials before they've signed in).
                                  // Compact sign-in avatar inside a styled ring so
                                  // it reads as a framed element, not a plain
                                  // circle — consistent with the drawer / account /
                                  // settings avatars.
                                  GestureDetector(
                                    // Tap the profile picture to view it
                                    // full-screen (Hero in; tap/close/swipe to
                                    // animate back). Only when a real avatar is
                                    // set — no-op for the logo.
                                    onTap: _hasAvatar
                                        ? _openAvatarFullScreen
                                        : null,
                                    child: Hero(
                                      tag: 'passcode-avatar',
                                      child: Container(
                                        padding: EdgeInsets.all(3.r),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Colors.white
                                                  .withValues(alpha: 0.35),
                                              const Color(0xFF4834D4)
                                                  .withValues(alpha: 0.5),
                                            ],
                                          ),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.3),
                                            width: 2,
                                          ),
                                        ),
                                        child: UserAvatar(
                                          size: 52.r,
                                          imageUrl: _storedAvatarUrl,
                                          firstName: _storedFirstName,
                                          lastName: _storedLastName,
                                          fallbackMode:
                                              UserAvatarFallback.appLogo,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Text(
                                    displayName,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 15.h),
                            Text(
                              'Enter your Passcode',
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            SizedBox(height: 28.h),
                            ShakeWidget(
                              key: _passcodeShakeKey,
                              child: PasscodeDots(
                                length: _passcodeLength,
                                filled: enteredPasscode.length,
                              ),
                            ),
                          ],
                        ),

                        // =========== BOTTOM ZONE: keypad + actions ===========
                        // Kept together at the bottom so the keypad reads as the
                        // primary, always-at-the-bottom input surface.
                        //
                        // SWIPE UP TO UNLOCK is bound to this zone rather than
                        // the whole screen on purpose: the page body is a
                        // SingleChildScrollView with bouncing physics, so a
                        // screen-wide vertical-drag recogniser would compete
                        // with the scroller in the gesture arena and lose (or
                        // worse, win intermittently on short screens where the
                        // content actually scrolls). This zone never scrolls.
                        //
                        // Dragging does not conflict with the keypad: digits are
                        // taps, and a tap never becomes a drag.
                        GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onVerticalDragUpdate: _onSwipeUpdate,
                          onVerticalDragCancel: _springBack,
                          onVerticalDragEnd: _onSwipeUp,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_swipeUpReady) _swipeUpHint(),
                              PasscodeKeypad(
                                onDigit: _onNumberPressed,
                                onBackspace: _onBackspacePressed,
                                disabled: isAuthenticating,
                                // The buffer lives on the cubit here, not in
                                // this widget; read it from the same state
                                // the dots are painted from so the two can
                                // never disagree about whether anything has
                                // been typed.
                                hasEntry: state is PasscodeLoginInProgress &&
                                    state.enteredPasscode.isNotEmpty,
                              ),
                              SizedBox(height: 10.h),
                              // "Forgot passcode" (left) and "Switch user" (right)
                              // flank the keypad's edges — secondary actions that
                              // belong to the keypad, aligned under its outer
                              // columns like an OS lock screen's corner actions.
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: _buildFlankAction(
                                      text: 'Forgot your passcode?',
                                      onPressed: isAuthenticating
                                          ? null
                                          : _onForgotPasscode,
                                      align: TextAlign.left,
                                      isAuthenticating: isAuthenticating,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Flexible(
                                    child: _buildFlankAction(
                                      text: _isPasswordless
                                          ? 'Switch user'
                                          : 'Use email/password',
                                      onPressed: isAuthenticating
                                          ? null
                                          : _switchToAlternateLogin,
                                      align: TextAlign.right,
                                      isAuthenticating: isAuthenticating,
                                      emphasized: true,
                                    ),
                                  ),
                                ],
                              ),
                              // "Need help signing in?" USED TO SIT HERE.
                              //
                              // It has moved to a support icon in the top-right
                              // corner (see _supportCorner). The route out is
                              // unchanged and still the only one that works
                              // without a session — what changed is that it no
                              // longer spends vertical space in the stack BELOW
                              // the keypad, where every pixel pushes the keypad
                              // up the screen.
                              SizedBox(height: 4.h),
                              // Alternate auth (biometrics + voice), dropped to the
                              // lower part of the screen — or the submit loader in
                              // its place while a passcode is being verified.
                              isAuthenticating
                                  ? Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 6.h),
                                      child: const Center(
                                          child: LazerVaultLoader.small()),
                                    )
                                  // Alternate-auth actions: Google, biometric, voice
                                  // (mic), Apple — each optional. Built as a list and
                                  // joined with even 14.w spacers so any subset stays
                                  // centred without stray/double gaps (e.g. voice off
                                  // by admin, or no biometric enrolled).
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: _spacedRow(
                                          _alternateAuthActions(colorScheme)),
                                    ),
                              SizedBox(height: 8.h),
                              // Sign up — the very bottom action.
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    "Don't have an account?",
                                    style: textTheme.bodyMedium?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.7),
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  TextButton(
                                    onPressed: isAuthenticating
                                        ? null
                                        : () => Get.offAllNamed(
                                            AppRoutes.phoneEntry),
                                    // Shrink the tap padding so "Sign Up" sits inline
                                    // with the question text instead of floating high.
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 4.w, vertical: 4.h),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      "Sign Up",
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: isAuthenticating
                                            ? Colors.grey
                                            : Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Bottom breathing room so the signup row clears the
                              // device gesture bar / screen edge (outer SafeArea
                              // already accounts for the system inset).
                              SizedBox(height: 10.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // SUPPORT, IN THE CORNER, OVERLAID ON THE STACK.
            //
            // A Stack child rather than a row in the column on purpose: the
            // body is a spaceBetween Column whose bottom group holds the
            // keypad, so ANY widget added to that column pushes the keypad
            // further up the screen. That is what made the keypad read as
            // sitting near the top, and it is why this is the one place a new
            // control can go for free.
            //
            // THE ONLY ROUTE OUT FOR SOMEBODY THE LOCK WILL NOT LET PAST.
            // "Forgot your passcode?" and "Switch user" both assume the problem
            // is one this screen can solve. When it is not — an email that will
            // not verify, a reset that never arrives, a state that refuses to
            // resume — every other support route in the app needs a session,
            // which is the thing they do not have. This files a ticket without
            // one, so it must stay reachable.
            Positioned(
              top: 4.h,
              right: 8.w,
              child: SafeArea(
                child: IconButton(
                  onPressed: isAuthenticating
                      ? null
                      : () => LockedOutSupport.open(
                            context,
                            stuckOn: 'Passcode screen',
                          ),
                  // Named for screen readers and for a long-press, since a
                  // glyph alone does not say "support" to everyone.
                  tooltip: 'Need help signing in?',
                  // THE SAME GLYPH THE DASHBOARD'S SUPPORT DESK USES
                  // (SupportDeskHeaderButton: Icons.headset_mic_outlined).
                  //
                  // A question mark reads as "help with this screen" — a hint
                  // about the passcode itself. This is not that: it opens a
                  // support ticket with a human, from the one screen where the
                  // customer has no session and no other way to reach anybody.
                  // Using the mark the app already means "support by" keeps
                  // that promise consistent wherever they see it.
                  icon: Icon(
                    Icons.headset_mic_outlined,
                    color: Colors.white
                        .withValues(alpha: isAuthenticating ? 0.25 : 0.65),
                    size: 22.sp,
                  ),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints:
                      BoxConstraints.tightFor(width: 40.w, height: 40.w),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// A compact secondary action that flanks an edge of the keypad ("Forgot
  /// your passcode?" left, "Switch user" right). Hugs its outer edge, shrinks
  /// its tap padding so it aligns under the keypad's outer column, and
  /// ellipsizes rather than overflowing the row on narrow screens.
  Widget _buildFlankAction({
    required String text,
    required VoidCallback? onPressed,
    required TextAlign align,
    required bool isAuthenticating,
    bool emphasized = false,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 6.h),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: align == TextAlign.left
            ? Alignment.centerLeft
            : Alignment.centerRight,
      ),
      child: Text(
        text,
        textAlign: align,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.bodySmall?.copyWith(
          fontSize: 13.sp,
          color: isAuthenticating
              ? Colors.white.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: emphasized ? 0.95 : 0.8),
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildIconButton({
    IconData? icon,
    // A prebuilt glyph, for the icons Material has no good version of. Takes
    // precedence over [icon]; IconButton's own `color` cannot tint a painted
    // child, so such a child arrives already coloured.
    Widget? child,
    required VoidCallback? onPressed,
    required ColorScheme colorScheme,
    required Color iconColor,
    String? tooltip,
  }) {
    assert(icon != null || child != null, 'icon button needs an icon or child');
    // SIZED EXPLICITLY, because a bare IconButton does not take its height
    // from its icon: Material gives it a 48x48 minimum and 8px of padding
    // whatever iconSize says. So these sat 48h tall next to the 34w
    // Google/Apple buttons, and on this screen a tall row below the keypad
    // does not just look loose — the body is a spaceBetween Column with the
    // keypad anchored to the bottom group, so every pixel here PUSHES THE
    // KEYPAD UP. That is what made the keypad read as sitting near the top.
    //
    // 34 keeps these the same size as the Google/Apple buttons beside them and
    // stays a comfortable target for a secondary action with 14.w of clear
    // space on either side.
    return IconButton(
      icon: child ?? Icon(icon),
      tooltip: tooltip,
      iconSize: 26.sp,
      color: onPressed == null ? Colors.grey : iconColor,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: BoxConstraints.tightFor(width: 34.w, height: 34.w),
      splashRadius: 22.r,
    );
  }
}
