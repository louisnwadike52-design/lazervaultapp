part of 'unified_transaction.dart';

/// Unified transaction type enum supporting all services
enum TransactionServiceType {
  // Utility bill family — keep all five bill types in one cluster so the
  // user reads "those are all bills" at a glance.
  airtime('Airtime', Icons.phone_android, Color(0xFFFFCC00)),
  data('Mobile Data', Icons.signal_cellular_alt, Color(0xFF06B6D4)),
  electricity('Electricity', Icons.bolt, Color(0xFF00B04F)),
  water('Water Bill', Icons.water_drop, Color(0xFF3B82F6)),
  tvSubscription('TV Subscription', Icons.tv, Color(0xFFEF4444)),
  internet('Internet Bill', Icons.wifi, Color(0xFF0EA5E9)),
  education('Education', Icons.school, Color(0xFFA855F7)),
  betting('Betting', Icons.sports_soccer, Color(0xFF8B5CF6)),
  epin('Recharge Card', Icons.confirmation_number, Color(0xFFF97316)),

  // Send / receive money family — outgoing flows.
  transfer('Transfer', Icons.swap_horiz, Color.fromARGB(255, 78, 3, 208)),
  batchTransfer('Batch Transfer', Icons.group_outlined, Color(0xFF8B5CF6)),
  splitBill('Split Bill', Icons.receipt_outlined, Color(0xFFFB923C)),
  tagPay('Tag Pay', Icons.local_offer, Color(0xFF14B8A6)),
  qrPayment('QR Payment', Icons.qr_code_2, Color(0xFFEC4899)),
  idPay('PayID', Icons.badge_outlined, Color(0xFF9B6DFF)),
  contactlessPay('Tap to Pay', Icons.contactless_outlined, Color(0xFF6F42C1)),
  // SoftPOS: the merchant's phone reading a customer's CARD. Distinct from
  // contactlessPay (phone-to-phone between two LazerVault users) and from
  // `sale` (a business record, not a card rail) — a receipt that says which of
  // the three happened is the difference between a customer dispute being
  // answerable and not.
  cardAcceptance('Card Payment', Icons.credit_card, Color(0xFF0F9D58)),
  rmb('RMB Transfer', Icons.currency_yuan, Color(0xFFE60012)),

  // Stored value / commerce.
  invoice('Invoice', Icons.receipt_long, Color(0xFF6366F1)),
  giftCard('Gift Card', Icons.card_giftcard, Color(0xFF6366F1)),
  // Event tickets. ITS OWN TYPE rather than `unknown`, so a buyer's history
  // says what the money was for — "Event Ticket", with the event named in the
  // receipt metadata — instead of an unlabelled debit they have to recognise
  // from the amount.
  eventTicket(
      'Event Ticket', Icons.confirmation_num_outlined, Color(0xFFD946EF)),

  // Business (payroll, sales, expenses, tax, inventory) — receipts the business
  // dashboard generates.
  payroll('Payroll', Icons.groups_outlined, Color(0xFF6366F1)),
  sale('Sale', Icons.point_of_sale_outlined, Color(0xFF10B981)),
  expense('Expense', Icons.account_balance_wallet_outlined, Color(0xFFFB923C)),
  tax('Tax', Icons.receipt_long_outlined, Color(0xFF8B5CF6)),
  purchaseOrder(
      'Purchase Order', Icons.inventory_2_outlined, Color(0xFF0EA5E9)),

