import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A RESTORED SESSION IS A SIGNED-IN SESSION.
///
/// The crypto deposit-routing control was correct everywhere — settings rows,
/// resolver, all four RPCs deployed, both Kafka topics live with attached
/// consumers, the pilot id whitelisted and its sha256 served to the app — and
/// invisible on the handset. The reason was one type test.
///
/// AuthenticationCubit has two authenticated states: AuthenticationSuccess
/// after an interactive sign-in, and AuthenticationAuthenticated when a session
/// is restored at app start. Every entry point asked
/// `state is AuthenticationSuccess`, which is false on every cold start — so
/// the gate read a null id and a null email and fell through to
/// defaultOn:false. The control could only appear to somebody who had typed
/// their passcode in that same launch.
///
/// These pin SOURCE TEXT rather than building widgets, because the defect is
/// which identifiers the call sites use — and that is exactly what a widget
/// test would not catch: one that pumps AuthenticationSuccess passes against
/// the bug.
void main() {
  const states =
      'lib/src/features/authentication/cubit/authentication_state_widgets.dart';
  const gate =
      'lib/src/features/crypto/presentation/view/deposit_routing_gate.dart';
  const receipts =
      'lib/src/features/crypto/presentation/view/deposit_routing_receipts.dart';

  String body(String path) {
    final f = File(path);
    expect(f.existsSync(), isTrue, reason: '$path is missing');
    // Comments stripped, or this passes on its own documentation — which names
    // the banned identifier.
    return f
        .readAsLinesSync()
        .where((l) =>
            !l.trimLeft().startsWith('//') && !l.trimLeft().startsWith('///'))
        .join('\n');
  }

  test('both authenticated states share one base, and the helper reads it', () {
    final src = body(states);
    // Re-pinned when the fix moved from enumerating the two states to a shared
    // base: the property being protected is unchanged — "signed in" must mean
    // either way of being signed in — so it is pinned at the new mechanism
    // rather than deleted.
    expect(src, contains('abstract class AuthenticatedState'),
        reason: 'the shared base every entry point depends on is gone');
    expect(
        src, contains('class AuthenticationSuccess extends AuthenticatedState'),
        reason: 'an interactive sign-in must count as signed in');
    expect(
        src,
        contains(
            'class AuthenticationAuthenticated extends AuthenticatedState'),
        reason: 'a RESTORED session must count as signed in — the whole point');
    expect(src, contains('state is AuthenticatedState ? state.profile : null'),
        reason: 'authenticatedProfile must resolve through the shared base');
  });

  test('no deposit-routing entry point type-tests a concrete auth state', () {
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

  test(
      'no app surface outside the sign-in flow type-tests AuthenticationSuccess',
      () {
    // The sweep that followed the gate fix: 78 files, 130 occurrences. Inside
    // features/authentication, AuthenticationSuccess specifically means
    // "somebody just signed in" and is the signal being reacted to, so those
    // are left alone. Everywhere else it is a bug waiting for a cold start.
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('features/authentication/')) continue;
      final src = f
          .readAsLinesSync()
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      // BOTH FORMS. The first sweep replaced only `is AuthenticationSuccess`
      // and so missed every `is! AuthenticationSuccess` early-return guard —
      // 41 files and 86 occurrences of the same bug, left in place by a fix
      // that looked complete. The negated form is the more dangerous one: it
      // returns early and the function silently does nothing.
      // EITHER concrete state, tested on its own, is the same defect pointing
      // a different way. AuthenticationSuccess alone is false on every cold
      // start; AuthenticationAuthenticated alone is false right after an
      // interactive sign-in. The audit found two of the latter already live on
      // money paths — an education purchase and a cable-TV payment, both
      // reading the customer's phone number and getting null for anyone who
      // had just signed in.
      //
      // A file may still NAME a concrete state (a comment, or the sign-in
      // flow's own emit) — what is banned is deciding "are they signed in"
      // from one of the two.
      for (final form in const [
        'is AuthenticationSuccess',
        'is! AuthenticationSuccess',
        'as AuthenticationSuccess',
        'is AuthenticationAuthenticated',
        'is! AuthenticationAuthenticated',
        'as AuthenticationAuthenticated',
      ]) {
        if (src.contains(form)) {
          offenders.add('${f.path} ($form)');
          break;
        }
      }
    }
    expect(offenders, isEmpty,
        reason: 'these read a null profile on every restored session, so '
            'whatever they gate silently disappears: ${offenders.join(", ")}');
  });
}
