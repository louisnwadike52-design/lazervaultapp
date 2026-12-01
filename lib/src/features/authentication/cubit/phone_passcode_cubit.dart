import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lazervault/core/services/device_login_history.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/core/services/signup_state_service.dart';
import 'package:lazervault/core/services/user_switch_purge.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/services/secure_storage_service.dart';
import '../domain/entities/profile_entity.dart';
import '../domain/repositories/i_auth_repository.dart';
import 'phone_passcode_state.dart';
import 'package:lazervault/src/features/authentication/domain/signup_phone_rules.dart';

/// Drives the dedicated "Phone Number + Passcode" authentication flow
/// (signup + login). Mirrors the responsibilities the [AuthenticationCubit]
/// has for the email/password flow, but scoped to the phone-primary surface.
///
/// Working data collected across the multi-screen signup journey (phone,
/// signupToken, passcode, names) lives on the cubit and is persisted to secure
/// storage (the signup-token + phone, NOT the passcode) so a kill/restart can
/// resume. Session persistence on success replicates exactly what
/// [AuthenticationCubit] writes after a login, plus `login_method` set to
/// `phone_passcode` and `stored_phone` as the per-account identifier.
class PhonePasscodeCubit extends Cubit<PhonePasscodeState> {
  final IAuthRepository _authRepository;
  final FlutterSecureStorage _storage;
  final SignupStateService _signupStateService;

  PhonePasscodeCubit({
    required IAuthRepository authRepository,
    required FlutterSecureStorage storage,
    required SignupStateService signupStateService,
  })  : _authRepository = authRepository,
        _storage = storage,
        _signupStateService = signupStateService,
        super(const PhonePasscodeInitial()) {
    // Best-effort resume: re-hydrate the in-progress signup draft (phone +
    // signupToken) so a restart mid-flow can continue without re-doing OTP.
    //
    // The future is KEPT, not discarded. `/phoneEntry` builds a fresh cubit
    // (`_phoneSignup(reset: true)` in app_router), so a resumed flow starts
    // with `_phone = ''` and only gets it back when this load finishes — and
    // it is several Keystore-backed reads. A submit that overtakes it sends an
    // empty phone to a server that requires one. See [_draftReady].
    _draftReady = _loadPersistedDraft();
    unawaited(_draftReady);
  }

  /// Completes when the persisted draft has been read (or failed to read).
  /// Awaited by every submit that depends on the restored phone/token.
  late final Future<void> _draftReady;

  /// Waits for the draft, but never forever: the reads are best-effort and a
  /// locked keystore must not leave the user staring at a spinner. On timeout
  /// the guards below still catch the missing phone and say so honestly.
  Future<void> _awaitDraft() =>
      _draftReady.timeout(const Duration(seconds: 3), onTimeout: () {});

  // ── Session storage keys (kept in sync with AuthenticationCubit) ─────────
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';

  // ── Phone-signup draft keys (best-effort resume; passcode never stored) ──
  static const String _draftPhoneKey = 'phone_signup_phone';
  static const String _draftCountryKey = 'phone_signup_country';
  static const String _draftTokenKey = 'phone_signup_token';
  // 'true' when the user skipped phone verification — persisted so a resume can
  // continue the skipped journey (no token, phone_verified=false) rather than
  // forcing a restart.
  static const String _draftSkippedKey = 'phone_signup_skipped';
  // Epoch-ms the draft was last advanced. A draft older than [_draftTtl] is
  // discarded on load so a long-abandoned signup never resumes into a broken
  // state (e.g. a server-side OTP row that's since been cleaned up).
  static const String _draftTsKey = 'phone_signup_ts';
  static const Duration _draftTtl = Duration(hours: 24);

  // ── In-memory working data for the signup journey ────────────────────────
  String _phone = '';
  String _countryCode = 'NG';
  String? _signupToken;
  String _passcode = '';
  // True when the user skipped phone verification ("for now"): signup proceeds
  // with no token and the account is created phone_verified=false.
  bool _verificationSkipped = false;