  // Investments / savings.
  crypto('Crypto', Icons.currency_bitcoin, Color(0xFFF59E0B)),
  stocks('Stocks', Icons.trending_up, Color(0xFF10B981)),
  insurance('Insurance', Icons.security, Color(0xFF3B82F6)),
  crowdfund('Crowdfund', Icons.volunteer_activism, Color(0xFFF472B6)),
  autosave('AutoSave', Icons.savings, Color(0xFF22C55E)),
  lockFunds('Piggyvault', Icons.lock_clock_outlined, Color(0xFF6366F1)),
  // Escrow had NO constant, so funding a deal fell through to `unknown` — the
  // grey help-outline glyph — and its receipt lost the PDF document every
  // other money movement gets. Mapping it onto `transfer` was rejected
  // deliberately: escrow money is HELD, and calling that a completed transfer
  // is a worse lie than the neutral glyph.
  escrow('Escrow', Icons.handshake_outlined, Color(0xFF7C3AED)),
  // Lazerfunds (code name `uplift`) had the same hole escrow did: its receipts
  // mapped to `unknown`, so a business that just received investment funding
  // got the grey help-outline glyph and NO downloadable PDF — on the one
  // document they would send to an accountant or investor. Own constant rather
  // than reusing crowdfund: money here is investment against equity, not a
  // donation, and the receipt says so.
  lazerfunds('Lazerfunds', Icons.rocket_launch_outlined, Color(0xFF4E03D0)),
  groupFunds('Group Funds', Icons.groups_2_outlined, Color(0xFFA855F7)),
  // A contribution INTO a group pot, as opposed to the group's own money
  // movements. It had no constant, so every contribution payment resolved to
  // `unknown` — the grey help-outline glyph — and lost its PDF receipt: the
  // same hole escrow and lazerfunds each had. Own constant rather than folding
  // it into groupFunds, because paying your share and the group spending the
  // pot are different events and a receipt that cannot tell them apart is the
  // one a member queries. Same purple family so they still read as one product.
  groupContribution('Contribution', Icons.savings_outlined, Color(0xFFA855F7)),
  exchange('Exchange', Icons.currency_exchange, Color(0xFFFB923C)),
  // Lazerspray had the same hole escrow, lazerfunds and groupContribution each
  // had: nothing mapped `sprayme-service`, so every wallet top-up, spray and
  // gift resolved to `unknown` and showed the grey help-outline glyph — the
  // "?" next to "SprayMe wallet top-up". Celebration glyph because that is
  // literally what the money is for; fuchsia keeps it distinct from escrow's
  // violet and lazerfunds' deep purple while staying in the same family.
  sprayme('Lazerspray', Icons.celebration_outlined, Color(0xFFD946EF)),
  // Converting Lazerpoints to cash — the same hole escrow, lazerfunds,
  // groupContribution and sprayme each had: nothing mapped it, so the one
  // receipt proving a rewards balance became real money would resolve to
  // `unknown`, show the grey help-outline glyph, and lose the downloadable PDF
  // every other money movement gets.
  //
  // Own constant rather than `deposit`: the cash does arrive in the wallet like
  // a deposit, but a receipt that calls it one cannot say what was SPENT to get
  // it — and "how many points did that cost me" is the entire question someone
  // opens this receipt to answer. Amber keeps it in the rewards family the
  // rewards screen already uses.
  lazerpoints('Lazerpoints', Icons.stars_rounded, Color(0xFFF59E0B)),

  // Account-level money flow.
  // A WALLET, NOT A PLUS. `add_circle_outline` is the glyph for an "add"
  // control, so a deposit row read as a button rather than a thing that
  // happened — and the direction pip on the avatar's corner already says
  // money came IN, which is all the plus was carrying. The avatar's job is
  // to say WHAT, and what this is, is money arriving in the wallet.
  deposit('Deposit', Icons.account_balance_wallet_rounded, Color(0xFF10B981)),
  withdrawal('Withdrawal', Icons.remove_circle_outline, Color(0xFFEF4444)),
  refund('Refund', Icons.undo_outlined, Color(0xFF6B7280)),
  reversal('Reversal', Icons.replay_outlined, Color(0xFF6B7280)),
  fee('Fee', Icons.receipt, Color(0xFF9CA3AF)),

  // MONEY WE GAVE THE CUSTOMER — the welcome bonus and the tester allocation.
  //
  // Added because both were resolving to `unknown` and rendering the grey
  // help-outline glyph beside a correctly-titled row, and belonged to no
  // category filter. The title chain was fixed first and this was missed:
  // titling and service-type resolution are separate paths, and only the
  // former had a branch for these categories.
  //
  // One type for both: they are the same kind of money to the customer
  // (restricted, spend-on-platform), the icon and colour should match, and the
  // TITLE already distinguishes them ("Welcome Bonus" vs "Tester Allocation").
  // A gift icon rather than a deposit's plus — it was given, not paid in.
  grant('Bonus', Icons.card_giftcard_rounded, Color(0xFFF59E0B)),

  unknown('Unknown', Icons.help_outline, Color(0xFF9CA3AF));

  final String displayName;
  final IconData icon;
  final Color color;

  const TransactionServiceType(
    this.displayName,
    this.icon,
    this.color,
  );

  static TransactionServiceType fromString(String value) {
    return TransactionServiceType.values.firstWhere(
      (type) => type.name.toLowerCase() == value.toLowerCase(),
      orElse: () => TransactionServiceType.unknown,
    );
  }
}

/// Transaction status enum
enum UnifiedTransactionStatus {
  pending('Pending', Color(0xFFF59E0B)),
  processing('Processing', Color(0xFF3B82F6)),
  completed('Completed', Color(0xFF10B981)),
  failed('Failed', Color(0xFFEF4444)),
  cancelled('Cancelled', Color(0xFF6B7280)),
  // Money returned to the user (failed/reversed transfer whose funds came back).
  // Distinct deep-amber so it never reads as Pending (lighter amber) or Failed
  // (red) — a resolved, non-alarming "you got your money back" state.
  refunded('Refunded', Color(0xFFD97706)),
  expired('Expired', Color(0xFF9CA3AF)),
  // A future-dated transfer that hasn't fired yet — distinct violet so it never
  // reads as Completed/Pending. The scheduler flips it to completed on execution.
  scheduled('Scheduled', Color(0xFF8B5CF6));

