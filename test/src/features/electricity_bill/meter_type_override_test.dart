import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// THE PAYER CAN CORRECT A SAVED METER'S CLASS BEFORE PAYING.
///
/// A provider does not return whether a meter is prepaid or postpaid — the
/// class is an INPUT at purchase, not an output of validation — so a saved
/// beneficiary (or an auto-detection) can carry the wrong one. Paying a prepaid
/// meter as postpaid returns NO token, which is exactly how a customer lost a
/// purchase: saved "Pay Now" trusted a stored type with nothing to correct it.
///
/// The verified card now lets the payer flip the class where the disco runs
/// both, via `_savedTypeOverride`, which `_meterType` honours and the purchase
/// sends. Pinned as source text: the invariant is the presence of the override
/// and its gating, not a runtime figure.
void main() {
  final src = File('lib/src/features/electricity_bill/presentation/widgets/'
          'electricity_quick_buy.dart')
      .readAsStringSync();
  String flat(String s) => s.replaceAll(RegExp(r'\s+'), '');
  bool has(String needle) => flat(src).contains(flat(needle));

  test('_meterType honours the override before the stored/detected type', () {
    // The override must come FIRST in the saved branch, so a correction wins
    // over the (possibly wrong) stored class.
    expect(has('_meterType => _meter != null ? (_savedTypeOverride ??'), isTrue,
        reason: 'the saved branch must prefer _savedTypeOverride');
  });

  test('the override is cleared on a fresh meter and on an entry-mode switch', () {
    // A correction belongs to the meter it was made on; it must never leak onto
    // the next meter or survive switching auto/manual.
    expect(
        RegExp(r'_savedTypeOverride\s*=\s*null').allMatches(src).length >= 2,
        isTrue,
        reason: 'clear it in both _onMeterChanged and _setEntryMode');
  });

  test('the toggle is offered only where the disco runs both classes', () {
    // A flip must never pick a class the disco does not serve.
    expect(has('_discoFor(m.providerCode)?.supportsBothMeterTypes'), isTrue,
        reason: 'gate the change affordance on supportsBothMeterTypes');
    expect(has('onTap: _toggleSavedType'), isTrue);
  });
}
