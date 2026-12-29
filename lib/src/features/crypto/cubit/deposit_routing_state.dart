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
    this.savingCurrency,
    this.receiptsLimit = receiptsPageSize,
    this.moreReceipts = false,
    this.loadingMoreReceipts = false,
    this.availableCoins = const [],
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

  /// The coins the customer can RECEIVE, lowercased — the supported-asset
  /// catalogue. Drives the per-coin picker so a customer can single out any
  /// coin even under a non-enumerable policy ('all'/'stablecoins'), where the
  /// policy names no specific assets. Empty when the lookup has not run or
  /// failed, which falls back to the deposit-sheet path.
  final List<String> availableCoins;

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

  /// The coin currently being written ('*' for the every-coin default), so the
  /// loader lands on the card the customer actually tapped rather than greying
  /// out the whole screen. Null when nothing is saving.
  final String? savingCurrency;

  /// Whether the card for [currency] is the one being written right now.
  bool savingFor(String currency) => saving && savingCurrency == currency;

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

  /// The coins the operator's policy will actually sell, lowercased, or EMPTY
  /// when every coin is eligible.
  ///
  /// This is what makes the difference between the '*' control's label and the
  /// truth. With the shipped policy (asset_mode=selected,
  /// selected_assets=usdt,usdc) a customer who sets "All coins → sell to my
  /// bank" is told their BTC will be sold and it will not be.
  List<String> get routableAssets {
    final p = policy;
    if (p == null) return const [];
    switch (p.assetMode) {
      case 'all':
        return const []; // every coin; nothing to enumerate
      case 'selected':
        return p.selectedAssets.map((a) => a.toLowerCase()).toList();
      default:
        // 'stablecoins' (or anything newer): only the SERVER knows which
        // coins qualify, so the app says so in words rather than inventing a
        // list. See scopeSentence.
        return const [];
    }
  }

  /// Whether the operator's policy would currently sell this coin.
  ///
  /// TRUE when the policy is not enumerable ('all', and 'stablecoins' which
  /// only the server can evaluate): claiming a coin is excluded when we cannot
  /// tell would be the same over-promise in reverse, and the server refuses
  /// anything it will not sell anyway.
  bool routableAssetsCover(String currency) {
    final p = policy;
    if (p == null) return true;
    if (p.assetMode != 'selected') return true;
    return routableAssets.contains(currency.trim().toLowerCase());
  }

  /// One sentence naming exactly what an instruction covers.
  ///
  /// Empty when there is nothing useful to say. Never guesses: an unrecognised
  /// asset mode produces no claim at all rather than a wrong one.
  String get scopeSentence {
    final p = policy;
    if (p == null) return '';
    switch (p.assetMode) {
      case 'all':
        return 'This applies to every coin you receive.';
      case 'stablecoins':
        return 'This applies to stablecoins only. Other coins stay as crypto.';
      case 'selected':
        final a = routableAssets.map((c) => c.toUpperCase()).toList();
        if (a.isEmpty) {
          return 'No coins are set up for automatic selling yet, so nothing '
              'will be sold until that changes.';
        }
        if (a.length == 1) {
          return 'This applies to ${a.first} only. Other coins stay as crypto.';
        }
        return 'This applies to ${a.sublist(0, a.length - 1).join(', ')} and '
            '${a.last} only. Other coins stay as crypto.';
      default:
        return '';
    }
  }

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
    String? savingCurrency,
    bool clearSavingCurrency = false,
    int? receiptsLimit,
    bool? moreReceipts,
    bool? loadingMoreReceipts,
    List<String>? availableCoins,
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
      savingCurrency:
          clearSavingCurrency ? null : (savingCurrency ?? this.savingCurrency),
      receiptsLimit: receiptsLimit ?? this.receiptsLimit,
      moreReceipts: moreReceipts ?? this.moreReceipts,
      loadingMoreReceipts: loadingMoreReceipts ?? this.loadingMoreReceipts,
      availableCoins: availableCoins ?? this.availableCoins,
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
        savingCurrency,
        receiptsLimit,
        moreReceipts,
        loadingMoreReceipts,
        availableCoins,
        error,
        notice,
      ];
}
