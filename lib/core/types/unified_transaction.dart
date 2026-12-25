import 'package:flutter/material.dart';
import 'package:lazervault/core/config/country_config.dart';
import 'package:equatable/equatable.dart';
part 'unified_transaction_widgets.dart';

/// Unified transaction model supporting all service types
class UnifiedTransaction extends Equatable {
  final String id;
  final TransactionServiceType serviceType;
  final String title;
  final String? description;
  final double amount;
  final String currency;
  final DateTime createdAt;
  final UnifiedTransactionStatus status;
  final TransactionFlow flow;
  final String? transactionReference;

  /// The reference as the CUSTOMER should see it.
  ///
  /// A reservation is booked against accounts-service under its own key,
  /// "HOLD-<business reference>" (utility-payments bill_reserve_funds.go), and
  /// that is the right key for the hold: it is what capture and release look
  /// the reservation up by. It is not a reference the customer has any use
  /// for, and while a purchase is still pending it was the only thing the
  /// receipt had to show — an airtime purchase displayed, copied, shared and
  /// QR-encoded "HOLD-AIR-1791750032-332db828".
  ///
  /// The business reference is the part after the prefix, and it is also what
  /// support can actually find: it is bill_payments.reference. Stripping is
  /// done HERE rather than at each call site so the detail row, the copy
  /// button, the QR and the shared PDF cannot disagree about what the
  /// reference is.
  ///
  /// Only the reservation prefixes are removed. HOLD-CAP-<id> is deliberately
  /// left alone: that is a settlement row in its own right, and
  /// external_transfer_merge keys on it.
  String? get displayReference {
    final raw = transactionReference?.trim();
    if (raw == null || raw.isEmpty) return transactionReference;
    if (raw.startsWith('HOLD-CAP')) return raw;
    if (raw.startsWith('HOLD-')) {
      final stripped = raw.substring(5).trim();
      if (stripped.isNotEmpty) return stripped;
    }
    // IDEM-CR-/IDEM-DR-/IDEM-XFER- are accounts-service's DEDUP markers, not
    // references a human ever quotes. accounts-service stores the transaction
    // reference AS the idempotency marker so FindByReference can dedupe a
    // retried credit (see idem_reference.go), which means the business
    // reference the service actually generated — SPRAY-WD-<uuid>,
    // SPRAY-FUND-<uuid> — ends up buried behind that prefix.
    //
    // Measured on prod: a Lazerspray withdrawal stored
    // `IDEM-CR-SPRAY-WD-53a25fe4-…` in reference while the DESCRIPTION read
    // "SprayMe wallet withdrawal. Ref SPRAY-WD-53a25fe4-…". The service had
    // duplicated the reference into the description precisely because the
    // reference column was unusable — so the receipt showed the same id twice,
    // once mangled and once inside a sentence.
    //
    // Stripped for the same reason HOLD- is: it is an internal key. HOLD-CAP
    // stays whole above because that IS a settlement row in its own right.
    final idem = RegExp(r'^IDEM-[A-Z]+-');
    if (idem.hasMatch(raw)) {
      final stripped = raw.replaceFirst(idem, '').trim();
      if (stripped.isNotEmpty) return stripped;
    }
    return raw;
  }

  final Map<String, dynamic>? metadata;
  final String? counterpartyName;
  final String? counterpartyAccount;

  /// Optional pre-formatted hero string that overrides the default fiat
  /// formatting (`₦#,##0.00`). Used for crypto-denominated receipts (e.g. a
  /// crypto send is "5.000000 USDT", not a 2-decimal fiat amount). When null,
  /// the receipt formats [amount] with [currency] as before.
  final String? amountDisplayOverride;

  /// What a crypto-only row was worth in fiat at the moment it moved, already
  /// formatted ("₦43,206.50"). A send, swap or receive moves no naira, so the
  /// ledger amount is 0 and the history LIST would otherwise print "₦0.00"
  /// against a real transfer.
  ///
  /// Deliberately separate from [amountDisplayOverride]: this is an ESTIMATE,
  /// priced from the ticker at the time, so it belongs in a dense list column
  /// but not as the hero of a receipt. The receipt keeps the crypto amount as
  /// its headline — that is the thing that actually left — and shows this
  /// figure as its own clearly-labelled row.
  final String? fiatEstimateDisplay;

  /// For crypto receipts: the asset's real logo URL (CoinGecko/Quidax image).
  /// When set (with [assetSymbol]), the receipt hero renders the actual asset
  /// logo (with an initials fallback) instead of the generic service icon, so
  /// a USDT receipt shows the Tether logo — never a shared Bitcoin icon.
  final String? assetImageUrl;

