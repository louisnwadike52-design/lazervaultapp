import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// "CHANGE AMOUNT" MUST EXIST WHERE IT WORKS, AND NOWHERE ELSE.
///
/// Below the exchange floor there are two ways forward, and the sheet's copy
/// had always named both — "pay from your wallet instead, or change the
/// amount". Only the first had a button, so a customer who wanted to pay with
/// crypto was offered one tap that quietly abandoned it. The floor is a rule
/// about the AMOUNT, so raising it is the move that makes crypto work.
///
/// The mirror defect is offering the button where the amount is FIXED: a cable
/// package, a data plan and a tagged invoice are priced by the thing being
/// bought, and "Change amount" there names an action the customer cannot take.
///
/// Both halves are pinned here, per surface, because this is a property of
/// which files pass the callback — and that is exactly what a widget test of
/// the sheet alone cannot see.
void main() {
  String body(String path) {
    final f = File(path);
    expect(f.existsSync(), isTrue, reason: '$path is missing');
    return f
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
  }

  // Surfaces that own an editable amount field.
  const editable = <String>[
    'lib/src/features/internet_bill/presentation/widgets/internet_quick_buy.dart',
    'lib/src/features/electricity_bill/presentation/widgets/electricity_quick_buy.dart',
    'lib/src/features/water_bill/presentation/widgets/water_quick_buy.dart',
    'lib/src/features/airtime/presentation/widgets/airtime_quick_buy.dart',
    'lib/src/features/funds/presentation/widgets/send_funds/send_funds_amount_sheet.dart',
    'lib/src/features/funds/presentation/widgets/send_funds/initiate_send_funds.dart',
  ];

  // Surfaces whose amount is set by the item being bought.
  const fixedPrice = <String>[
    'lib/src/features/cable_tv/presentation/widgets/cable_tv_quick_buy.dart',
    'lib/src/features/data_bundles/presentation/widgets/data_quick_buy.dart',
    'lib/src/features/invoice/presentation/widgets/pay_tagged_invoice_dialog.dart',
  ];

  test('every editable surface can send the customer back to the amount', () {
    for (final path in editable) {
      final src = body(path);
      expect(src, contains('onChangeAmount:'),
          reason: '$path owns an amount field but offers no way back to it — '
              'a sub-floor crypto payment there can only fall back to the '
              'wallet, abandoning the payment method the customer chose');
      expect(src, contains('focusAmountForEditing('),
          reason: '$path must use the shared action, so the figure is selected '
              'and the keyboard raised rather than the old amount just sitting '
              'there looking like nothing happened');
    }
  });

  test('a fixed-price surface does NOT offer to change the amount', () {
    for (final path in fixedPrice) {
      final src = body(path);
      expect(src.contains('onChangeAmount:'), isFalse,
          reason: '$path is priced by the package/plan/invoice, so the '
              'customer cannot change the amount — offering the button names '
              'an action they cannot take');
    }
  });

  test('the button is derived from the callback, never a second flag', () {
    final confirm = body(
        'lib/src/features/crypto_pay/presentation/confirm_crypto_payment.dart');
    expect(confirm, contains('canChangeAmount: onChangeAmount != null'),
        reason: 'the button and the thing it does must come from one source, '
            'or a surface can show it with nowhere to go');
    expect(confirm, contains('onChangeAmount?.call()'),
        reason: 'the choice must reach the caller');
  });

  test('the floor is still assessed BEFORE the PIN, for every surface', () {
    // The whole point: belowMinimum is decided at the confirmation sheet, so a
    // customer never types a PIN for a payment the exchange will refuse.
    final confirm = body(
        'lib/src/features/crypto_pay/presentation/confirm_crypto_payment.dart');
    expect(confirm, contains('cryptoOrderFloorFiatMinor('),
        reason: 'the per-coin exchange floor must be resolved here');
    expect(confirm, contains('minFiatMinor: minFiatMinor'),
        reason: 'and handed to the sheet so it can NAME the floor');

    for (final path in [...editable, ...fixedPrice]) {
      expect(body(path), contains('confirmCryptoPayment('),
          reason: '$path offers pay-with-crypto but skips the pre-PIN '
              'confirmation, so its only feedback is a server refusal after '
              'the customer has already entered a PIN');
    }
  });
}
