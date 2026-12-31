import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// "PAY FROM WALLET" ON THE BELOW-MINIMUM SHEET MUST NOT DEAD-END.
///
/// assessCoverage returns `belowMinimum` BEFORE it ever looks at the wallet
/// (coverage_minimum_test: "wins over walletAlreadyCovers"), so the conversion
/// sheet cannot tell from the coverage enum whether the naira wallet can
/// actually cover the amount. The below-min sheet offered "Pay from wallet"
/// unconditionally — and when the wallet was ALSO short it led the customer to
/// the PIN and then a server refusal, the exact PIN-then-refusal dead end this
/// product keeps re-learning to avoid.
///
/// The fix threads a `walletCoversAmount` flag from the single caller and gates
/// the button on it; when the wallet can't cover, the slot is a plain "Go back"
/// exit (the Row must never collapse to nothing) and the copy points at the only
/// move that can work — raising the amount or adding naira. Pinned as source
/// text because there is no figure to assert at runtime: the bug was a button
/// that was always present, not a wrong number.
void main() {
  String read(String p) => File(p).readAsStringSync();
  String flat(String s) => s
      .replaceAll(RegExp(r'\s+'), '')
      .replaceAll("''", '')
      .replaceAll('""', '');
  bool has(String haystack, String needle) =>
      flat(haystack).contains(flat(needle));

  final sheet = read('lib/src/features/crypto_pay/presentation/'
      'crypto_conversion_sheet.dart');
  final caller = read('lib/src/features/crypto_pay/presentation/'
      'confirm_crypto_payment.dart');

  test('the single caller computes and passes walletCoversAmount', () {
    expect(has(caller, 'walletCoversAmount: wallet != null && wallet >= totalMinor'),
        isTrue,
        reason: 'the sheet cannot infer wallet coverage from the belowMinimum '
            'enum — the caller, which holds the balance and the amount, must '
            'tell it');
  });

  test('"Pay from wallet" is gated on walletCoversAmount, else a Go back exit', () {
    // The below-min primary slot resolves to payFromWallet only when the wallet
    // covers; otherwise it pops cancel ("Go back"), so the Row always has an
    // exit and never promises a wallet payment that cannot run.
    expect(
        has(sheet,
            'walletCoversAmount ? CoverageChoice.payFromWallet : CoverageChoice.cancel'),
        isTrue,
        reason: 'the button must not offer payFromWallet when the wallet is short');
    expect(has(sheet, "walletCoversAmount ? 'Pay from wallet' : 'Go back'"),
        isTrue,
        reason: 'the label must track where the button actually leads');
  });

  test('the below-min copy stops promising the wallet when it cannot cover', () {
    // Two branches now: `belowMin && walletCoversAmount` keeps the "pay from
    // your wallet instead" copy; a bare `belowMin` says the wallet cannot cover
    // and points at raising the amount / adding naira.
    expect(has(sheet, 'if (belowMin && walletCoversAmount)'), isTrue);
    expect(has(sheet, 'your wallet cannot cover it either') ||
            has(sheet, 'your wallet does not have enough to cover it either'),
        isTrue,
        reason: 'the wallet-short copy must not tell the customer to pay from a '
            'wallet that is short');
  });
}
