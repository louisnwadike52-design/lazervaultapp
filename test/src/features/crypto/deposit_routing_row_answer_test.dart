import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

/// THE ANSWER BESIDE THE DEPOSIT ADDRESS.
///
/// The per-asset row on the deposit sheet tells the customer what will happen
/// to the coin they are about to send. It is the one place in this feature
/// where a wrong answer is actively harmful: they read it, send the coin, and
/// find out afterwards.
///
/// It shipped switching on `mode != 'bank'`, so a WALLET instruction rendered
/// "Keep in wallet" — the coin would in fact be sold. A source gate, because
/// the widget needs a live gRPC client, an auth cubit and a feature-flag store
/// to build; what matters is that the branch covers every mode and that an
/// unknown one claims nothing.
void main() {
  final src = File(
    'lib/src/features/crypto/presentation/widgets/asset_deposit_routing_row.dart',
  ).readAsStringSync();

  test('every mode has its own answer and none of them is guessed', () {
    expect(src.contains("case 'bank':"), isTrue,
        reason: 'the bank mode has no branch');
    expect(src.contains("case 'wallet':"), isTrue,
        reason: 'the WALLET mode has no branch — it would fall through to '
            'whatever the default is and misreport a sale as a hold, beside '
            'the address the customer is about to send to');
    expect(src.contains("case 'hold':"), isTrue,
        reason: 'the hold mode has no branch');

    // The old shape must not come back.
    expect(src.contains("mode != 'bank'"), isFalse,
        reason: "switching on `mode != 'bank'` lumps wallet in with hold, "
            'which is the bug this test exists for');
  });

  test('an unknown mode claims nothing rather than picking one of three', () {
    final i = src.indexOf('default:');
    expect(i, greaterThan(-1), reason: 'the mode switch has no default arm');
    final tail = src.substring(i, i + 400);
    expect(tail.contains('_answer = null'), isTrue,
        reason: 'an unrecognised mode must leave the answer EMPTY. The row '
            'then reads "Choose", which is honest; naming one of three '
            'destinations would be a claim about the customer\'s money that '
            'this build cannot support');
  });

  _cubitLifecycleGuards();

  test('the wallet answer says the coin is SOLD, not kept', () {
    final i = src.indexOf("case 'wallet':");
    final tail = src.substring(i, i + 200);
    expect(tail.toLowerCase().contains('sold'), isTrue,
        reason: 'the wallet answer must make clear the coin is sold; "kept" '
            'or "wallet" alone reads as the crypto staying put');
  });
}

/// THE CUBIT MUST NOT EMIT ONTO A POPPED SCREEN.
///
/// Every emit in this cubit follows an await, and the customer can leave
/// during any of them — the destination sheet and the PIN sheet alone are two
/// chances. BlocProvider disposes the cubit on pop and flutter_bloc's emit
/// throws once closed, so an unguarded emit becomes an unhandled async error
/// after they have gone: no screen to show it on and, on the save path, after
/// their PIN was already accepted.
void _cubitLifecycleGuards() {
  final src = File(
    'lib/src/features/crypto/cubit/deposit_routing_cubit.dart',
  ).readAsStringSync();

  test('every emit goes through the closed-cubit guard', () {
    // Strip the helper's own body, which is the one legitimate raw emit.
    final helper = src.indexOf('void _safeEmit(');
    final end = src.indexOf('}', src.indexOf('emit(next);', helper));
    final rest = src.substring(0, helper) + src.substring(end);

    final raw = RegExp(r'(?<![_\w])emit\(').allMatches(rest).length;
    expect(raw, 0,
        reason: 'found $raw raw emit() call(s) outside the guard. Each one '
            'throws StateError if the customer popped the screen mid-await');
  });

  test('the long-running entry points bail out early when closed', () {
    for (final fn in ['load(', 'refreshReceipts(', '_write(']) {
      final i = src.indexOf('Future<void> $fn');
      expect(i, greaterThan(-1), reason: '$fn is gone');
      expect(
          src.substring(i, i + 260).contains('if (isClosed) return;'), isTrue,
          reason: '$fn does no early bail-out, so it does provider work and '
              'network calls for a screen that is already gone');
    }
  });
}