  // Personal details are STASHED on the details step and the account is created
  // later — on the dedicated email step — once the user supplies the email that
  // is then verified (so the verify code is sent at the right moment).
  String _firstName = '';
  String _lastName = '';

  /// Optional; empty for most people. Never gates the submit.
  String _middleName = '';
  String? _dateOfBirth;
  String? _username;
  String? _referralCode;
  String _signupEmail = '';

  // Getters used by screens to seed initial UI.
  String get phone => _phone;
  String get countryCode => _countryCode;
  String get signupEmail => _signupEmail;
  bool get hasSignupToken => _signupToken != null && _signupToken!.isNotEmpty;

  Future<void> _loadPersistedDraft() async {
    try {
      // Discard a stale draft so an abandoned signup never resumes broken.
      final tsRaw = await _storage.read(key: _draftTsKey);
      final ts = int.tryParse(tsRaw ?? '');
      if (ts != null &&
          DateTime.now().millisecondsSinceEpoch - ts >
              _draftTtl.inMilliseconds) {
        await _clearPersistedDraft();
        return;
      }
      _phone = (await _storage.read(key: _draftPhoneKey)) ?? _phone;
      _countryCode =
          (await _storage.read(key: _draftCountryKey)) ?? _countryCode;
      _signupToken = await _storage.read(key: _draftTokenKey);
      _verificationSkipped =
          (await _storage.read(key: _draftSkippedKey)) == 'true';
    } catch (_) {
      // Best-effort — a missing/locked draft just starts the user fresh.
    }
  }

  Future<void> _touchDraft() async {
    try {
      await _storage.write(
          key: _draftTsKey,
          value: DateTime.now().millisecondsSinceEpoch.toString());
    } catch (_) {/* best-effort */}
  }

  Future<void> _clearPersistedDraft() async {
    // A NIN typed on the details step belongs to THIS signup attempt.
    //
    // It is stashed at step 3 but not spendable until there is an account —
    // two steps later — so unlike every other field here it can outlive the
    // attempt that produced it. Dropping the draft is exactly the moment that
    // attempt ends (session expired, restart, a fatal validation failure), and
    // without this the number would sit on the device and be checked against
    // the NEXT person to sign up on it: a confusing refusal for them and a
    // billed registry lookup for us.
    try {
      await serviceLocator<SecureStorageService>().clearPendingSignupNin();
    } catch (_) {/* best-effort — a mismatch later clears it anyway */}
    for (final key in const [
      _draftPhoneKey,
      _draftCountryKey,
      _draftTokenKey,
      _draftSkippedKey,
      _draftTsKey,
    ]) {
      try {
        await _storage.delete(key: key);
      } catch (_) {/* best-effort */}
    }
  }