  /// For crypto receipts: the asset ticker (e.g. "USDT"). Presence of this
  /// value switches the hero to the per-asset avatar; drives the initials
  /// fallback when [assetImageUrl] is absent or fails to load.
  final String? assetSymbol;

  /// Wallet balance immediately BEFORE this transaction, in major units.
  ///
  /// Comes from `transactions.balance_before`, which accounts-service has
  /// recorded all along and already returns on the wire — every one of the 246
  /// transactions in the last 30 days carries it. It is nullable because not
  /// every row in a unified history is a wallet movement: a crypto leg or a
  /// service-local record has no wallet balance to state, and inventing 0.00
  /// for those would read as "the account was emptied".
  final double? balanceBefore;

  /// Wallet balance immediately AFTER this transaction, in major units.
  /// Nullable for the same reason as [balanceBefore].
  final double? balanceAfter;

  /// True when both balances are present, so a surface can decide to show the
  /// pair or omit the section entirely rather than printing a half row.
  bool get hasBalances => balanceBefore != null && balanceAfter != null;

  const UnifiedTransaction({
    required this.id,
    required this.serviceType,
    required this.title,
    this.description,
    required this.amount,
    required this.currency,
    required this.createdAt,
    required this.status,
    required this.flow,
    this.transactionReference,
    this.metadata,
    this.counterpartyName,
    this.counterpartyAccount,
    this.amountDisplayOverride,
    this.fiatEstimateDisplay,
    this.assetImageUrl,
    this.assetSymbol,
    this.balanceBefore,
    this.balanceAfter,
  });

  /// Format amount with currency symbol and flow indicator
  String get formattedAmount {
    // Crypto-denominated rows (swap/send) pre-format their display — a swap
    // shows its legs ("1.7 USDT → 1.08 XRP"), never a fiat "₦0.00".
    final override = amountDisplayOverride;
    if (override != null && override.isNotEmpty) {
      return '${flow.prefix}$override';
    }
    // One table, not a two-currency chain. This knew NGN and USD and printed
    // the bare CODE for everything else, so a GBP row read "GBP1500.00".
    final symbol = CountryConfigs.symbolForCurrency(currency);
    return '${flow.prefix}$symbol${_withThousands(amount)}';
  }

  /// Get service-specific icon
  IconData get serviceIcon => serviceType.icon;

  /// Get service-specific color
  Color get serviceColor => serviceType.color;

  /// Get status color
  Color get statusColor => status.color;

