import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A RESTORED SESSION IS A SIGNED-IN SESSION.
///
/// The crypto deposit-routing control was correct everywhere — settings rows,
/// resolver, all four RPCs deployed, both Kafka topics live with attached
/// consumers, the pilot id whitelisted and its sha256 served to the app — and
/// invisible on the handset. The reason was one type test.
///
/// AuthenticationCubit has TWO authenticated states: AuthenticationSuccess
/// after an interactive sign-in, and AuthenticationAuthenticated when an
/// existing session is restored at app start. Every entry point asked
/// `state is AuthenticationSuccess`, which is false on every cold start — so
/// the gate read a null id and a null email and fell through to
/// defaultOn:false. The control could only ever appear to somebody who had
/// typed their passcode in that same launch.
///
/// This pins the fix at the SOURCE TEXT rather than by building a widget,
/// because the defect is which identifiers the call sites use, and that is
/// exactly what a widget test with a hand-made state would not have caught:
/// a test that pumps AuthenticationSuccess passes against the bug.
void main() {
  const gate =
      'lib/src/features/crypto/presentation/view/deposit_routing_gate.dart';
  const receipts =
      'lib/src/features/crypto/presentation/view/deposit_routing_receipts.dart';
  const states =
      'lib/src/features/authentication/cubit/authentication_state_widgets.dart';

  String body(String path) {
    final f = File(path);
    expect(f.existsSync(), isTrue, reason: '$path is missing');
    // Comments are stripped before matching, or this passes on its own
    // documentation — which mentions the banned identifier by name.
    return f
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
  }

  test('the shared profile helper exists and covers BOTH authenticated states',
      () {
    final src = body(states);
    expect(src, contains('ProfileEntity? authenticatedProfile('),
        reason: 'the helper every entry point depends on is gone');
    expect(src, contains('state is AuthenticationSuccess'),
        reason: 'the helper must still accept an interactive sign-in');
    expect(src, contains('state is AuthenticationAuthenticated'),
        reason: 'the helper must accept a RESTORED session — the whole point');
  });

  test('no deposit-routing entry point type-tests the auth state itself', () {
    for (final path in [gate, receipts]) {
      final src = body(path);
      expect(src, contains('authenticatedProfile('),
          reason: '$path must read the profile through the shared helper');
      expect(src.contains('is AuthenticationSuccess'), isFalse,
          reason:
              '$path type-tests AuthenticationSuccess again. That is false on '
              'every cold start, so the control disappears for a signed-in '
              'customer. Use authenticatedProfile(state).');
    }
  });
}