  // ── Signup: request OTP ──────────────────────────────────────────────────
  Future<void> requestPhoneOtp({
    required String phone,
    required String countryCode,
  }) async {
    if (isClosed || state is PhonePasscodeLoading) return;
    _phone = phone;
    _countryCode = countryCode;
    // Requesting a (re)send invalidates any prior verification — e.g. the user
    // went back and changed the number. Drop the old token/skip so signup can
    // never run against a stale, mismatched verification.
    _signupToken = null;
    _verificationSkipped = false;
    try {
      await _storage.delete(key: _draftTokenKey);
      await _storage.delete(key: _draftSkippedKey);
    } catch (_) {/* best-effort */}
    // Pin the auth mode for this in-progress journey so an admin flip can't
    // bounce the user into the email flow mid-onboarding.
    await _signupStateService
        .saveOnboardingAuthType(SignupStateService.authTypePhonePasscode);

    // NO SMS PROVIDER? DO NOT ASK FOR A CODE THAT CANNOT ARRIVE.
    //
    // Checked BEFORE the loading emit, because skipPhoneVerification()
    // early-returns while the state is loading — gating after the emit would
    // silently do nothing and strand the user on the phone screen.
    //
    // The phone and country are persisted here exactly as the OTP success
    // path does: skipPhoneVerification() clears the TOKEN but writes no
    // draft, and submitSignup needs the number. Without this a quit/resume
    // mid-signup would come back with no phone at all.
    //
    // Nothing is lost by skipping: the backend already supports creating the
    // account with no token and phone_verified=false, which is the same path
    // the manual "skip for now" link uses. The number is still collected,
    // still goes to KYC, and can be verified later when a provider is live.
    // ALWAYS ASK THE SERVER, EVEN WITH NO SMS PROVIDER.
    //
    // This used to return here when SmsPolicy said no code could be sent,
    // skipping the request entirely. But RequestSignupPhoneOTP checks that the
    // number is UNREGISTERED *before* it considers sending anything
    // (auth_phone_verification.go: FindByPhone, then the resend cooldown, then
    // the send). Skipping the call therefore skipped the only duplicate-phone
    // check in the whole signup journey.
    //
    // What the user saw: they entered a number that already had an account,
    // sailed past the phone step, and met "phone number already registered,
    // please log in" on the EMAIL screen — a phone error on a screen with no
    // phone field, two steps after the field that caused it. The number is
    // rejected either way; the only question is whether they are told on the
    // screen they can fix it on.
    //
    // Calling costs nothing when SMS is off: the server answers
    // ErrSmsUnavailable without sending, and the failure branch below takes
    // the same skip this early return used to.
    emit(const PhonePasscodeLoading());

    final result = await _authRepository.requestSignupPhoneOtp(
      phone: phone,
      countryCode: countryCode,
    );

    if (isClosed) return;
    result.fold(
      (failure) async {
        // THE SERVER IS THE AUTHORITY ON WHETHER SMS CAN BE DELIVERED.
        //
        // THE SERVER DECIDES, AND IT IS NOW THE ONLY THING THAT DECIDES.
        //
        // There used to be a SmsPolicy pre-check that kept this step out of the
        // journey from a cached flag. It was removed: that snapshot can be
        // wrong, and more importantly skipping the request also skipped the
        // server's duplicate-phone check, which is the only one in signup —
        // see the note above the loading emit. A customer hit the stale-flag
        // half of that on 2026-11-03 and the duplicate half on 2026-11-05.
        //
        // So the refusal is treated as what it actually is - the authoritative
        // answer to "can you send a code" - and we take the same branch the
        // flag would have taken. Nothing is lost: the account is created with
        // phone_verified=false, the number is still collected and still goes
        // to KYC, and it can be verified later once a provider is live.
        //
        // Matched on the message because RequestSignupPhoneOTPResponse carries
        // no machine-readable code; adding one is a proto change. The phrase
        // is stable and documented on the server side at the refusal.
        if (_isSmsUnavailable(failure.message)) {
          try {
            await _storage.write(key: _draftPhoneKey, value: phone);
            await _storage.write(key: _draftCountryKey, value: countryCode);
          } catch (_) {/* best-effort, mirrors the OTP success path */}
          if (isClosed) return;
          // Leave the loading state FIRST. skipPhoneVerification() opens with
          // `if (state is PhonePasscodeLoading) return;`, and the state is
          // always Loading here because we emit it immediately before the
          // request — so this branch silently did nothing and stranded the
          // user on the phone screen with no error and no progress. It is the
          // safety net for exactly the case that is live today (no SMS
          // provider), and it could never fire.
          emit(const PhonePasscodeInitial());
          await skipPhoneVerification();
          return;
        }
        emit(PhonePasscodeFailure(
          failure.message,
          alreadyRegistered: _isAlreadyRegistered(failure.message),
        ));
      },
      (otp) async {
        // Persist phone/country for best-effort resume.
        await _storage.write(key: _draftPhoneKey, value: phone);
        await _storage.write(key: _draftCountryKey, value: countryCode);
        await _touchDraft();
        await _signupStateService
            .markPhoneStep(SignupStateService.stepPhoneOtp);
        emit(PhoneOtpSent(
          phone: phone,
          expiresInSeconds: otp.expiresInSeconds,
          resendAfterSeconds: otp.resendAfterSeconds,
        ));
      },
    );
  }

