import 'package:intl/intl.dart';
import 'package:lazervault/core/config/country_config.dart';

/// How a crypto-only ledger row presents itself in transaction history.
///
/// Buy and sell move real naira, so their rows need nothing from this file.
/// Send, swap and receive move none, and accounts-service writes them with
/// amount 0 — correctly, because inventing a balance movement would corrupt
/// the ledger. Rendering that 0 verbatim printed "₦0.00" against a transfer
/// that really happened, so the figures are rebuilt from the metadata
/// crypto-service stamps on the row.
///
/// THE TRAP THIS FILE EXISTS TO CONTAIN: the metadata keys differ by op.
///
///   send     from_currency / from_amount   crypto_withdraw_saga_validate.go
///   convert  from_* and to_*               swap_completion_deliver.go
///   receive  currency / amount             crypto_withdraw_saga_notify.go
///
/// Reading `currency`/`amount` for a SEND therefore finds nothing at all, which
/// is exactly how every crypto send came to show ₦0.00 while its own subtitle
/// read "Sent 26.50 USDT to …". Both spellings are accepted here.
///
/// The FIAT ESTIMATE the service captured at send time (`fiat_estimate` +
/// `fiat_currency`) is returned separately from the crypto amount, because the
/// two surfaces want different things. The dense history list wants naira, like
/// every other row in it. A receipt wants the crypto amount as its headline:
/// 26.5 USDT is what actually left, while the naira is an estimate that moves
/// with the market, and a receipt that heroes an estimate overstates it.
///
/// Neither figure may ever be written into the row's `amount`. That is 0 by
/// design, and spending totals would start counting money that never moved.
class CryptoRowDisplay {
  const CryptoRowDisplay({
    this.isSwap = false,
    this.isSend = false,
    this.amountDisplayOverride,
    this.fiatEstimateDisplay,
    this.descriptionOverride,
    this.assetSymbol,
    this.counterparty,
    this.trimmedAmounts = const {},
  });

  /// Neither a swap nor a send: an ordinary fiat row, nothing to override.
  static const CryptoRowDisplay none = CryptoRowDisplay();

  final bool isSwap;
  final bool isSend;

  /// The crypto amount, pre-formatted ("26.5 USDT"). The receipt hero.
  final String? amountDisplayOverride;

  /// What it was worth in fiat when it moved ("₦43,206.50"), or null when the
  /// asset could not be priced. The history list column.
  final String? fiatEstimateDisplay;

  /// A fuller sentence than the stored description, when the legs allow one.
  final String? descriptionOverride;

  /// The asset this row is about, for the row icon.
  final String? assetSymbol;

  /// Who the send went to, for the receipt's "To" line.
  final String? counterparty;

  /// Full-precision ledger amounts ("1.7000000000000000000") trimmed for
  /// display, keyed by the metadata key they came from, to be written back.
  final Map<String, String> trimmedAmounts;

  bool get isCryptoOnly => isSwap || isSend;
}

/// Trims a full-precision ledger amount for display: "1.7000000000000000000"
/// becomes "1.7", "26.50" stays "26.5", "5" is untouched.
String trimCryptoAmount(String raw) {
  var s = raw.trim();
  if (s.isEmpty || !s.contains('.')) return s;
  s = s.replaceAll(RegExp(r'0+$'), '');
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return s.isEmpty ? '0' : s;
}

/// Builds the presentation for a crypto-only row, or [CryptoRowDisplay.none].
CryptoRowDisplay describeCryptoRow({
  required String category,
  required Map<String, dynamic> metadata,
}) {
  final cat = category.toLowerCase();
  final op = (metadata['op']?.toString() ?? '').toLowerCase();

  final isSwap = cat.contains('crypto_convert') || op == 'convert';
  final isSend = !isSwap && (cat.contains('crypto_send') || op == 'send');
  if (!isSwap && !isSend) return CryptoRowDisplay.none;

  if (isSwap) return _describeSwap(metadata);
  return _describeSend(metadata);
}

CryptoRowDisplay _describeSwap(Map<String, dynamic> metadata) {
  final fromCcy = _upper(metadata['from_currency']);
  final toCcy = _upper(metadata['to_currency']);
  final fromAmt = trimCryptoAmount(_text(metadata['from_amount']));
  final toAmt = trimCryptoAmount(_text(metadata['to_amount']));

  String? amountOverride;
  String? descriptionOverride;
  final trimmed = <String, String>{};
  if (fromCcy.isNotEmpty &&
      toCcy.isNotEmpty &&
      fromAmt.isNotEmpty &&
      toAmt.isNotEmpty) {
    amountOverride = '$fromAmt $fromCcy → $toAmt $toCcy';
    descriptionOverride = 'Converted $fromAmt $fromCcy to $toAmt $toCcy';
    trimmed['from_amount'] = fromAmt;
    trimmed['to_amount'] = toAmt;
  }
  return CryptoRowDisplay(
    isSwap: true,
    amountDisplayOverride: amountOverride,
    descriptionOverride: descriptionOverride,
    assetSymbol: toCcy.isNotEmpty ? toCcy : null,
    trimmedAmounts: trimmed,
  );
}

CryptoRowDisplay _describeSend(Map<String, dynamic> metadata) {
  // `from_*` is what the send saga writes; `currency`/`amount` is the receive
  // shape, and the spelling the app used to read for both.
  final amountKey =
      _text(metadata['from_amount']).isNotEmpty ? 'from_amount' : 'amount';
  final ccy =
      _firstNonEmptyUpper([metadata['from_currency'], metadata['currency']]);
  final amt = trimCryptoAmount(_text(metadata[amountKey]));

  final cryptoLabel = (ccy.isNotEmpty && amt.isNotEmpty) ? '$amt $ccy' : null;
  final recipient = _text(metadata['recipient']);

  return CryptoRowDisplay(
    isSend: true,
    amountDisplayOverride: cryptoLabel,
    // Null when the asset could not be priced, so the list falls back to the
    // crypto amount. Either way a send is never rendered as ₦0.00.
    fiatEstimateDisplay: _fiatLabel(metadata),
    descriptionOverride: (cryptoLabel != null && recipient.isNotEmpty)
        ? 'Sent $cryptoLabel to $recipient'
        : null,
    assetSymbol: ccy.isNotEmpty ? ccy : null,
    counterparty: recipient.isNotEmpty ? recipient : null,
    trimmedAmounts: amt.isNotEmpty ? {amountKey: amt} : const {},
  );
}

/// "₦43,206.50" from the captured estimate, or null when none was captured.
/// A zero or unparseable estimate is "unknown", never a confident 0.00.
String? _fiatLabel(Map<String, dynamic> metadata) {
  final ccy = _upper(metadata['fiat_currency']);
  if (ccy.isEmpty) return null;
  final value = double.tryParse(_text(metadata['fiat_estimate']));
  if (value == null || value <= 0) return null;
  final symbol = CountryConfigs.symbolForCurrency(ccy);
  final amount = NumberFormat('#,##0.00').format(value);
  // symbolForCurrency returns the code itself for anything it does not know;
  // "NGN 43,206.50" reads correctly, "₦43,206.50" needs no separator.
  return symbol == ccy ? '$symbol $amount' : '$symbol$amount';
}

String _text(dynamic v) => v?.toString().trim() ?? '';

String _upper(dynamic v) => _text(v).toUpperCase();

String _firstNonEmptyUpper(List<dynamic> candidates) {
  for (final c in candidates) {
    final s = _upper(c);
    if (s.isNotEmpty) return s;
  }
  return '';
}
