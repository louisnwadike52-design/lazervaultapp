import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// THE BUY-THEN-SEND FLOW HAS TO BE REACHABLE TO BE A FLOW.
///
/// Send Crypto can buy the shortfall and resume the send: _onSend calls
/// _offerTopUp, which opens TopUpBeforeSendSheet, and the send continues once
/// the fill is re-read from the holding. All of that was written, correct, and
/// could never run — because _canSubmit returned false whenever
/// `_totalDebitCrypto() > h.quantity`, so the CTA was dead exactly when the
/// top-up was the thing that would have helped.
///
/// Reported from a handset: 0.1698 USDT held, 5,000 USDT entered, "Exceeds
/// your USDT balance" and a button that does nothing. That is the dead end the
/// top-up sheet exists to remove.
///
/// Source-text, because the property is which condition gates the CTA — a
/// widget test would need the whole screen's DI and would still not say why
/// the button was dark.
void main() {
  const screen =
      'lib/src/features/crypto/presentation/view/send_crypto_screen.dart';

  String body() {
    final f = File(screen);
    expect(f.existsSync(), isTrue, reason: '$screen is missing');
    // Comments stripped: this file explains the bug at length and would
    // otherwise satisfy the assertions with its own prose.
    return f
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
  }

  test('a shortfall does not disable the send button', () {
    final src = body();
    final start = src.indexOf('bool get _canSubmit {');
    expect(start, isNot(-1), reason: '_canSubmit is gone — re-pin this guard');
    final end = src.indexOf('\n  }', start);
    final canSubmit = src.substring(start, end == -1 ? src.length : end);

    expect(canSubmit.contains('> h.quantity'), isFalse,
        reason: 'a balance shortfall must NOT disable the CTA: _onSend is the '
            'only caller of _offerTopUp, so disabling it here makes the entire '
            'buy-then-send flow unreachable — the customer is told what is '
            'wrong and given no way to fix it');
    expect(canSubmit.contains('_totalDebitCrypto()'), isFalse,
        reason: 'same check by another name would restore the dead end');
  });

  test('the top-up is still wired into the send path', () {
    // The other half: unblocking the button is only correct because the send
    // path actually offers the purchase first.
    final src = body();
    expect(src, contains('_offerTopUp('),
        reason: '_onSend must still offer to buy the shortfall');
    expect(src, contains('TopUpBeforeSendSheet.open('),
        reason: 'the offer must be a real sheet that names the cost BEFORE any '
            'PIN, which is what makes letting the tap through safe');
  });
}