  /// Whether a refusal means "no SMS provider", rather than a real failure.
  ///
  /// Deliberately narrow. It must not swallow a rate limit ("please wait N
  /// seconds"), an already-registered number, or a transport error - those are
  /// all states the user can act on, and skipping verification for them would
  /// hide a genuine problem and create accounts that should not exist.
  bool _isSmsUnavailable(String message) {
    final m = message.toLowerCase();
    return m.contains('cannot send a code to your phone') ||
        m.contains('sms delivery is disabled') ||
        m.contains('no active sms provider');
  }

  bool _isAlreadyRegistered(String message) =>
      message.toLowerCase().contains('already registered') ||
      message.toLowerCase().contains('already in use');

  /// Re-request the OTP (resend). Same as [requestPhoneOtp] for the current
  /// phone; screens gate this behind the [PhoneOtpSent.resendAfterSeconds]
  /// cooldown.
  Future<void> resendPhoneOtp() async {
    if (_phone.isEmpty) return;
    await requestPhoneOtp(phone: _phone, countryCode: _countryCode);
  }

  // ── Signup: verify OTP ───────────────────────────────────────────────────
  Future<void> verifyOtp({required String phone, required String code}) async {
    if (isClosed || state is PhonePasscodeLoading) return;
    emit(const PhonePasscodeLoading());

    final result =
        await _authRepository.verifySignupPhoneOtp(phone: phone, code: code);

    if (isClosed) return;
    result.fold(
      (failure) => emit(PhonePasscodeFailure(failure.message)),
      (signupToken) async {
        _signupToken = signupToken;
        _verificationSkipped = false; // a real verification supersedes any skip
        // Persist the single-use token so a restart can resume past OTP.
        await _storage.write(key: _draftTokenKey, value: signupToken);
        await _storage.delete(key: _draftSkippedKey);
        await _touchDraft();
        await _signupStateService
            .markPhoneStep(SignupStateService.stepPhonePasscodeCreate);
        emit(PhoneOtpVerified(signupToken));
      },
    );
  }

  /// Skip phone verification "for now": advance past the OTP screen WITHOUT a
  /// verified token. The account is created with phone_verified=false (the
  /// backend still requires that an OTP was requested for this phone). Reuses
  /// [PhoneOtpVerified] so the OTP screen advances to passcode setup.
  Future<void> skipPhoneVerification() async {
    if (isClosed || state is PhonePasscodeLoading) return;
    _verificationSkipped = true;
    _signupToken = '';
    try {
      await _storage.delete(key: _draftTokenKey);
      // Persist the skip so a quit/resume continues (no token) instead of
      // restarting verification.
      await _storage.write(key: _draftSkippedKey, value: 'true');
    } catch (_) {/* best-effort */}
    await _touchDraft();
    await _signupStateService
        .markPhoneStep(SignupStateService.stepPhonePasscodeCreate);
    emit(const PhoneOtpVerified(''));
  }

  // ── Signup: passcode capture (in memory only) ────────────────────────────
  /// Hold the chosen passcode after the user enters + confirms it. The passcode
  /// is intentionally NOT persisted to storage.
  Future<void> setPasscode(String passcode) async {
    _passcode = passcode;
    if (isClosed) return;
    await _signupStateService
        .markPhoneStep(SignupStateService.stepPhonePersonalDetails);
    emit(const PhonePasscodeSet());
  }

  /// Validate that the confirmation matches and store it. Returns true when the
  /// two entries match (caller advances), false otherwise (caller shows error).
  Future<bool> confirmPasscode({
    required String passcode,
    required String confirmation,
  }) async {
    if (passcode != confirmation) {
      if (!isClosed) {
        emit(const PhonePasscodeFailure('Passcodes do not match'));
      }
      return false;
    }
    await setPasscode(passcode);
    return true;
  }

