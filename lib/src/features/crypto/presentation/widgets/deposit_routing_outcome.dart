import 'package:lazervault/core/utils/currency_formatter.dart';
import 'package:lazervault/src/generated/crypto.pb.dart' show DepositRouting;

/// ONE SOURCE OF TRUTH for how a routed deposit's outcome reads to a customer.
///
/// Used by the Deposit-routing screen's "Recent deposits" AND by the main
/// crypto deposit receipt in transaction history, so the two surfaces can never
/// describe the same deposit two different ways. The wording is deliberate:
/// proceeds_in_wallet and payout_failed are NOT failures — the money is the
/// customer's and already in their wallet — so they are said in full, never as
/// a vague "failed" that would send someone chasing a refund that must not run.

String _naira(int minor) =>
    CurrencySymbols.formatAmountWithCurrency(minor / 100, 'NGN');

/// One plain sentence for a routed deposit's outcome. The server's own reason
/// wins whenever it set one (it knows which cap, which bank).
String depositRoutingOutcome(DepositRouting r) {
  final reason = r.reason.trim();
  switch (r.status) {
    case 'paid_out':
      return 'Sold for ${_naira(r.proceedsMinor.toInt())}. '
          '${_naira(r.feeMinor.toInt())} transfer fee. '
          '${_naira(r.payoutMinor.toInt())} sent to '
          '${r.accountName.isNotEmpty ? r.accountName : 'your bank'}.';
    case 'proceeds_in_wallet':
      // Same status, two meanings — the mode decides which. For a wallet
      // routing this is exactly what was asked for; for a bank routing it is
      // the fallback after a transfer did not run.
      if (r.mode == 'wallet') {
        return 'Sold for ${_naira(r.proceedsMinor.toInt())}, now in your '
            'Lazervault wallet.';
      }
      return 'Sold for ${_naira(r.proceedsMinor.toInt())}. The transfer to '
          'your bank did not go through, so the money is in your Lazervault '
          'wallet.';
    case 'payout_failed':
      return 'Sold for ${_naira(r.proceedsMinor.toInt())}. The bank transfer '
          'was not completed, so the money is in your Lazervault wallet.'
          '${reason.isEmpty ? '' : ' $reason'}';
    case 'below_minimum':
      return reason.isNotEmpty
          ? reason
          : 'Too small for the exchange to sell, so it stayed in your crypto '
              'wallet.';
    case 'skipped_policy':
      return reason.isNotEmpty ? reason : 'Left in your crypto wallet.';
    case 'sell_failed':
      return 'We could not sell this one, so it is still in your crypto '
          'wallet.${reason.isEmpty ? '' : ' $reason'}';
    case 'selling':
    case 'paying_out':
    case 'pending':
      return 'In progress.';
    default:
      return reason.isNotEmpty ? reason : 'In progress.';
  }
}

/// The price a routed deposit actually sold at (naira per coin), or null when
/// nothing was sold. Derived from what the sale really delivered —
/// proceeds / amount — not a market quote.
String? depositRoutingRate(DepositRouting r) {
  final proceeds = r.proceedsMinor.toInt();
  if (proceeds <= 0) return null;
  final amount = double.tryParse(r.depositAmount.trim());
  if (amount == null || amount <= 0) return null;
  final nairaPerCoin = (proceeds / 100.0) / amount;
  if (!nairaPerCoin.isFinite || nairaPerCoin <= 0) return null;
  return 'Rate ${_naira((nairaPerCoin * 100).round())} / ${r.currency.toUpperCase()}';
}