  @override
  List<Object?> get props => [
        id,
        serviceType,
        title,
        description,
        amount,
        currency,
        createdAt,
        status,
        flow,
        transactionReference,
        metadata,
        counterpartyName,
        counterpartyAccount,
        amountDisplayOverride,
        fiatEstimateDisplay,
        assetImageUrl,
        assetSymbol,
        balanceBefore,
        balanceAfter,
      ];

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceType': serviceType.name,
      'title': title,
      'description': description,
      'amount': amount,
      'currency': currency,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
      'flow': flow.name,
      'transactionReference': transactionReference,
      'metadata': metadata,
      'counterpartyName': counterpartyName,
      'counterpartyAccount': counterpartyAccount,
      'amountDisplayOverride': amountDisplayOverride,
      'fiatEstimateDisplay': fiatEstimateDisplay,
      'assetImageUrl': assetImageUrl,
      'assetSymbol': assetSymbol,
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
    };
  }

  /// Create from JSON
  factory UnifiedTransaction.fromJson(Map<String, dynamic> json) {
    return UnifiedTransaction(
      id: json['id'] as String,
      serviceType: TransactionServiceType.fromString(
        json['serviceType'] as String? ?? 'unknown',
      ),
      title: json['title'] as String,
      description: json['description'] as String?,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      status: UnifiedTransactionStatus.fromString(
        json['status'] as String? ?? 'pending',
      ),
      flow: TransactionFlow.values.firstWhere(
        (f) => f.name == json['flow'],
        orElse: () => TransactionFlow.neutral,
      ),
      transactionReference: json['transactionReference'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      counterpartyName: json['counterpartyName'] as String?,
      counterpartyAccount: json['counterpartyAccount'] as String?,
      amountDisplayOverride: json['amountDisplayOverride'] as String?,
      fiatEstimateDisplay: json['fiatEstimateDisplay'] as String?,
      assetImageUrl: json['assetImageUrl'] as String?,
      assetSymbol: json['assetSymbol'] as String?,
      balanceBefore: (json['balanceBefore'] as num?)?.toDouble(),
      balanceAfter: (json['balanceAfter'] as num?)?.toDouble(),
    );
  }

  /// Create from airtime transaction
  factory UnifiedTransaction.fromAirtime(Map<String, dynamic> airtimeTxn) {
    return UnifiedTransaction(
      id: airtimeTxn['id'] as String,
      serviceType: TransactionServiceType.airtime,
      title: '${airtimeTxn['networkProvider'] ?? 'Network'} Airtime',
      description: airtimeTxn['recipientPhoneNumber'] as String?,
      amount: (airtimeTxn['amount'] as num).toDouble(),
      currency: airtimeTxn['currency'] as String? ?? 'NGN',
      createdAt: DateTime.parse(airtimeTxn['createdAt'] as String? ??
              DateTime.now().toIso8601String())
          .toLocal(),
      status: UnifiedTransactionStatus.fromString(
        airtimeTxn['status'] as String? ?? 'pending',
      ),
      flow: TransactionFlow.outgoing,
      transactionReference: airtimeTxn['transactionReference'] as String?,
      metadata: {
        'networkProvider': airtimeTxn['networkProvider'],
        'recipientName': airtimeTxn['recipientName'],
      },
    );
  }

  /// Create from gift card transaction
  factory UnifiedTransaction.fromGiftCard(Map<String, dynamic> giftCardTxn) {
    final type = giftCardTxn['transactionType'] as String? ?? 'purchase';
    return UnifiedTransaction(
      id: giftCardTxn['id'] as String,
      serviceType: TransactionServiceType.giftCard,
      title: '${giftCardTxn['brandName'] ?? 'Gift Card'}',
      description: giftCardTxn['description'] as String?,
      amount: (giftCardTxn['amount'] as num).toDouble(),
      currency: giftCardTxn['currency'] as String? ?? 'USD',
      createdAt: DateTime.parse(giftCardTxn['transactionDate'] as String? ??
              DateTime.now().toIso8601String())
          .toLocal(),
      status: UnifiedTransactionStatus.fromString(
        giftCardTxn['status'] as String? ?? 'pending',
      ),
      flow:
          type == 'sell' ? TransactionFlow.incoming : TransactionFlow.outgoing,
      transactionReference: giftCardTxn['id'] as String?,
      metadata: {
        'brandName': giftCardTxn['brandName'],
        'transactionType': type,
      },
    );
  }

  /// Create from electricity bill transaction
  factory UnifiedTransaction.fromElectricityBill(Map<String, dynamic> billTxn) {
    return UnifiedTransaction(
      id: billTxn['id'] as String,
      serviceType: TransactionServiceType.electricity,
      title: 'Electricity Bill',
      description: billTxn['meterNumber'] as String?,
      amount: (billTxn['amount'] as num).toDouble(),
      currency: billTxn['currency'] as String? ?? 'NGN',
      createdAt: DateTime.parse(billTxn['paymentDate'] as String? ??
              DateTime.now().toIso8601String())
          .toLocal(),
      status: UnifiedTransactionStatus.fromString(
        billTxn['status'] as String? ?? 'pending',
      ),
      flow: TransactionFlow.outgoing,
      transactionReference: billTxn['transactionReference'] as String?,
      metadata: {
        'meterNumber': billTxn['meterNumber'],
        'customerName': billTxn['customerName'],
        'units': billTxn['units'],
      },
    );
  }

  /// Create a copy with modified fields
  UnifiedTransaction copyWith({
    String? id,
    TransactionServiceType? serviceType,
    String? title,
    String? description,
    double? amount,
    String? currency,
    DateTime? createdAt,
    UnifiedTransactionStatus? status,
    TransactionFlow? flow,
    String? transactionReference,
    Map<String, dynamic>? metadata,
    String? counterpartyName,
    String? counterpartyAccount,
    String? amountDisplayOverride,
    String? fiatEstimateDisplay,
    String? assetImageUrl,
    String? assetSymbol,
  }) {
    return UnifiedTransaction(
      id: id ?? this.id,
      serviceType: serviceType ?? this.serviceType,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      flow: flow ?? this.flow,
      transactionReference: transactionReference ?? this.transactionReference,
      metadata: metadata ?? this.metadata,
      counterpartyName: counterpartyName ?? this.counterpartyName,
      counterpartyAccount: counterpartyAccount ?? this.counterpartyAccount,
      amountDisplayOverride:
          amountDisplayOverride ?? this.amountDisplayOverride,
      fiatEstimateDisplay: fiatEstimateDisplay ?? this.fiatEstimateDisplay,
      assetImageUrl: assetImageUrl ?? this.assetImageUrl,
      assetSymbol: assetSymbol ?? this.assetSymbol,
    );
  }
}

/// Groups an amount's integer part — "1500.00" reads as a reference number,
/// "1,500.00" reads as money.
String _withThousands(double v) => v.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+\.)'),
      (m) => '${m[1]},',
    );
