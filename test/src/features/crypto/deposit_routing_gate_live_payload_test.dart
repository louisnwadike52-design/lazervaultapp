import 'package:flutter_test/flutter_test.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// THE WHOLE GATE, DRIVEN BY THE PAYLOAD PRODUCTION ACTUALLY SERVES.
///
/// "I still can't see the settings icon" was reported three times. Each time
/// the backend chain checked out link by link and the control stayed invisible,
/// because checking links one at a time cannot catch a defect in the JOIN
/// between them — and the first real cause was exactly that (a gate that read
/// a null user id on a restored session).
///
/// So this drives the real FeatureFlags.applyRemoteSnapshot with the exact
/// key/value admin-gateway served on 2026-12-02, and asserts the gate's answer
/// for the real pilot account. If this passes and a handset still shows
/// nothing, the cause is NOT in the app's flag chain — it is the installed
/// build, or which account is signed in.
void main() {
  // Verbatim from GET /api/v1/internal/voice-agents/settings on prod.
  // sha256("309e4c18-bd70-4fd4-9afd-0df5fac9646f") — the pilot's USER ID, not
  // their email. The dashboard advises whitelisting by id, and the gate hashes
  // the id first for that reason.
  const servedWhitelistDigest =
      'eaae3c93712669d1cf6e193d91f97d4805ea64faa2a4a0b919890d7b338d9503';
  const pilotUserId = '309e4c18-bd70-4fd4-9afd-0df5fac9646f';
  const pilotEmail = 'louisnwadike52@gmail.com';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> applyLivePayload() => FeatureFlags.applyRemoteSnapshot({
        // The ONLY deposit-routing key prod serves. Note what is absent:
        // feature_cryptodepositrouting_available has no row, so the
        // defaultOn:false fallback decides for everyone not whitelisted.
        'feature_cryptodepositrouting_whitelist': servedWhitelistDigest,
      });

  test('the pilot user id passes the gate on the live payload', () async {
    await applyLivePayload();
    expect(
      FeatureFlags.cryptoDepositRoutingAvailable(
          email: pilotEmail, userId: pilotUserId),
      isTrue,
      reason: 'the served digest IS sha256(pilot user id) — if this fails the '
          'app cannot see the control for the one account it is enabled for',
    );
  });

  test('the id alone is enough — an absent email must not break it', () async {
    await applyLivePayload();
    // AuthenticationAuthenticated carries a profile whose email may be empty
    // on a restored session; the id is the reliable half.
    expect(
      FeatureFlags.cryptoDepositRoutingAvailable(
          email: null, userId: pilotUserId),
      isTrue,
      reason: 'the gate must match on the user id with no email present',
    );
  });

  test('a null id AND null email is a refusal, not an accident', () async {
    await applyLivePayload();
    // This is the shape the restored-session bug produced: the gate was handed
    // two nulls and fell through to defaultOn:false. The refusal is correct —
    // what was wrong was the CALLER handing it nulls for a signed-in customer.
    expect(
      FeatureFlags.cryptoDepositRoutingAvailable(email: null, userId: null),
      isFalse,
    );
  });

  test('a different signed-in account is correctly refused', () async {
    await applyLivePayload();
    expect(
      FeatureFlags.cryptoDepositRoutingAvailable(
        email: 'someone.else@example.com',
        userId: '00000000-0000-4000-8000-000000000000',
      ),
      isFalse,
      reason: 'only the whitelisted account may see it while the master '
          'switch is off — so a second account on the same handset sees nothing',
    );
  });

  test('clearing the whitelist hides the control again', () async {
    await applyLivePayload();
    // An operator removing the pilot id — the actual way this is turned off.
    //
    // NOT tested as "an empty payload hides it": a snapshot that arrives empty
    // leaves the last stored value in place, and that is correct. A failed
    // settings poll must not flip features off, or every network blip would
    // hide the app's controls. Turning something off is a WRITE of the new
    // value, not the absence of one — which is why the admin console sets the
    // key to "" rather than deleting the row.
    await FeatureFlags.applyRemoteSnapshot({
      'feature_cryptodepositrouting_whitelist': '',
    });
    expect(
      FeatureFlags.cryptoDepositRoutingAvailable(
          email: pilotEmail, userId: pilotUserId),
      isFalse,
      reason: 'with the pilot list cleared and no _available row, the '
          'defaultOn:false fallback must hide a control that authorises '
          'unattended selling',
    );
  });
}
