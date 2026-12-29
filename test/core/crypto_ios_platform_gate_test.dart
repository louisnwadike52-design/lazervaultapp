import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Apple restricts crypto, so on iOS crypto is HIDDEN by default and shown only
/// when an operator turns `feature_cryptoios_available` on, or the signed-in
/// user is on the (digest) whitelist. Android and every other target always
/// show it. These are the rules the tile filter, the route guard
/// (PlatformServiceGuard) and the push navigator all lean on — pinned here so a
/// regression that quietly surfaces crypto on an iPhone is a failed build, not
/// an App Store rejection.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String digestOf(String v) =>
      sha256.convert(utf8.encode(v.trim().toLowerCase())).toString();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await FeatureFlags.debugResetForTest();
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('on iOS', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);

    test('crypto is HIDDEN by default — no flag, no whitelist', () async {
      await FeatureFlags.applyRemoteSnapshot({});
      expect(FeatureFlags.cryptoVisibleOnPlatform(), isFalse);
      expect(FeatureFlags.serviceHiddenOnPlatform('crypto'), isTrue,
          reason: 'the default on an iPhone must conceal crypto entirely');
    });

    test('only the exact string "true" turns it on (default-OFF gate)',
        () async {
      for (final v in ['on', 'yes', '1', 'enabled', 'TRUE ']) {
        await FeatureFlags.applyRemoteSnapshot({'feature_cryptoios_available': v});
        // "TRUE " trims+lowercases to "true" and DOES enable; the rest must not.
        expect(FeatureFlags.cryptoVisibleOnPlatform(),
            v.trim().toLowerCase() == 'true',
            reason: 'a default-off gate must not be flipped on by a typo — '
                'value was "$v"');
      }
    });

    test('the switch on shows crypto to everyone', () async {
      await FeatureFlags.applyRemoteSnapshot(
          {'feature_cryptoios_available': 'true'});
      expect(FeatureFlags.cryptoVisibleOnPlatform(), isTrue);
      expect(FeatureFlags.serviceHiddenOnPlatform('crypto'), isFalse);
    });

    test('a whitelisted user sees crypto while it is OFF for everyone else',
        () async {
      const tester = 'tester@example.com';
      await FeatureFlags.applyRemoteSnapshot({
        // available absent/off, whitelist carries the DIGEST not the email —
        // the flag endpoint is polled without auth, so emails never ship clear.
        'feature_cryptoios_whitelist': '${digestOf(tester)} , ${digestOf("a@b.co")}',
      });
      expect(FeatureFlags.cryptoVisibleOnPlatform(email: tester), isTrue);
      expect(FeatureFlags.serviceHiddenOnPlatform('crypto', email: tester),
          isFalse);
      // A non-listed address stays hidden.
      expect(FeatureFlags.cryptoVisibleOnPlatform(email: 'nobody@example.com'),
          isFalse);
    });

    test('parking the whitelist (_whitelist_enabled=false) hides it again',
        () async {
      const tester = 'tester@example.com';
      await FeatureFlags.applyRemoteSnapshot({
        'feature_cryptoios_whitelist': digestOf(tester),
        // The operator parks the pilot cohort without deleting it.
        'feature_cryptoios_whitelist_enabled': 'false',
      });
      expect(FeatureFlags.cryptoVisibleOnPlatform(email: tester), isFalse,
          reason: 'a parked list must stop granting access — the admin toggle '
              'cannot be inert, and parking may only hide, never reveal');
    });

    test('a plaintext email on the whitelist does NOT match (digest only)',
        () async {
      const tester = 'tester@example.com';
      await FeatureFlags.applyRemoteSnapshot(
          {'feature_cryptoios_whitelist': tester});
      expect(FeatureFlags.cryptoVisibleOnPlatform(email: tester), isFalse,
          reason: 'the whitelist is sha256 digests; a clear email is ignored, '
              'which is the privacy property that lets it be polled unauthed');
    });

    test('serviceHiddenOnPlatform only speaks for crypto', () async {
      await FeatureFlags.applyRemoteSnapshot({});
      // crypto is the only platform rule; nothing else is platform-hidden even
      // on iOS with crypto off.
      for (final s in ['airtime', 'invest', 'exchange', 'payBills']) {
        expect(FeatureFlags.serviceHiddenOnPlatform(s), isFalse,
            reason: '$s has no platform rule');
      }
    });
  });

  group('on Android', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);

    test('crypto always shows, flag or no flag', () async {
      await FeatureFlags.applyRemoteSnapshot({});
      expect(FeatureFlags.cryptoVisibleOnPlatform(), isTrue);
      expect(FeatureFlags.serviceHiddenOnPlatform('crypto'), isFalse);

      // An operator toggling the iOS switch off must not hide crypto on Android.
      await FeatureFlags.applyRemoteSnapshot(
          {'feature_cryptoios_available': 'false'});
      expect(FeatureFlags.cryptoVisibleOnPlatform(), isTrue,
          reason: 'feature_cryptoios is an iOS-only rule');
    });
  });
}