  final String displayName;
  final Color color;

  const UnifiedTransactionStatus(
    this.displayName,
    this.color,
  );

  static UnifiedTransactionStatus fromString(String value) {
    return UnifiedTransactionStatus.values.firstWhere(
      (status) => status.name.toLowerCase() == value.toLowerCase(),
      orElse: () => UnifiedTransactionStatus.pending,
    );
  }
}

/// Transaction flow direction
enum TransactionFlow {
  incoming('incoming', 'credit', '+', Color(0xFF10B981)),
  outgoing('outgoing', 'debit', '-', Color(0xFFEF4444)),
  neutral('neutral', 'neutral', '', Color(0xFF6B7280));

  final String name;
  final String type;
  final String prefix;
  final Color color;

  const TransactionFlow(
    this.name,
    this.type,
    this.prefix,
    this.color,
  );
}

/// Transaction list response with pagination support
class TransactionListResponse extends Equatable {
  final List<UnifiedTransaction> transactions;
  final bool hasMore;
  final int currentPage;
  final int totalPages;
  final String? nextCursor;

  /// True when this page was served from the local cache (a possibly stale
  /// subset with no external-transfer merge). Consumers use it to trigger a
  /// background network refresh so the visible list converges to complete
  /// data without a loading flash.
  final bool fromCache;

  const TransactionListResponse({
    required this.transactions,
    required this.hasMore,
    required this.currentPage,
    required this.totalPages,
    this.nextCursor,
    this.fromCache = false,
  });

  @override
  List<Object?> get props =>
      [transactions, hasMore, currentPage, totalPages, nextCursor, fromCache];
}

/// Transaction statistics model
class TransactionStatistics extends Equatable {
  final double totalIncoming;
  final double totalOutgoing;
  final double netBalance;
  final int totalTransactions;
  final Map<TransactionServiceType, int> transactionCountsByService;
  final Map<UnifiedTransactionStatus, int> transactionCountsByStatus;

  const TransactionStatistics({
    required this.totalIncoming,
    required this.totalOutgoing,
    required this.netBalance,
    required this.totalTransactions,
    required this.transactionCountsByService,
    required this.transactionCountsByStatus,
  });

  @override
  List<Object?> get props => [
        totalIncoming,
        totalOutgoing,
        netBalance,
        totalTransactions,
        transactionCountsByService,
        transactionCountsByStatus,
      ];

  @override
  String toString() {
    return 'TransactionStatistics(totalIncoming: $totalIncoming, totalOutgoing: $totalOutgoing, netBalance: $netBalance, totalTransactions: $totalTransactions)';
  }
}

/// Transaction filter options
class TransactionFilters extends Equatable {
  final List<TransactionServiceType>? serviceTypes;
  final List<UnifiedTransactionStatus>? statuses;
  final List<TransactionFlow>? flows;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? minAmount;
  final double? maxAmount;
  final String? searchQuery;
  final String? counterpartyAccount;

  const TransactionFilters({
    this.serviceTypes,
    this.statuses,
    this.flows,
    this.startDate,
    this.endDate,
    this.minAmount,
    this.maxAmount,
    this.searchQuery,
    this.counterpartyAccount,
  });

  bool get hasFilters =>
      serviceTypes != null ||
      statuses != null ||
      flows != null ||
      startDate != null ||
      endDate != null ||
      minAmount != null ||
      maxAmount != null ||
      searchQuery != null ||
      counterpartyAccount != null;

  TransactionFilters copyWith({
    List<TransactionServiceType>? serviceTypes,
    List<UnifiedTransactionStatus>? statuses,
    List<TransactionFlow>? flows,
    DateTime? startDate,
    DateTime? endDate,
    double? minAmount,
    double? maxAmount,
    String? searchQuery,
    String? counterpartyAccount,
  }) {
    return TransactionFilters(
      serviceTypes: serviceTypes ?? this.serviceTypes,
      statuses: statuses ?? this.statuses,
      flows: flows ?? this.flows,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      searchQuery: searchQuery ?? this.searchQuery,
      counterpartyAccount: counterpartyAccount ?? this.counterpartyAccount,
    );
  }

  TransactionFilters clear() {
    return const TransactionFilters();
  }

  @override
  List<Object?> get props => [
        serviceTypes,
        statuses,
        flows,
        startDate,
        endDate,
        minAmount,
        maxAmount,
        searchQuery,
        counterpartyAccount,
      ];
}
