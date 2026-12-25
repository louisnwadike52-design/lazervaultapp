import 'package:flutter_test/flutter_test.dart';
import 'package:lazervault/src/features/transaction_history/data/repository/crypto_row_presentation.dart';

/// A crypto send moves no fiat, so accounts-service writes its row with
/// amount 0. The history list rendered that 0 as "₦0.00" beside a subtitle
/// reading "Sent 26.50 USDT to TQCg4r…tfku", because the override that was
/// meant to replace it read `currency`/`amount` while the send saga writes
/// `from_currency`/`from_amount`. These lock both halves down.
void main() {
  group('crypto send', () {
    final sendMeta = {
      'op': 'send',
      'from_currency': 'USDT',
      'from_amount': '26.5000000000000000000',
      'recipient': 'TQCg4r…tfku',
      'recipient_type': 'coin_address',
      'fiat_currency': 'NGN',
      'fiat_estimate': '43206.50',
    };

    test('values the send in naira for the list, grouped, never ₦0.00', () {
      final row = describeCryptoRow(
          category: 'crypto_send', metadata: Map.of(sendMeta));
      expect(row.isSend, isTrue);
      expect(row.fiatEstimateDisplay, '₦43,206.50');
    });

    test('the receipt hero stays the crypto amount, not the estimate', () {
      // 26.5 USDT is what actually left. The naira is priced from a ticker and
      // moves with the market, so it must not headline a receipt.
      final row = describeCryptoRow(
          category: 'crypto_send', metadata: Map.of(sendMeta));
      expect(row.amountDisplayOverride, '26.5 USDT');
    });

    test('reads the saga spelling from_currency/from_amount', () {
      final row = describeCryptoRow(category: 'crypto_send', metadata: {
        'op': 'send',
        'from_currency': 'USDT',
        'from_amount': '26.50',
        'recipient': 'chris',
      });
      // No estimate captured, so the crypto amount carries the column.
      expect(row.fiatEstimateDisplay, isNull);
      expect(row.amountDisplayOverride, '26.5 USDT');
      expect(row.descriptionOverride, 'Sent 26.5 USDT to chris');
      expect(row.assetSymbol, 'USDT');
      expect(row.counterparty, 'chris');
    });

    test('still reads the receive spelling currency/amount', () {
      final row = describeCryptoRow(
          category: 'crypto_send',
          metadata: {'op': 'send', 'currency': 'usdc', 'amount': '1.700000'});
      expect(row.amountDisplayOverride, '1.7 USDC');
      expect(row.fiatEstimateDisplay, isNull);
      expect(row.trimmedAmounts, {'amount': '1.7'});
    });

    test('an unpriced or zero estimate falls back to the crypto amount', () {
      for (final bad in ['0', '', '0.00', 'not a number']) {
        final row = describeCryptoRow(
            category: 'crypto_send',
            metadata: {...sendMeta, 'fiat_estimate': bad});
        expect(row.fiatEstimateDisplay, isNull,
            reason: 'fiat_estimate=$bad must not render as money');
        expect(row.amountDisplayOverride, '26.5 USDT');
      }
    });

    test('a missing fiat_currency is not assumed to be naira', () {
      final meta = Map.of(sendMeta)..remove('fiat_currency');
      final row = describeCryptoRow(category: 'crypto_send', metadata: meta);
      expect(row.fiatEstimateDisplay, isNull);
      expect(row.amountDisplayOverride, '26.5 USDT');
    });

    test('an unknown currency code is spaced, not jammed against the digits',
        () {
      final row = describeCryptoRow(
          category: 'crypto_send',
          metadata: {...sendMeta, 'fiat_currency': 'XAF'});
      expect(row.fiatEstimateDisplay, 'XAF 43,206.50');
    });

    test('full ledger precision is trimmed for the row and written back', () {
      final row = describeCryptoRow(
          category: 'crypto_send', metadata: Map.of(sendMeta));
      expect(row.trimmedAmounts, {'from_amount': '26.5'});
    });
  });

  group('crypto swap is unchanged', () {
    test('renders both legs and goes neutral', () {
      final row = describeCryptoRow(category: 'crypto_convert', metadata: {
        'op': 'convert',
        'from_currency': 'USDT',
        'from_amount': '1.7000000000000000000',
        'to_currency': 'BTC',
        'to_amount': '0.00001500',
      });
      expect(row.isSwap, isTrue);
      expect(row.isSend, isFalse);
      expect(row.amountDisplayOverride, '1.7 USDT → 0.000015 BTC');
      expect(row.descriptionOverride, 'Converted 1.7 USDT to 0.000015 BTC');
      expect(row.assetSymbol, 'BTC');
    });
  });

  group('everything else', () {
    test('an ordinary fiat row overrides nothing', () {
      final row = describeCryptoRow(
          category: 'transfer_out', metadata: {'recipient_name': 'Ada'});
      expect(row.isCryptoOnly, isFalse);
      expect(row.amountDisplayOverride, isNull);
      expect(row.descriptionOverride, isNull);
    });

    test('crypto_buy keeps its real naira amount', () {
      final row =
          describeCryptoRow(category: 'crypto_buy', metadata: {'op': 'buy'});
      expect(row.isCryptoOnly, isFalse);
    });
  });

  group('trimCryptoAmount', () {
    test('trims trailing zeros without touching integers', () {
      expect(trimCryptoAmount('1.7000000000000000000'), '1.7');
      expect(trimCryptoAmount('26.50'), '26.5');
      expect(trimCryptoAmount('5'), '5');
      expect(trimCryptoAmount('0.00001500'), '0.000015');
      expect(trimCryptoAmount(''), '');
    });
  });
}
