import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserId = 'user_id';
  static const String _keyUserFirstName = 'user_first_name';
  static const String _keyUserLastName = 'user_last_name';
  static const String _keyHasPasscode = 'has_passcode';
  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  // BVN / NIN. PII so we keep them encrypted-at-rest (FlutterSecureStorage
  // uses Keychain on iOS + EncryptedSharedPreferences on Android). Written
  // by the KYC verification flow on successful tier-2 verification, read
  // by the insurance purchase form's auto-fill so users don't retype.
  // Cleared by `deleteIdentityNumbers` on logout (called from clearAll).
  static const String _keyBvn = 'kyc_bvn';
  static const String _keyNin = 'kyc_nin';

  /// A NIN typed on the signup names page but NOT yet verified against NIMC.
  ///
  /// Deliberately a DIFFERENT key from [_keyNin]: that one's contract is
  /// "stored only after a successful KYC verification" and it pre-fills the
  /// insurance purchase form, so putting an unchecked number there would feed
  /// an unverified value into a form the customer reasonably trusts. This key
  /// holds a claim, not a fact, and is deleted the moment the claim is
  /// resolved either way.
  static const String _keyPendingSignupNin = 'signup_pending_nin';

  /// Last-picked chat session id for the multi-tab general chat (drawer).
  /// Restored at app launch so users land back on the last conversation.
  /// Wiped by `clearAll` on logout.
  static const String _keyChatCurrentSessionId = 'chat_current_session_id';

  /// Biometric-login opt-in flags (per method). Device biometrics (fingerprint/
  /// face) gate the locally-cached session (refresh_token); voice login uses the
  /// voice-biometrics enrollment. Managed from Settings → Biometric Login.
  static const String _keyFingerprintLogin = 'fingerprint_login_enabled';
  static const String _keyFaceLogin = 'face_login_enabled';
  static const String _keyVoiceLogin = 'voice_login_enabled';
  static const String _keyGoogleLogin = 'google_login_enabled';
  static const String _keyAppleLogin = 'apple_login_enabled';

  /// How the unlock biometric FIRES on the passcode screen: automatically as
  /// the screen appears, or only when the user taps the biometric button.
  /// Chosen in Settings → Biometric Login.
  ///
  /// Absent means AUTOMATIC — unlocking by just looking at the phone is the
  /// behaviour people expect from Face ID, so it is the default for everyone.
  /// Getting out of it must not require finding a settings screen you cannot
  /// reach until you have logged in, hence [_keyBiometricShakeEscape].
  ///
  /// Stored PER METHOD. Face and fingerprint are different gestures with
  /// different failure modes — a face that will not verify re-arms in your
  /// face, a finger you have to place is already deliberate — so a device that
  /// offers both must let them be answered separately. This bare key is the
  /// pre-split preference and is now read only as the default for both.
  static const String _keyBiometricAutoPrompt = 'biometric_auto_prompt';
  static const String _keyAutoPromptFace = 'biometric_auto_prompt_face';
  static const String _keyAutoPromptFingerprint =
      'biometric_auto_prompt_fingerprint';

  /// Escape hatch for automatic mode: shake the phone twice ON THE LOCK SCREEN
  /// to switch to tap-to-unlock. Exists because automatic mode can trap a user
  /// who wants the passcode pad — the OS sheet re-arms over it — and Settings
  /// live behind the very login they cannot complete. Absent means ON: the
  /// escape is only reachable if it is armed before you need it.
  static const String _keyBiometricShakeEscape = 'biometric_shake_escape';

  /// Swipe UP on the lock screen to unlock with the device biometric.
  ///
  /// The OS lock screen trained everyone to swipe up, so people try it here
  /// too. Defaults ON, and works whatever the auto-prompt mode is: it is an
  /// explicit request, so it should be honoured even by someone who chose
  /// "when I tap" precisely to stop the prompt opening by itself.
  static const String _keyBiometricSwipeUp = 'biometric_swipe_up';

  /// How long the app may sit idle before it logs the user out, in seconds.
  ///
  /// ABSENT means "follow the platform" — the admin-tuned
  /// `session_inactivity_logout_seconds`. A stored value only ever holds a
  /// figure the platform itself considers acceptable: the registry clamps the
  /// admin to [15, 600], and this is clamped to the same range, so a user can
  /// tune within the sanctioned window but never outside it.
  ///
  /// There is deliberately NO "never" option here. An admin can switch
  /// auto-logout off for everyone, but a single user must not be able to
  /// remove a protection the platform has turned on for their own session.
  static const String _keyInactivityTimeout = 'inactivity_timeout_seconds';

  /// Lower/upper bounds, matching EndpointRegistry.inactivityTimeoutSeconds.
  static const int minInactivityTimeout = 15;
  static const int maxInactivityTimeout = 600;

  /// LEGACY durable-biometric keys. These were a SECOND copy of the refresh
  /// token that biometric unlock re-minted from. They are gone: the auth-service
  /// rotates refresh tokens one-time-use and revokes the WHOLE token family on
  /// any replay, so a second copy inevitably diverged from the volatile
  /// `refresh_token`, replayed a revoked token, and killed the session (the
  /// "fingerprint always asks for passcode" bug). Biometric now unlocks over the
  /// single `refresh_token` directly. These constants remain ONLY so
  /// [clearBiometricSession] can delete any values left on existing installs.
  static const String _keyBiometricRefreshToken = 'biometric_refresh_token';
  static const String _keyBiometricUserId = 'biometric_user_id';

  /// Local mirror of the backend self-lock deadline (RFC3339), written when the
  /// user arms an account lock / emergency lock. Lets the login screens surface
  /// the lock PROACTIVELY (on arrival, with a live countdown) instead of only
  /// after a failed login attempt. Backend `self_locked_until` remains the source
  /// of truth for the actual gate. Deliberately written AFTER clearAll() when
  /// arming, and self-clears once it elapses (see `getSelfLockUntil`).
  static const String _keySelfLockUntil = 'self_lock_until';
  static const String _keySelfLockReason = 'self_lock_reason';

  final FlutterSecureStorage _storage;

  SecureStorageService(this._storage);

  // Self-lock (proactive login reflection) --------------------------------
  Future<void> setSelfLockUntil(DateTime until, {String? reason}) async {
    await _storage.write(
        key: _keySelfLockUntil, value: until.toUtc().toIso8601String());
    if (reason != null && reason.isNotEmpty) {
      await _storage.write(key: _keySelfLockReason, value: reason);
    }
  }

  /// The stored self-lock reason (e.g. 'emergency' | 'scheduled'), if any.
  Future<String?> getSelfLockReason() async =>
      _storage.read(key: _keySelfLockReason);

  /// Returns the self-lock deadline if it is still in the FUTURE; if it has
  /// elapsed, clears the key and returns null (so the login screen stops showing
  /// the lock the instant it expires without needing a server round-trip).
  Future<DateTime?> getSelfLockUntil() async {
    final raw = await _storage.read(key: _keySelfLockUntil);
    if (raw == null || raw.isEmpty) return null;
    final until = DateTime.tryParse(raw);
    if (until == null) {
      await _storage.delete(key: _keySelfLockUntil);
      return null;
    }
    if (until.toUtc().isAfter(DateTime.now().toUtc())) return until.toLocal();
    await _storage.delete(key: _keySelfLockUntil);
    return null;
  }

  Future<void> clearSelfLock() async {
    await _storage.delete(key: _keySelfLockUntil);
    await _storage.delete(key: _keySelfLockReason);
  }

  // Biometric login preferences
  Future<void> setFingerprintLoginEnabled(bool v) async =>
      _storage.write(key: _keyFingerprintLogin, value: v.toString());
  Future<bool> getFingerprintLoginEnabled() async =>
      (await _storage.read(key: _keyFingerprintLogin)) == 'true';

  Future<void> setFaceLoginEnabled(bool v) async =>
      _storage.write(key: _keyFaceLogin, value: v.toString());
  Future<bool> getFaceLoginEnabled() async =>
      (await _storage.read(key: _keyFaceLogin)) == 'true';

  Future<void> setVoiceLoginEnabled(bool v) async =>
      _storage.write(key: _keyVoiceLogin, value: v.toString());
  Future<bool> getVoiceLoginEnabled() async =>
      (await _storage.read(key: _keyVoiceLogin)) == 'true';

  // Google / Apple sign-in preferences. Default ON (only an explicit 'false'
  // hides them): these are entry points into the login flow, not a security
  // gate — the server verifies every provider token regardless.
  Future<void> setGoogleLoginEnabled(bool v) async =>
      _storage.write(key: _keyGoogleLogin, value: v.toString());
  Future<bool> getGoogleLoginEnabled() async =>
      (await _storage.read(key: _keyGoogleLogin)) != 'false';

  Future<void> setAppleLoginEnabled(bool v) async =>
      _storage.write(key: _keyAppleLogin, value: v.toString());
  Future<bool> getAppleLoginEnabled() async =>
      (await _storage.read(key: _keyAppleLogin)) != 'false';

  Future<void> setBiometricAutoPrompt(bool v, {required bool isFace}) async =>
      _storage.write(
          key: isFace ? _keyAutoPromptFace : _keyAutoPromptFingerprint,
          value: v.toString());

  /// Defaults to FALSE (on-tap) when never set: Face ID / fingerprint prompts
  /// only when the user taps the biometric button on the lock screen, rather
  /// than firing automatically the moment the screen appears. An explicit
  /// per-modality value always wins, and we still honour the pre-split key so
  /// anyone who previously chose automatic (or on-tap) keeps their choice —
  /// only a never-set state gets the new on-tap default.
  Future<bool> getBiometricAutoPrompt({required bool isFace}) async {
    final own = await _storage.read(
        key: isFace ? _keyAutoPromptFace : _keyAutoPromptFingerprint);
    if (own != null) return own != 'false';
    // Respect a choice made under the old single toggle.
    final legacy = await _storage.read(key: _keyBiometricAutoPrompt);
    if (legacy != null) return legacy != 'false';
    // Never set anywhere → on-tap by default.
    return false;
  }

  /// Store the user's idle-logout choice, or pass null to follow the platform.
  /// Clamped on WRITE so a bad value can never be persisted — a stored 1 would
  /// otherwise log the user out a second after every tap.
  Future<void> setInactivityTimeoutSeconds(int? seconds) async {
    if (seconds == null) {
      await _storage.delete(key: _keyInactivityTimeout);
      return;
    }
    final clamped =
        seconds.clamp(minInactivityTimeout, maxInactivityTimeout).toString();
    await _storage.write(key: _keyInactivityTimeout, value: clamped);
  }

  /// The user's choice, or null to follow the platform default.
  ///
  /// Clamped on READ as well as write: a value written by an older build (or
  /// tampered with on a rooted device) must not be able to set a one-second
  /// timeout or an effectively infinite one.
  Future<int?> getInactivityTimeoutSeconds() async {
    final raw = await _storage.read(key: _keyInactivityTimeout);
    if (raw == null) return null;
    final n = int.tryParse(raw.trim());
    if (n == null || n <= 0) return null; // unparseable → follow the platform
    return n.clamp(minInactivityTimeout, maxInactivityTimeout);
  }

  Future<void> setBiometricSwipeUp(bool v) async =>
      _storage.write(key: _keyBiometricSwipeUp, value: v.toString());

  /// Defaults to TRUE when never set — see the key's note.
  Future<bool> getBiometricSwipeUp() async =>
      (await _storage.read(key: _keyBiometricSwipeUp)) != 'false';

  Future<void> setBiometricShakeEscape(bool v) async =>
      _storage.write(key: _keyBiometricShakeEscape, value: v.toString());

  /// Defaults to TRUE when never set — see the key's note.
  Future<bool> getBiometricShakeEscape() async =>
      (await _storage.read(key: _keyBiometricShakeEscape)) != 'false';

  // Legacy durable-biometric cleanup. -----------------------------------------
  /// Delete any legacy durable-biometric keys left on an existing install. There
  /// is no writer anymore — biometric unlock uses the single `refresh_token`.
  /// Safe to call anytime (logout, user switch, biometric disable).
  Future<void> clearBiometricSession() async {
    await _storage.delete(key: _keyBiometricRefreshToken);
    await _storage.delete(key: _keyBiometricUserId);
  }

  // Dark mode (display preference). Cached locally for an instant, offline theme
  // at startup; reconciled with the server preference after profile load.
  static const String _keyDarkMode = 'dark_mode';
  Future<void> setDarkMode(bool v) async =>
      _storage.write(key: _keyDarkMode, value: v.toString());
  Future<bool> getDarkMode() async =>
      (await _storage.read(key: _keyDarkMode)) == 'true';

  // User email
  Future<void> saveUserEmail(String email) async {
    await _storage.write(key: _keyUserEmail, value: email);
  }

  /// The signed-in customer's email.
  ///
  /// READS `stored_email` FIRST, and that is the whole point of this method.
  /// `_keyUserEmail` ('user_email') is what [saveUserEmail] writes — and
  /// saveUserEmail is called from NOWHERE. Measured 2026-11-26: the only
  /// reference to it in the app is its own definition, so 'user_email' has
  /// never held a value on any device, and every caller of this method was
  /// getting null.
  ///
  /// Three places were: the locked-out support sheet (so "Need help signing
  /// in?" opened with an empty email field even though the passcode screen
  /// right behind it knew exactly who was signing in), virtual-account
  /// provisioning, and family-account creation.
  ///
  /// `stored_email` is the key AuthenticationCubit actually writes on every
  /// sign-in, and the same one the passcode screen reads to decide whose
  /// account it is showing. The old key is still read as a fallback so a
  /// device that somehow holds one is not ignored.
  Future<String?> getUserEmail() async {
    final stored = (await _storage.read(key: 'stored_email'))?.trim();
    if (stored != null && stored.isNotEmpty) return stored;
    return await _storage.read(key: _keyUserEmail);
  }

  Future<void> deleteUserEmail() async {
    await _storage.delete(key: _keyUserEmail);
  }

  // User ID (stored during login by AuthenticationCubit)
  Future<String?> getUserId() async {
    return await _storage.read(key: _keyUserId);
  }

  /// The user signed in RIGHT NOW, resolved from the current access token's
  /// `sub` claim first and only falling back to the stored `user_id` key.
  ///
  /// Why not just [getUserId]: the stored `user_id` key is written by
  /// `_saveSession` (email/passcode logins) but NOT by every path — biometric/
  /// Face-ID unlock and the phone `hydrateProfile` path don't rewrite it, and
  /// some logout paths don't clear it. After logging out of account A and into
  /// account B via one of those paths, the stale account-A id lingered in the
  /// key. The access token, by contrast, is minted fresh for whoever logs in
  /// (any path) and deleted on logout, so its `sub` is the authoritative
  /// "current user". Use this anywhere a feature needs the live account id and
  /// must never act on a previous account (voice enrollment/recognition, etc.).
  Future<String?> getCurrentUserId() async {
    final token = await _storage.read(key: _keyAccessToken);
    final fromToken = _userIdFromJwt(token);
    if (fromToken != null && fromToken.isNotEmpty) return fromToken;
    return await _storage.read(key: _keyUserId);
  }

  /// Decode a JWT and return its `sub` (falling back to a `user_id` claim).
  /// Returns null on any malformed input — callers fall back to the stored key.
  static String? _userIdFromJwt(String? token) {
    if (token == null || token.isEmpty) return null;
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      var payload = parts[1];
      while (payload.length % 4 != 0) {
        payload += '=';
      }
      final claims = jsonDecode(utf8.decode(base64Url.decode(payload)))
          as Map<String, dynamic>;
      final id = (claims['sub'] ?? claims['user_id'] ?? '').toString();
      return id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  // User full name (stored during login by AuthenticationCubit)
  Future<String?> getUserFullName() async {
    final firstName = await _storage.read(key: _keyUserFirstName);
    final lastName = await _storage.read(key: _keyUserLastName);
    if (firstName == null && lastName == null) return null;
    return [
      if (firstName != null && firstName.isNotEmpty) firstName,
      if (lastName != null && lastName.isNotEmpty) lastName,
    ].join(' ');
  }

  // Passcode flag
  Future<void> setHasPasscode(bool hasPasscode) async {
    await _storage.write(key: _keyHasPasscode, value: hasPasscode.toString());
  }

  Future<bool> getHasPasscode() async {
    final value = await _storage.read(key: _keyHasPasscode);
    return value == 'true';
  }

  // Tokens
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: _keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _keyRefreshToken);
  }

  // ── read-only "view as user" session ───────────────────────────────────
  //
  // The ADMIN's own tokens are stashed under separate keys while they view
  // someone else's account, so Exit restores their session instead of logging
  // them out — and so a crash mid-session cannot leave the app holding only a
  // stranger's token with no way back to the admin's own identity.
  static const String _keyImpAdminAccess = 'imp_admin_access_token';
  static const String _keyImpAdminRefresh = 'imp_admin_refresh_token';
  static const String _keyImpSessionId = 'imp_session_id';
  static const String _keyImpTargetLabel = 'imp_target_label';
  static const String _keyImpExpiresAt = 'imp_expires_at';

  /// Stash the admin's own tokens and the session facts, then make [impToken]
  /// the active session.
  ///
  /// Written in THIS order deliberately: the admin's tokens are saved BEFORE
  /// the active token is replaced, so a failure part-way through leaves the
  /// admin's own session intact rather than unrecoverable.
  Future<void> beginImpersonation({
    required String impersonationToken,
    required String sessionId,
    required String targetLabel,
    required String expiresAtIso,
  }) async {
    final adminAccess = await getAccessToken();
    final adminRefresh = await getRefreshToken();
    if (adminAccess != null && adminAccess.isNotEmpty) {
      await _storage.write(key: _keyImpAdminAccess, value: adminAccess);
    }
    if (adminRefresh != null && adminRefresh.isNotEmpty) {
      await _storage.write(key: _keyImpAdminRefresh, value: adminRefresh);
    }
    await _storage.write(key: _keyImpSessionId, value: sessionId);
    await _storage.write(key: _keyImpTargetLabel, value: targetLabel);
    await _storage.write(key: _keyImpExpiresAt, value: expiresAtIso);
    // Only now does the app start acting as the target.
    await _storage.write(key: _keyAccessToken, value: impersonationToken);
    // The impersonation token has NO refresh token — the server issues none on
    // purpose. Clearing it stops a refresh attempt from resurrecting the
    // ADMIN's session under the target's identity, which would be a genuine
    // identity mix-up rather than a failed refresh.
    await _storage.delete(key: _keyRefreshToken);
  }

  /// Restore the admin's own session. Safe to call when no session is active.
  ///
  /// Returns the session id that was active, or null if there was none — the
  /// caller needs it to tell the server to revoke, and it is read BEFORE the
  /// keys are cleared.
  Future<String?> endImpersonation() async {
    final sessionId = await _storage.read(key: _keyImpSessionId);
    final adminAccess = await _storage.read(key: _keyImpAdminAccess);
    final adminRefresh = await _storage.read(key: _keyImpAdminRefresh);

    if (adminAccess != null && adminAccess.isNotEmpty) {
      await _storage.write(key: _keyAccessToken, value: adminAccess);
      if (adminRefresh != null && adminRefresh.isNotEmpty) {
        await _storage.write(key: _keyRefreshToken, value: adminRefresh);
      }
    } else {
      // No stashed admin token. Rather than leave the target's token active —
      // which would keep the app signed in as someone else — clear the session
      // so the user lands on login. Losing a session is recoverable; silently
      // remaining as another user is not.
      await _storage.delete(key: _keyAccessToken);
      await _storage.delete(key: _keyRefreshToken);
    }

    await _storage.delete(key: _keyImpAdminAccess);
    await _storage.delete(key: _keyImpAdminRefresh);
    await _storage.delete(key: _keyImpSessionId);
    await _storage.delete(key: _keyImpTargetLabel);
    await _storage.delete(key: _keyImpExpiresAt);
    return sessionId;
  }

  /// The ADMIN's stashed access token, while a session is active.
  ///
  /// Needed because the ACTIVE token during a session is the target's, and an
  /// impersonated token is refused by the admin routes — it carries the
  /// target's roles, which is exactly the point. So revoking must authenticate
  /// as the admin explicitly.
  Future<String?> getStashedAdminAccessToken() =>
      _storage.read(key: _keyImpAdminAccess);

  /// The active session's id, or null.
  Future<String?> getImpersonationSessionId() =>
      _storage.read(key: _keyImpSessionId);

  /// Who is being viewed, for the banner.
  Future<String?> getImpersonationTargetLabel() =>
      _storage.read(key: _keyImpTargetLabel);

  /// When the session's token expires, or null.
  Future<DateTime?> getImpersonationExpiresAt() async {
    final raw = await _storage.read(key: _keyImpExpiresAt);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<void> deleteTokens() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
  }

  // ─── Identity numbers (BVN / NIN) ─────────────────────────────────────
  // Both are 11-digit Nigerian identity numbers. Stored only after a
  // successful KYC verification — the user typed them once during
  // BVN/Mono onboarding and we cache them encrypted so the insurance
  // purchase form can pre-fill the same value instead of asking the
  // user to retype. The form keeps the field editable so the user can
  // override (e.g. if they're buying for someone else).

  Future<void> saveBvn(String bvn) async {
    final trimmed = bvn.trim();
    if (trimmed.isEmpty) return;
    await _storage.write(key: _keyBvn, value: trimmed);
  }

  Future<String?> getBvn() async => _storage.read(key: _keyBvn);

  Future<void> saveNin(String nin) async {
    final trimmed = nin.trim();
    if (trimmed.isEmpty) return;
    await _storage.write(key: _keyNin, value: trimmed);
  }

  Future<String?> getNin() async => _storage.read(key: _keyNin);

  /// Stash the NIN typed during signup so it survives the app being killed
  /// between the names page and the first authenticated moment. The account
  /// does not exist yet when it is typed, so it cannot be verified there.
  Future<void> savePendingSignupNin(String nin) async {
    final trimmed = nin.trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: _keyPendingSignupNin);
      return;
    }
    await _storage.write(key: _keyPendingSignupNin, value: trimmed);
  }

  Future<String?> getPendingSignupNin() async =>
      _storage.read(key: _keyPendingSignupNin);

  /// Drop the claim — on success (it is a fact now, stored server-side), on a
  /// terminal refusal, or on logout.
  Future<void> clearPendingSignupNin() async {
    await _storage.delete(key: _keyPendingSignupNin);
  }

  /// Wipe identity numbers. Called from `clearAll` (logout) and exposed
  /// independently so a future "revoke KYC" action can clear the cache
  /// without touching tokens.
  Future<void> deleteIdentityNumbers() async {
    await _storage.delete(key: _keyBvn);
    await _storage.delete(key: _keyNin);
    await _storage.delete(key: _keyPendingSignupNin);
  }

  // ─── Multi-tab chat session id ────────────────────────────────────────

  /// Read the last-active general-chat session id (drawer selection).
  /// Returns `null` if the user has never opened a multi-tab chat yet.
  Future<String?> readChatCurrentSessionId() async {
    return _storage.read(key: _keyChatCurrentSessionId);
  }

  /// Persist the active general-chat session id so the next launch lands
  /// on the same conversation. Called by `ChatSessionManager.switchTo`.
  Future<void> writeChatCurrentSessionId(String sessionId) async {
    if (sessionId.isEmpty) {
      await _storage.delete(key: _keyChatCurrentSessionId);
      return;
    }
    await _storage.write(key: _keyChatCurrentSessionId, value: sessionId);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // Check if user has logged in before on this device
  Future<bool> hasLoggedInBefore() async {
    final email = await getUserEmail();
    return email != null && email.isNotEmpty;
  }

  // ── PRE-AUTH SUPPORT REQUESTS (device-scoped, no server list) ────────────
  //
  // A locked-out customer has no session, so the server cannot be asked "what
  // are MY support threads?" without being asked "what are ANYONE's?" by email
  // — an enumeration hole. So the device remembers the requests IT filed, and
  // that local record is what the locked-out support sheet lists. Nothing
  // sensitive: a ticket number, its subject, the screen it came from, and when.
  static const String _keyPreAuthTickets = 'pre_auth_support_tickets_v1';
  static const int _preAuthTicketsCap = 25;

  Future<List<Map<String, dynamic>>> getPreAuthTickets() async {
    try {
      final raw = await _storage.read(key: _keyPreAuthTickets);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    } catch (_) {
      // A corrupt record must not strand someone on a lock screen: an empty
      // list is a working sheet, a throw is a customer with no way to reach us.
      return const [];
    }
  }

  Future<void> recordPreAuthTicket({
    required String ticketNumber,
    required String subject,
    required String stuckOn,
    String token = '',
  }) async {
    if (ticketNumber.trim().isEmpty) return;
    final list = List<Map<String, dynamic>>.from(await getPreAuthTickets());
    // De-dupe on ticket number so a retried send does not double the row.
    list.removeWhere((e) => e['ticket_number'] == ticketNumber);
    list.insert(0, {
      'ticket_number': ticketNumber,
      'subject': subject,
      'stuck_on': stuckOn,
      // The capability token that lets this device read the thread back. Empty
      // when the server has read-back off — the row then stays "reply by email".
      'token': token,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    if (list.length > _preAuthTicketsCap) {
      list.removeRange(_preAuthTicketsCap, list.length);
    }
    try {
      await _storage.write(key: _keyPreAuthTickets, value: jsonEncode(list));
    } catch (_) {
      // Best-effort: failing to remember a ticket must not fail the send that
      // already succeeded.
    }
  }
}
