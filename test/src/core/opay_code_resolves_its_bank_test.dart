import 'package:flutter_test/flutter_test.dart';
import 'package:lazervault/core/utilities/bank_logo_manifest.dart';
import 'package:lazervault/core/utilities/banks_data.dart';

/// ONE BANK, TWO CODES, AND THE HISTORY ROW ONLY KNEW ONE OF THEM.
///
/// OPay is 999992 on Flutterwave and 305 on Nomba — PhoneAccountBanks keeps no
/// codes at all precisely because of this. Nomba is the INBOUND rail, so a
/// transfer arriving from OPay carries 305, which BanksData (sourced from
/// Flutterwave) does not list. The repository therefore set no bank_name, and
/// TransactionAvatar draws a generic arrow whenever bank_name is empty — so
/// the same bank showed its logo on some rows and an anonymous glyph on
/// others.
void main() {
  test('OPay resolves a logo from BOTH rails spellings', () {
    final flutterwave = bundledBankLogoAsset('999992');
    expect(flutterwave, isNotNull,
        reason: 'the bundled OPay logo must still resolve by its own code');
    expect(bundledBankLogoAsset('305'), flutterwave,
        reason: "Nomba's code for OPay must reach the same bundled asset, or "
            'an inbound OPay transfer has no logo');
    expect(bundledBankLogoAsset('100004'), flutterwave,
        reason: 'the existing Flutterwave alias must keep working');
  });

  test('the inbound code resolves a NAME, which is what gates the logo', () {
    // TransactionAvatar renders BankLogo only when bank_name is non-empty, so
    // the alias above is inert without this.
    expect(BanksData.getBankNameByCode('305'), isNull,
        reason: 'the routing list must NOT learn a second rail code — it feeds '
            'the bank pickers, and a code from the wrong rail pays the wrong '
            'bank');
    expect(displayBankNameForAltCode('305'), 'OPay',
        reason: 'so the display-only fallback is what names the row');
  });

  test('the display map cannot be mistaken for a routing list', () {
    // Positive evidence only: an unknown code resolves to nothing rather than
    // guessing a bank onto a row.
    expect(displayBankNameForAltCode('999999'), isNull);
    expect(displayBankNameForAltCode(''), isNull);
    expect(displayBankNameForAltCode(null), isNull);
  });
}