  // ── Signup: details (stash only — no network) ────────────────────────────
  /// Stash the personal details collected on the details step. The account is
  /// NOT created here — it is created on the dedicated email step (via
  /// [submitSignup]) so the email is supplied + its verification code sent at
  /// the moment the user reaches the email/verify screen.
  void stashDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    String? middleName,
    String? username,
    String? referralCode,
  }) {
    _firstName = firstName.trim();
    _lastName = lastName.trim();
    _middleName = (middleName ?? '').trim();
    _dateOfBirth = dateOfBirth.trim().isEmpty ? null : dateOfBirth.trim();
    _username = (username != null && username.trim().isNotEmpty)
        ? username.trim()
        : null;
    _referralCode = (referralCode != null && referralCode.trim().isNotEmpty)
        ? referralCode.trim()
        : null;
  }

  // ── Signup: submit (email step, phase 1 — creates the account) ───────────
  /// Create the account with the stashed details + the [email] entered on the
  /// email step. SignupWithPhone sends an email verification code on success,
  /// so the email screen then reveals its code-entry section.
  Future<void> submitSignup({required String email}) async {
    if (isClosed || state is PhonePasscodeLoading)
      return; // guard double-submit
    // The draft carries the phone and the signup token. Loading it is async and
    // fired from the constructor, so without this a submit arriving first ran
    // against `_phone = ''`.
    await _awaitDraft();
    if (isClosed) return;
    final token = _signupToken ?? '';
    // A token is required UNLESS the user skipped verification.
    if (!_verificationSkipped && token.isEmpty) {
      await _clearPersistedDraft();
      emit(const PhonePasscodeFailure(
        'Your signup session expired. Please start again.',
        restartFlow: true,
      ));
      return;
    }
    if (_passcode.isEmpty) {
      // Passcode is in-memory only — a resume lands on passcode-create, but be
      // defensive: send the user back to set it.
      emit(const PhonePasscodeFailure(
        'Please set your passcode again.',
        restartFlow: true,
      ));
      return;
    }
    if (_firstName.isEmpty || _lastName.isEmpty) {
      emit(const PhonePasscodeFailure(
        'Please re-enter your details.',
        restartFlow: true,
      ));
      return;
    }
    // The phone is the one field the server ALWAYS requires, and was the only
    // one with no guard here — so an empty or non-E.164 value went to
    // SignupWithPhone, which rejected it before touching the database and
    // returned "invalid phone number format". That surfaced on the EMAIL
    // screen under "Couldn't use that email", telling users with a perfectly
    // good address that their address was the problem. Catch it here and send
    // them to the step that can actually fix it.
    if (!isValidSignupE164(_phone)) {
      emit(const PhonePasscodeFailure(
        "We've lost track of your phone number. Please enter it again.",
        restartFlow: true,
      ));
      return;
    }

    _signupEmail = email.trim();
    emit(const PhonePasscodeLoading());

    await _signupStateService
        .markPhoneStep(SignupStateService.stepPhoneOptionalEmail);

    final locale = 'en-${_countryCode.toUpperCase()}';
    final result = await _authRepository.signUpWithPhone(
      phone: _phone,
      signupToken: token,
      passcode: _passcode,
      firstName: _firstName,
      lastName: _lastName,
      middleName: _middleName.isEmpty ? null : _middleName,
      email: _signupEmail,
      countryCode: _countryCode,
      locale: locale,
      username: _username,
      referralCode: _referralCode,
      dateOfBirth: _dateOfBirth,
    );

    if (isClosed) return;
    result.fold(
      (failure) {
        final lower = failure.message.toLowerCase();
        final invalidSession = lower.contains('signup session') ||
            lower.contains('verify your phone again');
        if (invalidSession) {
          unawaited(_clearPersistedDraft());
          emit(const PhonePasscodeFailure(
            'Your signup session expired. Please start again.',
            restartFlow: true,
          ));
        } else {
          emit(PhonePasscodeFailure(
            failure.message,
            alreadyRegistered: _isAlreadyRegistered(failure.message),
          ));
        }
      },
      (profile) async {
        await _persistSession(profile);
        // Signup complete — clear the in-progress draft + mode pin.
        await _clearPersistedDraft();
        await _signupStateService.markSignupComplete();
        // Flag KYC onboarding as pending so the BVN step shows in the signup
        // flow (parity with the email_password flow, which sets this after
        // passcode setup). The BVN screen reads this to run in onboarding mode
        // and routes forward to the dashboard on Skip/Done.
        await _storage.write(key: 'kyc_onboarding_pending', value: 'true');
        emit(PhoneSignupSuccess(profile));
      },
    );
  }

  // ── Signup: email step, phase 2 — verify the code ────────────────────────
  /// Verify the 6-digit code emailed after the account was created. On success
  /// the account's email is marked verified and the flow advances to the
  /// transaction-PIN step.
  /// Point the account at a different email and send a fresh code there.
  ///
  /// Reachable only from the CODE phase, where the account already exists —
  /// which is exactly the moment a user notices the address is wrong and,
  /// until now, had no way to act on it.
  ///
  /// The server is the authority on whether the change is allowed: it refuses
  /// once the current address is verified, refuses an address belonging to
  /// someone else, and retires the code already sitting in the old inbox. A
  /// refusal surfaces as an ordinary failure so the screen can show it beside
  /// the field the user is editing.
  Future<void> changeSignupEmail(String newEmail) async {
    if (isClosed || state is PhonePasscodeLoading) return;
    final email = newEmail.trim();
    if (email.isEmpty) return;
    emit(const PhonePasscodeLoading());
    final result = await _authRepository.changeSignupEmail(email: email);
    if (isClosed) return;
    result.fold(
      (failure) => emit(PhonePasscodeFailure(failure.message)),
      (stored) {
        // PhonePasscodeInitial, not a new state: the screen re-renders its
        // code phase from this and the address it already holds. Inventing a
        // state here would mean every existing listener had to learn it, for
        // a transition that carries no new information beyond "done".
        emit(const PhonePasscodeInitial());
      },
    );
  }

  Future<void> verifyEmailCode(String code) async {
    if (isClosed || state is PhonePasscodeLoading) return;
    final c = code.trim();
    if (c.length != 6) {
      emit(const PhonePasscodeFailure('Enter the 6-digit code.'));
      return;
    }
    emit(const PhonePasscodeLoading());
    final result = await _authRepository.verifyEmail(verificationCode: c);
    if (isClosed) return;
    result.fold(
      (failure) => emit(PhonePasscodeFailure(failure.message)),
      (profile) => emit(PhoneEmailVerified(profile)),
    );
  }

  /// Resend the email verification code to the address used at signup.
  Future<void> resendSignupEmailCode() async {
    if (isClosed || _signupEmail.isEmpty) return;
    final result =
        await _authRepository.resendVerificationEmail(email: _signupEmail);
    if (isClosed) return;
    result.fold(
      (failure) => emit(PhonePasscodeFailure(failure.message)),
      (cooldown) => emit(PhoneEmailCodeResent(cooldown)),
    );
  }

  // ── Login ────────────────────────────────────────────────────────────────
  Future<void> loginWithPhonePasscode({
    required String phone,
    required String passcode,
  }) async {
    if (isClosed || state is PhonePasscodeLoading) return;
    emit(const PhonePasscodeLoading());

    // Started before the await so it rides alongside the login call rather
    // than adding a round trip, and resolved out here because the fold
    // callbacks below are not async.
    final knownDeviceFuture = DeviceLoginHistory.hasSignedInBefore(phone);
    final result = await _authRepository.loginWithPhonePasscode(
      phone: phone,
      passcode: passcode,
    );
    final knownDevice = await knownDeviceFuture;

    if (isClosed) return;
    result.fold(
      (failure) {
        if (failure is TwoFactorRequiredFailure) {
          emit(PhoneLoginTwoFactorRequired(
            twoFactorToken: failure.twoFactorToken,
            method: failure.method,
          ));
          return;
        }
        if (failure is StepUpRequiredFailure) {
          // Wording only — see PhoneLoginStepUpRequired.knownDevice. Resolved
          // from whether THIS install has signed this identity in before, so a
          // returning user is not told their own phone is a new device.
          emit(PhoneLoginStepUpRequired(
            altMethod: failure.altMethod,
            altDestination: failure.altDestination,
            stepUpToken: failure.stepUpToken,
            method: failure.stepUpMethod,
            destination: failure.destination,
            expiresInSeconds: failure.expiresInSeconds,
            knownDevice: knownDevice,
          ));
          return;
        }
        emit(PhonePasscodeFailure(failure.message));
      },
      (profile) async {
        await _persistSession(profile);
        emit(PhoneLoginSuccess(profile));
      },
    );
  }

  // ── Session persistence (replicates AuthenticationCubit._saveSession) ─────
  Future<void> _persistSession(ProfileEntity profile) async {
    try {
      // CROSS-USER GUARD — this path had none.
      //
      // AuthenticationCubit._saveSession has purged stale per-user state on a
      // switch for a while, but this cubit is a SECOND session-persisting path
      // (phone signup + phone login) and it never did. On a phone_passcode
      // deployment that is the PRIMARY way people sign in, so switching users
      // here left the previous person's passcode credential, cached BVN/NIN,
      // biometric refresh token, SWR-cached balances and active account in
      // place for the new one — and left `stored_phone` pointing at the old
      // user, which is what made a correct passcode fail and locked the old
      // account out. Same detection, same purge, before anything is written.
      final prevUserId = await _storage.read(key: _userIdKey);
      final prevEmail = await _storage.read(key: 'stored_email');
      if (isUserSwitch(
        previousUserId: prevUserId,
        previousEmail: prevEmail,
        newUserId: profile.user.id,
        newEmail: profile.user.email,
      )) {
        await purgeStaleUserCache(_storage);
      }

      await _storage.write(
          key: _accessTokenKey, value: profile.session.accessToken);
      await _storage.write(
          key: _refreshTokenKey, value: profile.session.refreshToken);
      await _storage.write(key: _userIdKey, value: profile.user.id);
      await _storage.write(key: _userEmailKey, value: profile.user.email);
      await _storage.write(key: 'stored_email', value: profile.user.email);
      await _storage.write(
          key: 'user_first_name', value: profile.user.firstName);
      await _storage.write(key: 'user_last_name', value: profile.user.lastName);
      if (profile.user.profilePicture != null &&
          profile.user.profilePicture!.isNotEmpty) {
        await _storage.write(
            key: 'user_avatar_url', value: profile.user.profilePicture!);
      } else {
        await _storage.delete(key: 'user_avatar_url');
      }

      // Phone+passcode is this account's login method. `stored_phone` is the
      // per-account identifier boot routing reads to send the user straight to
      // the phone-passcode login screen.
      await _storage.write(key: 'login_method', value: 'phone_passcode');
      // A phone+passcode session by definition has a passcode; record it as
      // locally authoritative so the passcode lock recognises this returning
      // user even if a later GetMe echoes a stale hasPasscode=false.
      await _storage.write(key: 'has_passcode', value: 'true');
      final phone = (profile.user.phoneNumber != null &&
              profile.user.phoneNumber!.isNotEmpty)
          ? profile.user.phoneNumber!
          : _phone;
      await _storage.write(key: 'stored_phone', value: phone);

      // Mirror the refresh token into the DURABLE biometric store when the user
      // has opted into fingerprint/Face login, so biometric unlock can re-mint a
      // fresh session after the volatile refresh_token is wiped (see
      // SecureStorageService's biometric-session key docs). Raw keys keep this
      // cubit dependency-free; they match SecureStorageService exactly.
      final biometricOn =
          (await _storage.read(key: 'fingerprint_login_enabled')) == 'true' ||
              (await _storage.read(key: 'face_login_enabled')) == 'true';
      if (biometricOn && profile.session.refreshToken.isNotEmpty) {
        await _storage.write(
            key: 'biometric_refresh_token',
            value: profile.session.refreshToken);
        await _storage.write(key: 'biometric_user_id', value: profile.user.id);
      }
    } catch (e) {
      // Never let a storage hiccup block the success emission — the backend
      // session is already valid; worst case the user re-authenticates.
      // ignore: avoid_print
      print('Error persisting phone+passcode session: $e');
    }
  }

  /// True when the platform is in phone+passcode mode (for callers that want to
  /// branch UI). Existing accounts keep their own method regardless.
  bool get isPhonePasscodeMode => FeatureFlags.isPhonePasscodeMode;
}
