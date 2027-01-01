import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// THE CONFIRM SCREEN MUST SHOW THE CLASS THE DISCO CONFIRMED, NOT THE GUESS.
///
/// The provider's verify names a meter only for its REAL class, so the backend
/// races both and returns the class that actually matched
/// (validationResult.meterType). The cubit used to emit MeterValidated with the
/// REQUEST's meterType — the user's guess, or a saved beneficiary's stored
/// class — so a prepaid meter looked up as postpaid reached the confirm screen
/// AND the receipt labelled "Postpaid", then was charged postpaid and returned
/// no token. Pinned as source text: the invariant is which field the emit uses.
void main() {
  final cubit = File('lib/src/features/electricity_bill/presentation/cubit/'
          'electricity_bill_cubit.dart')
      .readAsStringSync();
  String flat(String s) => s.replaceAll(RegExp(r'\s+'), '');
  bool has(String needle) => flat(cubit).contains(flat(needle));

  test('MeterValidated carries the validated class, not the request class', () {
    // The emit must take its meterType from the confirmed result.
    expect(has('final confirmedType = validationResult.meterType;'), isTrue,
        reason: 'the confirmed class must come from the backend result');
    expect(has('meterType: confirmedType,'), isTrue,
        reason: 'MeterValidated must emit the confirmed class');
    // And must NOT fall back to echoing the request type on the confirmed path.
    final at = cubit.indexOf('emit(MeterValidated(');
    expect(at, greaterThan(-1));
    final body = cubit.substring(at, at + 260);
    expect(body.contains('meterType: meterType,'), isFalse,
        reason: 'the confirmed emit must not echo the request meterType');
  });
}
