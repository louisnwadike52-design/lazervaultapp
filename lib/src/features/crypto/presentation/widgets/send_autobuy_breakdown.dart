import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/utils/currency_formatter.dart';
import 'package:lazervault/src/features/crypto/domain/repositories/crypto_repository.dart';

/// SEND WITH AUTO-BUY — the cost the customer consents to BEFORE the single PIN.
///
/// When a send is larger than the held balance, the backend buys the shortfall
/// from the customer's naira. This widget shows exactly what that costs — held,
/// the amount to buy, the rate, the platform margin, and the all-in naira total —
/// so the naira spend is seen and agreed to, not implicit in a checkbox. It
/// fetches a live, to-denominated buy quote for the shortfall (the same quote the
/// server will re-mint at execution; the figures are therefore "approx", and the
/// binding cost is the exchange's at run time, covered by the server's buffer).
///
/// It NEVER blocks the send: if the quote cannot be fetched it falls back to an
/// indicative figure from the local unit price, because the authority on the
/// actual cost is the backend, not this preview.
class SendAutobuyBreakdown extends StatefulWidget {
  const SendAutobuyBreakdown({
    super.key,
    required this.accountId,
    required this.symbol,
    required this.heldCoin,
    required this.shortfallCoin,
    required this.decimals,
    required this.indicativeUnitPrice,
  });

  final String accountId;
  final String symbol; // e.g. "USDT"
  final double heldCoin;
  final double shortfallCoin;
  final int decimals;
  final double indicativeUnitPrice; // NGN per coin, for the fallback

  @override
  State<SendAutobuyBreakdown> createState() => _SendAutobuyBreakdownState();
}

class _SendAutobuyBreakdownState extends State<SendAutobuyBreakdown> {
  bool _loading = true;
  SwapQuoteReceipt? _quote;

  int get _targetMinor =>
      (widget.shortfallCoin * math.pow(10, widget.decimals)).ceil();

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final repo = serviceLocator<CryptoRepository>();
      final q = await repo.createSwapQuote(
        accountId: widget.accountId,
        side: 'buy',
        fromCurrency: 'ngn',
        toCurrency: widget.symbol.toLowerCase(),
        // Zero FROM + a TO target selects the to-denominated branch (buy exactly
        // this much coin); the quote returns the naira it costs.
        fromAmountMinorUnits: 0,
        toAmountMinorUnits: _targetMinor,
        clientIntentId:
            'SABQUOTE-${DateTime.now().microsecondsSinceEpoch}-${widget.symbol.toLowerCase()}',
        description: 'Preview top-up to send ${widget.symbol.toUpperCase()}',
      );
      if (!mounted) return;
      setState(() {
        _quote = q;
        _loading = false;
      });
    } catch (_) {
      // Fall back to the indicative figure — never block the send on a preview.
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  String get _sym => CurrencySymbols.currentSymbol;

  String _naira(double major) => '$_sym${major.toStringAsFixed(2)}';

  String _coin(double amount) =>
      '${amount.toStringAsFixed(widget.decimals > 6 ? 6 : widget.decimals)} ${widget.symbol.toUpperCase()}';

  @override
  Widget build(BuildContext context) {
    // Resolve the figures: server quote when we have it, else indicative.
    final q = _quote;
    final buyCost = q != null
        ? (double.tryParse(q.fromAmount) ?? _indicativeCost)
        : _indicativeCost;
    final marginNaira = q != null ? q.spreadMinorUnits / 100.0 : 0.0;
    final total = buyCost + marginNaira;
    final rawRate = q != null
        ? (double.tryParse(q.quotedPrice) ?? widget.indicativeUnitPrice)
        : widget.indicativeUnitPrice;
    // The quote sometimes returns a 0 quoted_price while carrying a real
    // from_amount, which showed a bogus "Rate 0.00". Derive the rate from the
    // actual buy cost so it is always consistent with the figures shown.
    final rate = rawRate > 0
        ? rawRate
        : (widget.shortfallCoin > 0 && buyCost > 0
            ? buyCost / widget.shortfallCoin
            : 0.0);

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, size: 16, color: Colors.amber),
              const SizedBox(width: 6),
              Text(
                'Top up to cover this send',
                style: TextStyle(
                  color: Colors.amber.shade200,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _row('You hold', _coin(widget.heldCoin)),
          _row('Buy to cover', _coin(widget.shortfallCoin)),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.amber),
                ),
              ),
            )
          else ...[
            if (rate > 0) _row('Rate', '$_sym${rate.toStringAsFixed(2)} / ${widget.symbol.toUpperCase()}'),
            _row('Buy cost', _naira(buyCost)),
            if (marginNaira > 0) _row('Platform fee', _naira(marginNaira)),
            const Divider(height: 16, color: Colors.white12),
            _row('From your naira', _naira(total), strong: true),
          ],
          const SizedBox(height: 6),
          Text(
            'Approximate. The exact cost is set when the top-up runs, and a '
            'small buffer covers any price change.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11),
          ),
        ],
      ),
    );
  }

  double get _indicativeCost => widget.indicativeUnitPrice > 0
      ? widget.shortfallCoin * widget.indicativeUnitPrice
      : 0;

  Widget _row(String label, String value, {bool strong = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: strong ? Colors.white : Colors.white.withValues(alpha: 0.9),
                fontSize: 13,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
