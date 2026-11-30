import 'package:equatable/equatable.dart';

import '../../../generated/crypto.pb.dart'
    show DepositRouting, DepositRoutingPolicy, DepositRoutingPref;

/// What the deposit-routing screen is doing.
enum DepositRoutingStatus { initial, loading, ready, failure }

/// The screen's whole state: the operator's policy, the customer's stored
/// instructions, and their receipts.
///
/// Generated proto types are exposed directly, matching crypto_state.dart
/// (which does the same for PriceAlert and AutoOrder). A hand-rolled mirror of
/// eleven fields would be one more place for the two ends to disagree about
/// which bank an automated payout goes to.
class DepositRoutingState extends Equatable {
  const DepositRoutingState({
    this.status = DepositRoutingStatus.initial,
    this.policy,
    this.defaultPref,
    this.assetPrefs = const [],
    this.routings = const [],
    this.saving = false,
    this.receiptsLimit = receiptsPageSize,
    this.moreReceipts = false,
    this.loadingMoreReceipts = false,
    this.error,
    this.notice,
  });

  /// How many receipts one page shows.
  static const int receiptsPageSize = 20;

  final DepositRoutingStatus status;

  /// The operator's policy. Null until the first load lands.
  final DepositRoutingPolicy? policy;

  /// The `*` instruction — the answer for any asset without one of its own.
  /// Null means the customer has never configured anything, which reads as
  /// "keep everything in my wallet" everywhere.
  final DepositRoutingPref? defaultPref;

  /// Per-asset overrides. The `*` row is NOT in here.
  final List<DepositRoutingPref> assetPrefs;

  /// Past routed deposits, newest first.
  final List<DepositRouting> routings;

  /// How many receipts are currently requested.
  final int receiptsLimit;

  /// Whether the server had more than we asked for.
  ///
  /// COMPUTED FROM THE RAW PAGE, never from the merged list. Deriving it after
  /// a merge is how a list silently stops: the merge can shrink the page
  /// (duplicates dropped) so the count no longer reflects what the server
  /// holds, and "more" flips to false while rows remain. That exact mistake
  /// stopped this app's transaction history at a date and was reported as
  /// missing transactions.
  final bool moreReceipts;

  /// A page fetch is in flight. Separate from [saving] and from [status] so
  /// the existing rows stay on screen — a page-level loading state would tear
  /// the list down and lose the customer's scroll position.
  final bool loadingMoreReceipts;

  /// A save is in flight. Separate from [status] so the list stays on screen
  /// while one row is being written — a page-level loading state would tear
  /// the whole list down and lose the customer's scroll position.
  final bool saving;

  /// Why the last load or save failed, written for the customer.
  final String? error;

  /// A confirmation worth showing once, e.g. after a destination is saved.
  final String? notice;

  /// Whether this customer's deposits would be routed right now. Distinct from
  /// the app's feature flag: the flag decides whether the CONTROL is offered,
  /// this decides whether a deposit is actually sold. Absent policy reads as
  /// false — an unanswered question about money is never a yes.
  bool get routingAvailable => policy?.routingAvailable ?? false;

  /// Whether a typed account number may be used as a destination at all.
  bool get allowsTypedAccount => policy?.allowUnlinkedNuban ?? false;

  /// The destination every unconfigured asset currently resolves to.
  bool get defaultIsBank => defaultPref?.mode == 'bank';

  /// Whether the default sells into the Lazervault wallet.
  bool get defaultIsWallet => defaultPref?.mode == 'wallet';

  /// Remaining daily allowance in minor units, or null when uncapped.
  int? get dailyRemainingMinor {
    final p = policy;
    if (p == null || p.dailyCapMinor.toInt() <= 0) return null;
    final left = p.dailyCapMinor.toInt() - p.routedTodayMinor.toInt();
    return left < 0 ? 0 : left;
  }

  DepositRoutingState copyWith({
    DepositRoutingStatus? status,
    DepositRoutingPolicy? policy,
    DepositRoutingPref? defaultPref,
    bool clearDefaultPref = false,
    List<DepositRoutingPref>? assetPrefs,
    List<DepositRouting>? routings,
    bool? saving,
    int? receiptsLimit,
    bool? moreReceipts,
    bool? loadingMoreReceipts,
    String? error,
    String? notice,
  }) {
    return DepositRoutingState(
      status: status ?? this.status,
      policy: policy ?? this.policy,
      // An explicit clear is needed because `null` cannot be told from
      // "unchanged" in a copyWith — and removing the default instruction is
      // exactly the case where the difference matters.
      defaultPref: clearDefaultPref ? null : (defaultPref ?? this.defaultPref),
      assetPrefs: assetPrefs ?? this.assetPrefs,
      routings: routings ?? this.routings,
      saving: saving ?? this.saving,
      receiptsLimit: receiptsLimit ?? this.receiptsLimit,
      moreReceipts: moreReceipts ?? this.moreReceipts,
      loadingMoreReceipts: loadingMoreReceipts ?? this.loadingMoreReceipts,
      // error and notice are NOT carried forward: both describe the last
      // action, and a stale one shown against a new action is a lie.
      error: error,
      notice: notice,
    );
  }

  @override
  List<Object?> get props => [
        status,
        policy,
        defaultPref,
        assetPrefs,
        routings,
        saving,
        receiptsLimit,
        moreReceipts,
        loadingMoreReceipts,
        error,
        notice,
      ];
}
