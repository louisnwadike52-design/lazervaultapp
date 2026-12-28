import 'package:grpc/grpc.dart';
import 'package:lazervault/core/utils/grpc_error_handler.dart';
import 'dart:convert';
import 'package:lazervault/src/features/transaction_history/utils/self_transfer_title.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lazervault/core/services/active_account_snapshot.dart';

import 'package:lazervault/src/features/transaction_history/data/repository/external_transfer_merge.dart';
import 'package:lazervault/src/features/transaction_history/data/repository/transaction_lookup.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lazervault/src/core/grpc/accounts_grpc_client.dart';
import 'package:lazervault/src/generated/accounts.pb.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/core/types/transaction_service_mapping.dart';
import 'package:lazervault/core/types/services.dart';
import 'package:lazervault/core/services/account_manager.dart';
import 'package:lazervault/core/services/locale_manager.dart';
import 'package:lazervault/core/utilities/banks_data.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/src/features/funds/data/datasources/payments_transfer_data_source.dart';
import 'package:lazervault/src/features/transaction_history/data/datasources/transaction_history_cache_datasource.dart';
import 'package:lazervault/src/features/transaction_history/data/repository/transaction_classifier.dart'
    as classifier;
import 'package:lazervault/src/features/transaction_history/data/repository/crypto_row_presentation.dart'
    as crypto;
import 'package:lazervault/src/features/transaction_history/domain/repository/transaction_history_repository.dart';
import 'package:lazervault/src/features/crypto/domain/repositories/crypto_repository.dart';
import 'package:lazervault/src/features/crypto/domain/entities/crypto_entity.dart';
// The ONE mapping from the crypto-service status vocabulary to the crypto UI
// state (crypto_transaction_models.dart documents itself as the single source
// of truth every crypto surface must call). The unified feed reuses it so its
// crypto rows cannot drift from the crypto history tab.
import 'package:lazervault/src/features/crypto/presentation/models/crypto_transaction_models.dart';
import '../../../../../core/utils/brand_bank.dart';
import 'package:lazervault/core/utilities/bank_logo_manifest.dart';

/// gRPC-based Transaction History Repository
/// Uses gRPC for communication with the accounts microservice
///
/// Architecture Notes:
/// - Transaction history is now integrated into the accounts microservice
/// - Uses account_id from AccountManager and locale from LocaleManager
/// - Both active account and active locale are sent to filter results
/// - Service name filtering allows for service-specific views
/// Turn a failed history read into something a customer can act on.
///
/// WHAT WAS ON SCREEN BEFORE THIS. Tapping a deposit push on a cold start put
/// the raw gRPC envelope on the Deposit page — the status code, the trailers,
/// the Cloudflare `cf-ray` and a base64 NEL report URL — under the heading
/// "Something went wrong". Fifteen lines of infrastructure, none of it
/// actionable, in place of the one sentence that is: your session expired,
/// sign in again.
///
/// GrpcErrorHandler already had that sentence and every other code's. This
/// repository simply never used it and interpolated the exception instead.
String _readable(String what, Object e) {
  if (e is GrpcError) {
    // The handler keeps the server's own words where the server writes for
    // customers, and substitutes plain copy for infrastructure failures.
    return GrpcErrorHandler.userFriendlyMessage(e);
  }
  // Not a gRPC failure — a decode, a cache read. Name the thing that failed
  // without pasting the object's toString into the UI.
  return "We couldn't load $what just now. Pull down to try again.";
}

class TransactionHistoryRepositoryGrpc implements TransactionHistoryRepository {
  final AccountsGrpcClient grpcClient;
  final TransactionHistoryCacheDataSource cacheDataSource;
  final AccountManager accountManager;
  final LocaleManager localeManager;
  final FlutterSecureStorage storage;

  // Cache TTL - 5 minutes
  static const _cacheTTL = Duration(minutes: 5);

  /// Composite cache key that scopes the local transaction cache per
  /// (user, account). The cache table keys on user_id; without the account
  /// dimension, selecting the Family & Friends card would surface the
  /// personal account's cached rows (and vice-versa). The real user id never
  /// contains "::", so this stays collision-free.
  String _accountScopedKey(String userId, String accountId) =>
      '$userId::$accountId';

  /// The crypto-service swap reference (`CRYPTO-<uuid>`) carried on a unified-feed
  /// crypto row, or null when the row is not a joinable crypto row.
  ///
  /// This is the SAME identifier GetCryptoTransactions returns as its
  /// `reference`, so it is the join key between the two lists. Where it lives on
  /// the feed row differs by flow, and getting this wrong makes the whole
  /// enrichment a silent no-op (which it was, keyed on transactionReference
  /// alone):
  ///  - A BUY is a captured fiat hold. Its ledger reference is the internal
  ///    `HOLD-CRYPTO-…`/`IDEM-…` key, which `quotableReference` deliberately
  ///    strips, so `transactionReference` is NULL. The swap reference is instead
  ///    stamped in the capture metadata as `order_reference` (crypto-service
  ///    swap_capture_metadata.go) — the only place a buy carries it.
  ///  - A CONVERT is recorded explicitly with `Reference = CRYPTO-…`, so it
  ///    arrives as a quotable `transactionReference`.
  /// Prefer `order_reference`, fall back to `transactionReference`.
  /// A crypto BUY row that was the auto-buy TOP-UP funding a send. It is hidden
  /// from the transaction feeds: a send-with-auto-buy is ONE action to the
  /// customer (the send), and the send's own receipt carries the held + bought
  /// breakdown. Showing the top-up buy as its own row made one action look like
  /// two. The backend flags the top-up's ledger row with funds_send:"true"
  /// (crypto-service swap_capture_metadata.go).
  bool _isSendTopupBuy(UnifiedTransaction t) =>
      t.serviceType == TransactionServiceType.crypto &&
      // Only hide a COMPLETED top-up (cleanly folded into the send). A pending,
      // failed or refunded top-up stays visible so the customer always sees
      // what happened to the naira when a send did not complete cleanly.
      t.status == UnifiedTransactionStatus.completed &&
      (t.metadata?['funds_send']?.toString().toLowerCase() == 'true');

  String? _cryptoOrderRef(UnifiedTransaction t) {
    if (t.serviceType != TransactionServiceType.crypto) return null;
    final orderRef = (t.metadata?['order_reference'] as String?)?.trim();
    if (orderRef != null && orderRef.isNotEmpty) return orderRef;
    final txRef = (t.transactionReference ?? '').trim();
    return txRef.isEmpty ? null : txRef;
  }

  /// The feed status that shows the SAME badge the crypto history tab shows for
  /// a given crypto-service status string. Routed through
  /// [mapBackendCryptoTxStatus] (the crypto UI's single source of truth) so the
  /// two lists can never disagree:
  ///  - pending/processing/swap_pending/… render as "Processing" there → so
  ///    [UnifiedTransactionStatus.processing] here;
  ///  - under-review and verifying are also non-terminal and in-flight, so they
  ///    read as "Processing" in the feed rather than a misleading "Completed";
  ///  - reversed/refund_pending correctly become "Refunded", never the
  ///    "Pending" that a name-based lookup would have defaulted them to.
  UnifiedTransactionStatus _unifiedFromCryptoStatus(String raw) {
    switch (mapBackendCryptoTxStatus(raw)) {
      case CryptoTransactionStatus.completed:
        return UnifiedTransactionStatus.completed;
      case CryptoTransactionStatus.pending:
      case CryptoTransactionStatus.manualReview:
      case CryptoTransactionStatus.verifying:
        return UnifiedTransactionStatus.processing;
      case CryptoTransactionStatus.failed:
        return UnifiedTransactionStatus.failed;
      case CryptoTransactionStatus.refunded:
        return UnifiedTransactionStatus.refunded;
    }
  }

  /// Make the unified feed's crypto rows show the SAME status as the crypto
  /// history tab. Both now read from GetCryptoTransactions, which carries the
  /// DELIVERY-aware status: a BUY is "processing" until the coin is delivered
  /// (master->sub), not merely when the swap executed. The unified feed is built
  /// from the fiat ledger, whose row is "completed" the instant the fiat is
  /// captured — so the two lists disagreed for the delivery window ("Completed"
  /// here vs "Processing" there). Match by the swap reference (see
  /// [_cryptoOrderRef]) and override the ledger status with the crypto-service
  /// one, so both move to processing and then completed together.
  ///
  /// FAIL-OPEN and conditional: skips the crypto call entirely when the page
  /// has no joinable crypto rows, and any error leaves the ledger status
  /// untouched — the list is never broken or blocked by this enrichment. Older
  /// crypto rows (past the crypto history page) simply keep their ledger status,
  /// which for a long-settled buy is correctly "completed".
  Future<List<UnifiedTransaction>> _applyCryptoDeliveryStatus(
      List<UnifiedTransaction> txns) async {
    final hasCrypto = txns.any((t) => _cryptoOrderRef(t) != null);
    if (!hasCrypto) return txns;
    try {
      // Bounded: the main feed must never be held hostage by a slow crypto
      // service. A timeout (or any error) throws into the catch below, which
      // returns the ledger statuses untouched — the list still renders.
      final List<CryptoTransaction> cryptoTxns =
          await serviceLocator<CryptoRepository>()
              .getTransactions(limit: 100)
              .timeout(const Duration(seconds: 5));
      if (cryptoTxns.isEmpty) return txns;
      final statusByRef = <String, String>{};
      for (final c in cryptoTxns) {
        final ref = c.reference.trim();
        if (ref.isNotEmpty) statusByRef[ref] = c.status;
      }
      return txns.map((t) {
        final ref = _cryptoOrderRef(t);
        if (ref == null) return t;
        final cryptoStatus = statusByRef[ref];
        if (cryptoStatus == null) return t;
        final mapped = _unifiedFromCryptoStatus(cryptoStatus);
        if (mapped == t.status) return t;
        return t.copyWith(status: mapped);
      }).toList();
    } catch (_) {
      return txns;
    }
  }

  /// The account these transactions belong to, RESOLVED rather than demanded.
  ///
  /// THIS IS WHY A DEPOSIT PUSH OPENED AN ERROR PAGE.
  ///
  /// `AccountManager` keeps the active account in memory only — its own doc
  /// says the account "must be re-selected by the user after each app
  /// launch", and it is the dashboard carousel that selects it. A
  /// notification deep link goes STRAIGHT to a history screen without
  /// passing the dashboard, so on a cold start nothing had ever selected an
  /// account and this read null. The old code threw `No active account
  /// selected`, which the catch in each caller re-wrapped into "We couldn't
  /// load transactions just now. Pull down to try again." — a sentence that
  /// blames the network for a screen that never asked it anything, and that
  /// pulling down could never fix. Opening the same tab from the dashboard
  /// worked, which is why it read as an authentication fault rather than an
  /// ordering one.
  ///
  /// `ensureActiveAccountSnapshot` is the house answer to exactly this: it
  /// reads the loaded summaries and FETCHES them when none are loaded,
  /// falling back to the first wallet. Its own doc records the same bug on a
  /// funding sheet — the same sheet reached directly could not resolve an
  /// account while the one reached via the dashboard could.
  ///
  /// The resolved id is written back to `AccountManager` so everything else
  /// on the screen — the header, a tapped receipt, a pull-to-refresh —
  /// agrees with the list being shown instead of resolving again, later, and
  /// possibly to a different wallet.
  Future<String> _resolveAccountId() async {
    final selected = accountManager.activeAccountId;
    if (selected != null && selected.isNotEmpty) return selected;

    final snapshot = await ensureActiveAccountSnapshot();
    final resolved = snapshot?.id ?? '';
    if (resolved.isEmpty) {
      // Genuinely no accounts — a brand-new profile, or the fetch failed.
      // Still a refusal, but now it is a true one.
      throw Exception('No active account selected');
    }
    accountManager.setActiveAccount(resolved);
    return resolved;
  }

  final IPaymentsTransferDataSource? _paymentsDataSource;

  TransactionHistoryRepositoryGrpc({
    required this.grpcClient,
    required this.accountManager,
    required this.localeManager,
    TransactionHistoryCacheDataSource? cacheDataSource,
    FlutterSecureStorage? storage,
    IPaymentsTransferDataSource? paymentsDataSource,
  })  : cacheDataSource =
            cacheDataSource ?? TransactionHistoryCacheDataSource(),
        storage = storage ?? const FlutterSecureStorage(),
        _paymentsDataSource = paymentsDataSource;

  /// Core-payments data source for merging EXTERNAL transfers (pending/failed
  /// too). Resolved lazily from the service locator when not injected, so DI
  /// registrations don't have to change.
  IPaymentsTransferDataSource? get _payments {
    if (_paymentsDataSource != null) return _paymentsDataSource;
    try {
      return serviceLocator<IPaymentsTransferDataSource>();
    } catch (_) {
      return null;
    }
  }

  /// Merge accounts-service ledger rows with core-payments external transfers,
  /// deduping by base reference + flow (a COMPLETED external transfer is in
  /// BOTH sources). Ledger rows win (richer fields); external fills in the
  /// pending/failed ones the ledger never records. Newest-first.
  List<UnifiedTransaction> _mergeExternalTransfers(
          List<UnifiedTransaction> ledger, List<UnifiedTransaction> external) =>
      mergeExternalTransfers(ledger, external);

  /// Page one of the local SQLite cache for the active (user, account), as
  /// the same stale-subset response [fetchAllTransactions] serves on a hit —
  /// or null on a miss, an empty cache, a filter the cache cannot answer, or
  /// any cache error. Reading it never touches the network.
  Future<TransactionListResponse?> _cachedPageOne({
    required String scopedKey,
    required int limit,
    TransactionFilters? filters,
  }) async {
    // A search query is applied locally afterwards; filters the cache cannot
    // answer (dates, amounts, counterparty) bypass it.
    if (_shouldBypassCache(filters)) return null;
    try {
      final cached = await cacheDataSource.getCachedTransactions(
        userId: scopedKey,
        limit: limit,
      );
      if (cached.isEmpty) return null;
      // Apply local search filter to cached results
      var cachedResults = cached;
      if (filters?.searchQuery?.isNotEmpty == true) {
        final query = filters!.searchQuery!.toLowerCase();
        cachedResults = cached
            .where((tx) =>
                tx.title.toLowerCase().contains(query) ||
                tx.description?.toLowerCase().contains(query) == true ||
                tx.counterpartyName?.toLowerCase().contains(query) == true ||
                tx.transactionReference?.toLowerCase().contains(query) ==
                    true ||
                tx.formattedAmount.toLowerCase().contains(query))
            .toList();
      }
      return TransactionListResponse(
        transactions: cachedResults,
        hasMore: false,
        currentPage: 1,
        totalPages: 1,
        nextCursor: null,
        // Stale subset (no external-transfer merge, capped hasMore) —
        // the cubit follows up with a background network refresh.
        fromCache: true,
      );
    } catch (e) {
      // Cache miss or error, continue to network
      return null;
    }
  }

  @override
  Future<TransactionListResponse?> peekCachedAllTransactions({
    int limit = 20,
    TransactionFilters? filters,
  }) async {
    final accountId = accountManager.activeAccountId;
    if (accountId == null) return null;
    final userId = await storage.read(key: 'user_id');
    if (userId == null) return null;
    return _cachedPageOne(
      scopedKey: _accountScopedKey(userId, accountId),
      limit: limit,
      filters: filters,
    );
  }

  @override
  Future<TransactionListResponse> fetchAllTransactions({
    int page = 1,
    int limit = 20,
    String? cursor,
    TransactionFilters? filters,
  }) async {
    try {
      final accountId = await _resolveAccountId();

      // Try cache first (but skip if search query is present — apply locally after).
      // Cache is scoped per (user, account) so selecting the Family & Friends
      // card doesn't surface the personal account's cached transactions, and
      // vice-versa. The cache table keys on user_id, so we pass a composite key.
      // Try cache first (but skip if search query is present — apply locally after).
      // Cache is scoped per (user, account) so selecting the Family & Friends
      // card doesn't surface the personal account's cached transactions, and
      // vice-versa. The cache table keys on user_id, so we pass a composite key.
      final userId = await storage.read(key: 'user_id');
      final scopedKey =
          userId != null ? _accountScopedKey(userId, accountId) : null;
      if (page == 1 && scopedKey != null) {
        final cached = await _cachedPageOne(
            scopedKey: scopedKey, limit: limit, filters: filters);
        if (cached != null) return cached;
      }

      // Map filters to accounts-service parameters
      String? typeFilter;
      if (filters?.flows?.isNotEmpty == true) {
        typeFilter = filters!.flows!.first == TransactionFlow.incoming
            ? 'credit'
            : 'debit';
      }

      // The service-type filter reaches the backend as EITHER a category or a
      // service name. Resolve both up front, because whether either resolved
      // decides if the filter can be enforced server-side at all — see the
      // local fallback after the response.
      final hasServiceFilter = filters?.serviceTypes?.isNotEmpty == true;
      final categoryFilter = hasServiceFilter
          ? _mapServiceTypeToCategory(filters!.serviceTypes!.first)
          : null;
      final serviceNameFilter = hasServiceFilter
          ? _mapServiceTypeToServiceName(filters!.serviceTypes!.first)
          : null;

      // Fetch from gRPC server
      final response = await grpcClient.getTransactionHistory(
        accountId: accountId,
        locale: localeManager.currentLocale,
        type: typeFilter,
        category: categoryFilter,
        status: filters?.statuses?.isNotEmpty == true
            ? _mapStatusToString(filters!.statuses!.first)
            : null,
        serviceName: serviceNameFilter,
        counterpartyAccount: filters?.counterpartyAccount,
        startDate: filters?.startDate,
        endDate: filters?.endDate,
        limit: limit,
        offset: (page - 1) * limit,
      );

      // Convert proto transactions to unified transactions
      // Resolved ONCE for the page, awaiting the summaries if they have not
      // loaded — that wait is precisely the window in which the old sync
      // lookup silently answered "NGN".
      final pageCurrency = (await ensureActiveAccountSnapshot())?.currency;
      var transactions = response.transactions
          .map((t) => _convertFromProto(t, fallbackCurrency: pageCurrency))
          .where((t) => !_isSendTopupBuy(t))
          .toList();

      // ENFORCE THE SERVICE FILTER LOCALLY when neither a category nor a
      // service name could be derived for the selected type.
      //
      // The Category sheet renders a chip for EVERY TransactionServiceType, but
      // 23 of the 41 (escrow, lazerfunds, group funds, contributions, split
      // bill, PayID, payroll, exchange, fee, …) map to neither filter, so the
      // request went out unfiltered and the backend returned everything. The
      // chip looked selected and the list did not change — worse than an empty
      // result, because nothing tells the user the filter did not apply.
      //
      // Every row already carries a resolved `serviceType`, so filtering here
      // is exact. Pages can come back thinner than `limit` (the offset still
      // walks the unfiltered set); a short page of correct rows beats a full
      // page of wrong ones, and paging still advances normally.
      if (hasServiceFilter &&
          categoryFilter == null &&
          serviceNameFilter == null) {
        final wanted = filters!.serviceTypes!.toSet();
        transactions = transactions
            .where((tx) => wanted.contains(tx.serviceType))
            .toList();
      }

      // MERGE core-payments EXTERNAL transfers (pending / processing / failed /
      // reversed too). A failed or still-pending external transfer never reaches
      // the accounts-service ledger (only a hold CAPTURE writes a ledger row),
      // so without this it silently never appears in history. Merge on page 1 of
      // an UNFILTERED view (the "all recent" list the dashboard + send-funds
      // history use); dedupe by reference so a COMPLETED external transfer
      // (present in BOTH sources) isn't double-listed.
      final statusFilters =
          filters?.statuses ?? const <UnifiedTransactionStatus>[];
      final serviceFilters =
          filters?.serviceTypes ?? const <TransactionServiceType>[];
      final hasCounterparty =
          (filters?.counterpartyAccount?.isNotEmpty) ?? false;
      final unfiltered = statusFilters.isEmpty &&
          serviceFilters.isEmpty &&
          !hasCounterparty &&
          filters?.startDate == null &&
          filters?.endDate == null;

      // The external supplement matters not only to the unfiltered "all recent"
      // view but also when the user explicitly filters by a status the ledger
      // can NEVER hold for an external transfer (pending/processing/failed/
      // refunded/cancelled/expired — only a CAPTURE writes a ledger row) or by
      // the Transfers service. Without this, filtering "Failed" drops the exact
      // failed transfers the user is trying to see. We fetch the whole external
      // list and post-filter it locally to match the active filters. Skipped
      // when filtering by a specific counterparty account (the external source
      // isn't keyed that way).
      const externalOnlyStatuses = {
        UnifiedTransactionStatus.pending,
        UnifiedTransactionStatus.processing,
        UnifiedTransactionStatus.failed,
        UnifiedTransactionStatus.refunded, // provider 'reversed' maps here
        UnifiedTransactionStatus.cancelled,
        UnifiedTransactionStatus.expired,
      };
      final wantsExternalStatus =
          statusFilters.any(externalOnlyStatuses.contains);
      final wantsTransferService =
          serviceFilters.contains(TransactionServiceType.transfer);
      final mergeRelevant =
          unfiltered || wantsExternalStatus || wantsTransferService;

      // MERGED ON EVERY PAGE, SCOPED TO THAT PAGE'S DATES — not once on page 1.
      //
      // It used to run only on page 1 with a flat newest-200 window, and the
      // EXTERNAL filter is applied after the fetch, so most of that budget went
      // on internal transfers the ledger already carries. The result: a
      // customer's older failed, pending and refunded transfers were
      // unreachable however far they scrolled, because nothing ever asked for
      // them. Measured on the reported account: 23 failed, 9 refunded and 2
      // processing rows exist ONLY in core-payments, spread from August to
      // November, while the window reached back three weeks.
      //
      // The window is the date span of the ledger rows just returned, so the
      // supplement arrives alongside the rows it belongs beside:
      //   * page 1 leaves endDate OPEN, or a transfer newer than the newest
      //     ledger row — a pending one, which writes no ledger row at all —
      //     would fall outside every page's window and never appear;
      //   * the LAST page leaves startDate OPEN, sweeping anything older than
      //     the ledger itself reaches.
      // Boundary rows can land in two windows; the cubit de-duplicates by id
      // when it appends, and _mergeExternalTransfers de-duplicates by
      // reference within the page, so neither produces a double row.
      final pageDates = transactions.map((t) => t.createdAt).toList()..sort();
      final hasLedgerRows = pageDates.isNotEmpty;
      final moreLedgerPages = page * limit < response.total;
      if (mergeRelevant && !hasCounterparty && hasLedgerRows) {
        try {
          var external = await _payments?.getExternalTransferHistory(
                accountId: accountId,
                limit: 200,
                // Open below on the last page; open above on the first.
                startDate: moreLedgerPages ? pageDates.first : null,
                endDate: page == 1 ? null : pageDates.last,
              ) ??
              const <UnifiedTransaction>[];
          // Post-filter the external rows to match the active status/service/
          // date filters (the backend filter only ran against ledger rows).
          if (statusFilters.isNotEmpty) {
            external = external
                .where((tx) => statusFilters.contains(tx.status))
                .toList();
          }
          if (serviceFilters.isNotEmpty) {
            external = external
                .where((tx) => serviceFilters.contains(tx.serviceType))
                .toList();
          }
          if (filters?.startDate != null) {
            external = external
                .where((tx) => !tx.createdAt.isBefore(filters!.startDate!))
                .toList();
          }
          if (filters?.endDate != null) {
            external = external
                .where((tx) => !tx.createdAt.isAfter(filters!.endDate!))
                .toList();
          }
          if (external.isNotEmpty) {
            transactions = _mergeExternalTransfers(transactions, external);
          }
        } catch (_) {
          // best-effort — never fail history because of the supplement
        }
      }

      // A ROW IN ANOTHER CURRENCY CANNOT BELONG TO THIS ACCOUNT.
      //
      // The ledger query is scoped by account_id AND locale, but the external
      // -transfer supplement merged just above is scoped by account_id alone —
      // core-payments has no locale column to filter on. So a currency the
      // active account does not hold could still reach the list through that
      // one path, which is how Naira transfers appeared under a dollar
      // account alongside a $0.00 balance.
      //
      // Dropping them is right rather than merely tidy: the amount, the
      // symbol and the running totals above the list are all read as the
      // active account's money. A row in another currency is not a different
      // row, it is a wrong number.
      //
      // Only when the account's currency is actually known — never filter on
      // a guess, or a slow summary load would blank a correct list.
      if (pageCurrency != null && pageCurrency.isNotEmpty) {
        transactions = transactions
            .where((tx) => tx.currency.isEmpty || tx.currency == pageCurrency)
            .toList();
      }

      // Apply local search filter if set
      if (filters?.searchQuery?.isNotEmpty == true) {
        final query = filters!.searchQuery!.toLowerCase();
        transactions = transactions
            .where((tx) =>
                tx.title.toLowerCase().contains(query) ||
                tx.description?.toLowerCase().contains(query) == true ||
                tx.counterpartyName?.toLowerCase().contains(query) == true ||
                tx.transactionReference?.toLowerCase().contains(query) ==
                    true ||
                tx.formattedAmount.toLowerCase().contains(query))
            .toList();
      }

      // Cache the results (scoped per account — see scopedKey above)
      if (page == 1 && transactions.isNotEmpty && scopedKey != null) {
        try {
          await cacheDataSource.cacheTransactions(
            scopedKey,
            transactions,
            _cacheTTL,
          );
        } catch (e) {
          // Cache failure is not critical
        }
      }

      // HOW MANY ROWS THE SERVER STILL HOLDS — not how long this list ended up.
      //
      // This read `transactions.length == limit`, and by this point
      // `transactions` is nothing like the server's page: on page 1 the block
      // above merges in up to 200 external transfers from core-payments, and
      // three local filters (service, currency, search) can drop rows from any
      // page. So for any customer with external transfers the merged page 1
      // came back ~200 long, `200 == 20` was false, and hasMore was FALSE ON
      // THE FIRST PAGE.
      //
      // That kills the feature outright rather than degrading it: _onScroll
      // requires state.hasMore, loadMoreTransactions() returns early without
      // it, and itemCount adds the LoadMoreFooter only when it is true — so
      // there was no scroll trigger AND no button. Reported 2026-11-26 as
      // history stopping in early November for a customer with 567 ledger rows
      // going back to August; 310 core-payments rows were what made his page
      // one oversized.
      //
      // `total` is the server's own count for this filtered query (it already
      // feeds totalPages below), so compare against what we have ASKED for.
      // The fallback is the RAW page length — response.transactions, before the
      // merge and the local filters — for a server that reports no total.
      final requested = page * limit;
      final hasMore = response.total > 0
          ? requested < response.total
          : response.transactions.length == limit;
      final totalPages = (response.total / limit).ceil();

      return TransactionListResponse(
        transactions: await _applyCryptoDeliveryStatus(transactions),
        hasMore: hasMore,
        currentPage: page,
        totalPages: totalPages,
        nextCursor: null,
      );
    } catch (e) {
      throw Exception(_readable('transaction history', e));
    }
  }

  @override
  Future<TransactionListResponse> fetchServiceTransactions(
    TransactionServiceType serviceType, {
    int page = 1,
    int limit = 20,
    String? cursor,
    TransactionFilters? filters,
  }) async {
    try {
      final accountId = await _resolveAccountId();

      // Try cache first for page 1 — scoped per (user, account) so the
      // service-filtered list also respects the selected account card.
      final userId = await storage.read(key: 'user_id');
      final scopedKey =
          userId != null ? _accountScopedKey(userId, accountId) : null;
      if (page == 1 && scopedKey != null) {
        try {
          final cached = await cacheDataSource.getCachedTransactions(
            userId: scopedKey,
            serviceType: serviceType,
            limit: limit,
          );

          if (cached.isNotEmpty) {
            return TransactionListResponse(
              transactions: cached,
              hasMore: false,
              currentPage: page,
              totalPages: 1,
              nextCursor: null,
              // Stale subset — cubit follows up with a background refresh.
              fromCache: true,
            );
          }
        } catch (e) {
          // Cache miss, continue to network
        }
      }

      final response = await grpcClient.getTransactionHistory(
        accountId: accountId,
        locale: localeManager.currentLocale,
        serviceName: _mapServiceTypeToServiceName(serviceType),
        status: filters?.statuses?.isNotEmpty == true
            ? _mapStatusToString(filters!.statuses!.first)
            : null,
        startDate: filters?.startDate,
        endDate: filters?.endDate,
        limit: limit,
        offset: (page - 1) * limit,
      );

      final svcCurrency = (await ensureActiveAccountSnapshot())?.currency;
      final transactions = response.transactions
          .map((t) => _convertFromProto(t, fallbackCurrency: svcCurrency))
          .where((t) => !_isSendTopupBuy(t))
          .toList();

      // Legacy invoice platform-fee rows were stamped core-payments-service,
      // so the backend returns them for the Transfers view. They are fees into
      // the revenue ledger, not transfers — never show them there. (New rows
      // are stamped invoice-service and don't hit this filter.)
      if (serviceType == TransactionServiceType.transfer) {
        transactions
            .removeWhere((tx) => tx.serviceType == TransactionServiceType.fee);
      }

      // Cache if first page (scoped per account — see scopedKey above)
      if (page == 1 && transactions.isNotEmpty && scopedKey != null) {
        try {
          await cacheDataSource.cacheTransactions(
            scopedKey,
            transactions,
            _cacheTTL,
          );
        } catch (e) {
          // Cache failure is not critical
        }
      }

      // Same rule as fetchAllTransactions: paging is about what the SERVER
      // still holds. Nothing filters locally on this path today, so the old
      // length check happened to be right — which is exactly why it should not
      // be left as a length check. One added filter here and this page would
      // have terminated the list the same way.
      final requested = page * limit;
      final hasMore = response.total > 0
          ? requested < response.total
          : response.transactions.length == limit;
      final totalPages = (response.total / limit).ceil();

      return TransactionListResponse(
        transactions: await _applyCryptoDeliveryStatus(transactions),
        hasMore: hasMore,
        currentPage: page,
        totalPages: totalPages,
        nextCursor: null,
      );
    } catch (e) {
      throw Exception(_readable('transactions', e));
    }
  }

  /// How many pages of history a by-id lookup walks before giving up, and how
  /// wide each page is.
  ///
  /// A notification is about a RECENT event, and a receipt being polled sits at
  /// the top of the list, so page one answers nearly every call. The walk
  /// exists for the case where a handful of transactions landed after the one
  /// the user tapped — not to search the whole ledger, which would turn one
  /// receipt refresh into an unbounded fan of gRPC calls.
  static const _lookupMaxPages = 3;
  static const _lookupPageSize = 50;

  /// Fetches one transaction by any identifier that names it.
  ///
  /// NETWORK FIRST, with the local cache only as the offline fallback. The sole
  /// consumer is a REFRESH — the receipt screen's open, its pull-to-refresh and
  /// its pending-status poll all land here — and a refresh answered out of a
  /// five-minute cache is not a refresh. Reading the cache first is what made a
  /// pending transfer's receipt poll every few seconds and never once change
  /// status.
  ///
  /// [id] may be a ledger row id, a raw reference, a business reference, or the
  /// `-CR` credit leg of either: `findTransaction` compares normalised forms,
  /// so a deep link from any publisher resolves. Returns null when nothing in
  /// the account's recent history matches — callers must treat that as "could
  /// not reach the record", never as "the record says nothing happened".
  @override
  Future<UnifiedTransaction?> fetchTransactionById(String id) async {
    final needle = id.trim();
    if (needle.isEmpty) return null;

    final accountId = await _resolveAccountId();

    try {
      // Resolved once, awaiting the summaries if they have not loaded — that
      // wait is the window in which a sync lookup silently answers "NGN".
      final pageCurrency = (await ensureActiveAccountSnapshot())?.currency;

      UnifiedTransaction? hit;
      for (var page = 0; page < _lookupMaxPages && hit == null; page++) {
        final response = await grpcClient.getTransactionHistory(
          accountId: accountId,
          locale: localeManager.currentLocale,
          limit: _lookupPageSize,
          offset: page * _lookupPageSize,
        );
        final rows = response.transactions
            .map((t) => _convertFromProto(t, fallbackCurrency: pageCurrency))
            .toList();
        hit = findTransaction(rows, needle);
        // A short page is the end of the ledger — walking further just asks
        // the backend the same question with a bigger offset.
        if (response.transactions.length < _lookupPageSize) break;
      }

      // The external-transfer supplement, for two different reasons.
      //
      // When the ledger had no match: a PENDING or FAILED external transfer
      // never reaches the accounts-service ledger at all (only a hold CAPTURE
      // writes a ledger row), so the record a "transfer failed" push points at
      // exists in core-payments and nowhere else.
      //
      // When the ledger DID match: the payment row is the only side that knows
      // the principal and the payee, and merging it in is what lets the receipt
      // render "Amount sent / Fee / Total paid" instead of one combined figure.
      // Without this the receipt opened from a deep link would disagree with
      // the same receipt opened from history.
      try {
        final external = await _payments?.getExternalTransferHistory(
              accountId: accountId,
              limit: 200,
            ) ??
            const <UnifiedTransaction>[];
        if (external.isNotEmpty) {
          final merged = _mergeExternalTransfers(
            hit == null
                ? const <UnifiedTransaction>[]
                : <UnifiedTransaction>[hit],
            external,
          );
          hit = findTransaction(merged, needle) ?? hit;
        }
      } catch (_) {
        // Best-effort — never fail a lookup because the supplement is down.
      }

      if (hit != null) {
        // Upsert the fresh row so an offline reopen still shows it. Harmless
        // to the list cache: cacheTransactions replaces by id and deletes
        // nothing, and every read here is network-first anyway.
        try {
          final userId = await storage.read(key: 'user_id');
          if (userId != null) {
            await cacheDataSource.cacheTransactions(
              _accountScopedKey(userId, accountId),
              <UnifiedTransaction>[hit],
              _cacheTTL,
            );
          }
        } catch (_) {}
        return hit;
      }

      // Nothing matched a live read. Fall back to the cache before answering
      // null: the row may have aged out of the recent window the walk covers
      // while still sitting in the local cache from when it was opened.
      return await _cachedTransaction(needle);
    } catch (e) {
      // Offline or a transport failure. A cached copy is a better answer than
      // an error, because the caller is refreshing something it is already
      // showing — and when there is no cached copy the original failure is
      // still surfaced rather than silently becoming "not found".
      final cached = await _cachedTransaction(needle);
      if (cached != null) return cached;
      if (e.toString().contains('not found')) return null;
      throw Exception(_readable('this transaction', e));
    }
  }

  /// The locally cached row for [needle], or null. Never throws.
  Future<UnifiedTransaction?> _cachedTransaction(String needle) async {
    try {
      return await cacheDataSource.getCachedTransaction(needle);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<UnifiedTransaction>> searchTransactions(String query) async {
    try {
      final accountId = await _resolveAccountId();

      // Note: The accounts-service doesn't have a search endpoint
      // We fetch all transactions and filter locally
      final response = await grpcClient.getTransactionHistory(
        accountId: accountId,
        locale: localeManager.currentLocale,
        limit: 100, // Fetch a larger set for searching
      );

      final searchCurrency = (await ensureActiveAccountSnapshot())?.currency;
      return response.transactions
          .map((t) => _convertFromProto(t, fallbackCurrency: searchCurrency))
          .where((tx) =>
              tx.description?.toLowerCase().contains(query.toLowerCase()) ==
                  true ||
              tx.transactionReference
                      ?.toLowerCase()
                      .contains(query.toLowerCase()) ==
                  true)
          .toList();
    } catch (e) {
      throw Exception(_readable('search results', e));
    }
  }

  @override
  Future<TransactionStatistics> getStatistics({
    TransactionServiceType? serviceType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final accountId = await _resolveAccountId();

      final response = await grpcClient.getTransactionStatistics(
        accountId: accountId,
        locale: localeManager.currentLocale,
        startDate: startDate,
        endDate: endDate,
      );

      // Convert proto statistics to unified statistics
      final transactionCountsByService = <TransactionServiceType, int>{};
      for (final entry in response.transactionsByService.entries) {
        final serviceType = _mapServiceNameToServiceType(entry.key);
        transactionCountsByService[serviceType] = entry.value.toInt();
      }

      return TransactionStatistics(
        totalIncoming: response.totalCredits,
        totalOutgoing: response.totalDebits,
        netBalance: response.netBalance,
        totalTransactions: response.totalTransactions,
        transactionCountsByService: transactionCountsByService,
        transactionCountsByStatus: {}, // Empty for now, not provided by backend
      );
    } catch (e) {
      throw Exception(_readable('your statistics', e));
    }
  }

  @override
  Future<List<UnifiedTransaction>> fetchTransactionsForExport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final accountId = await _resolveAccountId();

      // Fetch up to 500 transactions for export
      final response = await grpcClient.getTransactionHistory(
        accountId: accountId,
        locale: localeManager.currentLocale,
        startDate: startDate,
        endDate: endDate,
        limit: 500,
        offset: 0,
      );

      final ccy = (await ensureActiveAccountSnapshot())?.currency;
      return response.transactions
          .map((t) => _convertFromProto(t, fallbackCurrency: ccy))
          .toList();
    } catch (e) {
      throw Exception(_readable('transactions to export', e));
    }
  }

  @override
  Future<void> refreshTransactions() async {
    try {
      final accountId = await _resolveAccountId();

      // Clear cache after refresh — only the active account's scoped bucket,
      // so refreshing one account doesn't wipe another account's cache.
      final userId = await storage.read(key: 'user_id');
      if (userId != null) {
        await cacheDataSource.clearUserTransactions(
          _accountScopedKey(userId, accountId),
        );
      }

      // Note: The accounts-service doesn't have a refresh endpoint
      // Fetching fresh transactions will happen on next call
    } catch (e) {
      throw Exception(_readable('transactions', e));
    }
  }

  @override
  Future<void> cacheTransactions(List<UnifiedTransaction> transactions) async {
    final userId = await storage.read(key: 'user_id');
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    await cacheDataSource.cacheTransactions(
      userId,
      transactions,
      _cacheTTL,
    );
  }

  @override
  Future<List<UnifiedTransaction>> getCachedTransactions() async {
    final userId = await storage.read(key: 'user_id');
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    return await cacheDataSource.getCachedTransactions(userId: userId);
  }

  // Helper methods
  bool _shouldBypassCache(TransactionFilters? filters) {
    // Bypass cache if there are filters that can't be handled locally
    if (filters == null || !filters.hasFilters) return false;

    // Date range filters bypass cache
    if (filters.startDate != null || filters.endDate != null) return true;

    // Amount range filters bypass cache
    if (filters.minAmount != null || filters.maxAmount != null) return true;

    // Counterparty account filter bypasses cache (backend-filtered)
    if (filters.counterpartyAccount != null) return true;

    return false;
  }

  /// Convert proto Transaction to UnifiedTransaction

  /// A reference the user can actually quote to support, or null.
  ///
  /// Internal bookkeeping references are DERIVED, not issued: accounts-service
  /// builds "IDEM-DR-{key}" (and a caller that already namespaces its key
  /// yields "IDEM-DR-IDEM-DR-{txid}"), and every fund hold is `HOLD-<flow>-`.
  /// None of them match a provider trail, so showing nothing beats showing a
  /// string that reads as corruption.
  ///
  /// Display-only. The STORED reference is untouched — changing how it is
  /// derived would break idempotency on retries.
  @visibleForTesting
  static String? quotableReference(String? ref) {
    final r = (ref ?? '').trim();
    if (r.isEmpty) return null;
    if (r.startsWith('IDEM-') || r.startsWith('HOLD-')) return null;
    return r;
  }

  /// [fallbackCurrency] is the currency of the ACCOUNT this page was fetched
  /// for, resolved once by the caller.
  ///
  /// WHY IT IS PASSED IN RATHER THAN LOOKED UP HERE. The fallback used to be
  /// `activeAccountSnapshot()?.currency ?? 'NGN'`. That helper is SYNCHRONOUS
  /// and returns null until AccountCardsSummaryCubit has loaded — its own doc
  /// says to use the sync form "only where null degrades harmlessly". Here it
  /// did not: null became 'NGN', so a GBP wallet's rows rendered with a naira
  /// sign on the dashboard, whose recent-history list maps rows while those
  /// summaries are still loading. The "View all" screen is reached after the
  /// dashboard has loaded them, which is why the same rows looked right there
  /// and wrong on the first few.
  ///
  /// Resolving once per PAGE also drops a serviceLocator lookup and a linear
  /// scan of the summaries from every row to one per fetch.
  UnifiedTransaction _convertFromProto(Transaction protoTx,
      {String? fallbackCurrency}) {
    // Parse createdAt from ISO8601 string
    // Server sends UTC; normalize to LOCAL so history lists, detail, receipts
    // AND day-grouping (which uses timezone-dependent .day/.month/.year) all
    // render in the user's timezone and match optimistic DateTime.now() items.
    final createdAt =
        DateTime.tryParse(protoTx.createdAt)?.toLocal() ?? DateTime.now();

    // Determine transaction flow from type (crypto swaps override to neutral
    // below — they move no fiat, so neither +green nor -white applies).
    var flow = protoTx.type.toLowerCase() == 'credit'
        ? TransactionFlow.incoming
        : protoTx.type.toLowerCase() == 'debit'
            ? TransactionFlow.outgoing
            : TransactionFlow.neutral;

    // Map service name to service type — fallback to category-based inference
    TransactionServiceType serviceType;
    if (protoTx.serviceName.isNotEmpty) {
      serviceType = _mapServiceNameToServiceType(protoTx.serviceName);
    } else {
      // Infer service type from category when service_name is missing
      serviceType = _inferServiceTypeFromCategory(
          protoTx.category,
          protoTx.type,
          protoTx.description,
          protoTx.reference,
          protoTx.serviceName);
    }

    // Correct the service type for the shared hold_capture bucket. Several
    // capturing services (exchange-service, banking-service, financial-products-
    // service) have no direct AppServiceName→backend mapping, so
    // _mapServiceNameToServiceType returns `unknown`, and rows with no
    // service_name fall to `giftCard`. Resolve the real domain from
    // service_name + description and pin the type accordingly, so the icon/
    // colour match the corrected title. Only override when we positively resolve
    // a domain AND the current type is ambiguous (unknown/giftCard) — never
    // downgrade an already-correct concrete type.
    if (serviceType == TransactionServiceType.unknown ||
        serviceType == TransactionServiceType.giftCard) {
      final domain = _domainFromText(protoTx.category, protoTx.description,
          protoTx.reference, protoTx.serviceName);
      final domainType = _serviceTypeForDomain(domain);
      if (domainType != null) {
        serviceType = domainType;
      } else {
        // The domain resolver deals in the shared hold_capture bucket and
        // returns '' for anything it has no rule for — including an ordinary
        // account deposit, whose service_name (banking-service) has no
        // AppServiceName mapping either. Both paths shrug, so the row kept
        // `unknown` and rendered the grey question-mark glyph.
        //
        // The CATEGORY is informative here ('deposit'), and
        // inferServiceTypeFromCategory already knows what to do with it — it
        // was simply unreachable, because it only runs when service_name is
        // absent. Fall back to it rather than leaving the row unclassified.
        serviceType = _inferServiceTypeFromCategory(
            protoTx.category,
            protoTx.type,
            protoTx.description,
            protoTx.reference,
            protoTx.serviceName);
      }
    }

    // Invoice PLATFORM fees are never transfers (nor generic invoice
    // payments): force the fee type so the icon/title/receipt-routing all
    // agree, including for legacy rows still stamped core-payments-service.
    final feeDomain = _domainFromText(protoTx.category, protoTx.description,
        protoTx.reference, protoTx.serviceName);
    if (feeDomain == 'invoice_fee') {
      serviceType = TransactionServiceType.fee;
    }

    // The utility-payments service serves airtime/data/electricity/water/tv/
    // internet/education/epin/betting under ONE backend service name, so the
    // service-name map returns the FIRST match (electricity) for all of them —
    // which is why ePIN/betting/etc. previously showed as "Electricity".
    // Disambiguate the specific bill type from the reference prefix / text.
    if (protoTx.serviceName == 'utility-payments-service' ||
        _looksLikeUtilityRef(protoTx.reference)) {
      serviceType = _refineUtilityServiceType(serviceType, protoTx.reference,
          protoTx.description, protoTx.category);
    }

    // Map status
    final status = _mapStatusFromProto(protoTx.status);

    // Build metadata: start with parsed JSON metadata, then merge in
    // proto-level fields that receipt screens need for display.
    final metadata = <String, dynamic>{};
    if (protoTx.metadata.isNotEmpty) {
      final parsed = _parseMetadata(protoTx.metadata);
      if (parsed != null) metadata.addAll(parsed);
    }
    if (protoTx.balanceBefore != 0 || protoTx.balanceAfter != 0) {
      metadata['balance_before'] = protoTx.balanceBefore;
      metadata['balance_after'] = protoTx.balanceAfter;
    }

    // Gift-card captures carry no metadata either — recover the card
    // reference from the description so the row can open the real card
    // (code/PIN + shareable receipt) rather than a generic receipt.
    if (serviceType == TransactionServiceType.giftCard &&
        metadata['giftcard_ref'] == null) {
      final ref = classifier.giftCardRefFromText(
          protoTx.description, protoTx.reference);
      if (ref != null) metadata['giftcard_ref'] = ref;
    }

    // AutoSave rows carry no metadata on the accounts ledger — their story is
    // in the description ("AutoSave (manual_trigger): Save on wallet deposit").
    // Lift it into real rows so the receipt, and the PDF it exports, name the
    // rule and how it fired instead of reprinting one raw sentence.
    if (serviceType == TransactionServiceType.autosave) {
      final details =
          classifier.autoSaveDetailsFromDescription(protoTx.description);
      if (details.ruleName != null && metadata['rule'] == null) {
        metadata['rule'] = details.ruleName;
      }
      if (details.triggerReason != null && metadata['trigger'] == null) {
        metadata['trigger'] =
            classifier.autoSaveTriggerReasonLabel(details.triggerReason!);
      }
    }

    // Legacy invoice-fee rows predate the metadata stamp — recover the
    // invoice id from the idempotency reference so tapping the row can still
    // open the invoice receipt.
    if (feeDomain == 'invoice_fee' && metadata['invoice_id'] == null) {
      final recoveredInvoiceId =
          classifier.invoiceIdFromReference(protoTx.reference);
      if (recoveredInvoiceId != null) {
        metadata['invoice_id'] = recoveredInvoiceId;
      }
    }

    // Zero-amount crypto rows (crypto_convert swap / crypto_send) carry their
    // real story in metadata — the fiat amount is honestly 0, so the row is
    // presented from the metadata legs instead of rendering "₦0.00". The key
    // spellings differ per op and the fiat valuation rules are fiddly, so both
    // live in crypto_row_presentation.dart with their own tests.
    final cryptoRow = crypto.describeCryptoRow(
      category: protoTx.category,
      metadata: metadata,
    );
    final isCryptoSwap = cryptoRow.isSwap;
    final isCryptoSend = cryptoRow.isSend;
    final String? amountDisplayOverride = cryptoRow.amountDisplayOverride;
    final String? fiatEstimateDisplay = cryptoRow.fiatEstimateDisplay;
    final String? assetSymbol = cryptoRow.assetSymbol;
    final String? descriptionOverride = cryptoRow.descriptionOverride;
    if (isCryptoSwap) {
      flow = TransactionFlow.neutral;
    }
    // Full-precision ledger amounts are written back trimmed so the receipt
    // and the exported PDF read the same figures as the row.
    metadata.addAll(cryptoRow.trimmedAmounts);

    // Counterparty name — DIRECTION-AWARE. For an OUTGOING (debit) transfer the
    // counterparty to display is the RECEIVER; for an INCOMING (credit) transfer
    // it's the SENDER. Prefer the backend's per-perspective `counterparty_name`,
    // then fall back to the metadata key for the RIGHT side of THIS direction.
    // (The old code always read `recipient_name` and — paired with the
    // narration fallback below — surfaced the SENDER's name on outgoing rows,
    // e.g. "Sent to <me>" instead of "Sent to <receiver>".)
    final isIncoming = flow == TransactionFlow.incoming;
    String? counterpartyName = protoTx.counterpartyName.isNotEmpty
        ? protoTx.counterpartyName
        : (isIncoming
            ? (metadata['sender_name'] as String? ??
                metadata['payer_name'] as String? ??
                metadata['counterparty_name'] as String?)
            : (metadata['recipient_name'] as String? ??
                metadata['beneficiary_name'] as String? ??
                metadata['destination_name'] as String? ??
                metadata['counterparty_name'] as String?));
    String? counterpartyAccount = protoTx.counterpartyAccount.isNotEmpty
        ? protoTx.counterpartyAccount
        : (metadata['recipient_account'] as String? ??
            metadata['counterparty_account'] as String?);

    // Deposits name the sender in the DESCRIPTION and nowhere else.
    //
    // banking-service writes "Deposit from Praiz Onah" but leaves
    // counterparty_name empty, so a deposit receipt had no one to put on its
    // From line — the document proving money arrived could not say who sent
    // it. The name is right there in the text; recover it rather than shipping
    // a receipt with a blank counterparty.
    if (counterpartyName == null || counterpartyName.isEmpty) {
      // THE FIELD FIRST, THE PROSE SECOND.
      //
      // banking-service writes the payer into metadata as `sender_name` (the
      // Nomba path) or `payer_name` (Stitch), which is the record. Reading it
      // was simply never wired up, so every deposit receipt depended on
      // parsing the English out of "Deposit from X" — which breaks the moment
      // anyone rewords that sentence, and returns nothing at all when the
      // description is the neutral "Bank transfer deposit".
      //
      // The description parse stays as the fallback for rows written before
      // the metadata carried it.
      counterpartyName = _firstNonEmpty([
        metadata['sender_name'],
        metadata['payer_name'],
        metadata['originator_name'],
      ]);
    }
    if (counterpartyName == null || counterpartyName.isEmpty) {
      counterpartyName = _senderFromDepositDescription(protoTx.description);
    }

    // Crypto sends name their recipient in metadata (username or truncated
    // address) — surface it as the counterparty so the receipt shows "To".
    if (isCryptoSend &&
        (counterpartyName == null || counterpartyName.isEmpty)) {
      counterpartyName = cryptoRow.counterparty ?? counterpartyName;
    }

    // Fallback: try to parse account number from description. Never for
    // zero-amount crypto rows — and never digits after a decimal point: the
    // fractional part of a full-precision crypto amount
    // ("1.7000000000000000000 USDT") is 10+ digits and was being rendered as
    // an "Account 7000000000000000000" row.
    // Also never for invoice platform fees: there is no counterparty, and the
    // epoch-second in "…unlock-<uuid>-1756704000-FROM" descriptions was being
    // rendered as "Account 1756704000".
    if (counterpartyAccount == null &&
        !isCryptoSwap &&
        !isCryptoSend &&
        feeDomain != 'invoice_fee' &&
        protoTx.description.isNotEmpty) {
      final accountMatch =
          RegExp(r'(?<![.\d])(\d{10,})\b').firstMatch(protoTx.description);
      if (accountMatch != null) {
        counterpartyAccount = accountMatch.group(1);
      }
    }

    // Don't use generic account names as counterparty display names
    const genericAccountNames = {
      'Personal',
      'Savings',
      'Business',
      'USD Wallet',
      'GBP Wallet',
      'GHS Wallet',
      'KES Wallet',
      'ZAR Wallet'
    };
    if (counterpartyName != null &&
        genericAccountNames.contains(counterpartyName)) {
      counterpartyName = null;
    }

    // Never surface a raw UUID as a counterparty. Older rows (and some
    // producers) stamp the counterparty USER ID where a name belongs; a bare
    // uuid on a customer receipt identifies nobody and leaks an internal id
    // that is admin-dashboard material only. Null it so the receipt simply
    // omits the row instead.
    final bareUuid = RegExp(
        r'^[0-9a-fA-F]{8}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{12}$');
    if (counterpartyName != null &&
        bareUuid.hasMatch(counterpartyName.trim())) {
      counterpartyName = null;
    }
    if (counterpartyAccount != null &&
        bareUuid.hasMatch(counterpartyAccount.trim())) {
      counterpartyAccount = null;
    }

    // Client-side fallback: if the backend didn't stamp counterparty_name on
    // this row (older rows, or providers that don't populate the field), try
    // to recover the human-readable name from the narration. The send-funds
    // flow's default narration is "Transfer from {Sender Name}" /
    // "Transfer to {Recipient Name}", so a simple prefix-strip yields the
    // name we want to show. We deliberately ignore "Lazervault" to avoid
    // the vague "Transfer from Lazervault" string surfacing as a name.
    if ((counterpartyName == null || counterpartyName.isEmpty) &&
        protoTx.description.isNotEmpty) {
      final desc = protoTx.description.trim();
      final lower = desc.toLowerCase();
      String? recovered;
      // DIRECTION-AWARE: only strip the prefix that names the COUNTERPARTY for
      // this row's direction. On an OUTGOING (debit) row we want "Transfer to
      // {receiver}" — NOT "Transfer from {sender}" (that's us). On an INCOMING
      // (credit) row we want "Transfer from {sender}". Stripping the opposite
      // prefix was the bug that showed the sender's name on sent transactions.
      if (isIncoming && lower.startsWith('transfer from ')) {
        recovered = desc.substring('transfer from '.length).trim();
      } else if (!isIncoming && lower.startsWith('transfer to ')) {
        recovered = desc.substring('transfer to '.length).trim();
      }
      if (recovered != null &&
          recovered.isNotEmpty &&
          recovered.toLowerCase() != 'lazervault') {
        counterpartyName = recovered;
      }
    }

    // Resolve bank name from bank_code if bank_name is not already set
    if (metadata['bank_name'] == null ||
        (metadata['bank_name'] as String).isEmpty) {
      final bankCode = metadata['bank_code'] as String? ??
          metadata['destination_bank_code'] as String?;
      if (bankCode != null && bankCode.isNotEmpty) {
        // BanksData is the Flutterwave-sourced list, so it does not know the
        // inbound rail's codes — OPay arrives from Nomba as 305 and resolved
        // to nothing, leaving the row with a generic glyph. The alt map is
        // display-only and cannot route a payment; see its own note.
        final resolvedName = BanksData.getBankNameByCode(bankCode) ??
            displayBankNameForAltCode(bankCode);
        if (resolvedName != null) {
          metadata['bank_name'] = resolvedName;
        }
      }
    }

    // AN INTERNAL TRANSFER IS STILL A TRANSFER TO SOMEBODY — name us as the
    // institution so the history row carries OUR mark.
    //
    // TransactionCard renders a BankLogo whenever metadata has a bank_name,
    // and BankLogo already answers "Lazervault" with our own logo. External
    // transfers resolved above and got their bank's mark; internal ones have
    // no bank_code by construction, so they fell through to a generic arrow
    // glyph — the same neutral icon used for auto-save and every other
    // movement. Two transfers to two different people looked identical.
    //
    // POSITIVE EVIDENCE ONLY. Set from counterparty_user_id, which the ledger
    // writes for exactly the on-platform case (verified on prod: internal rows
    // carry {"counterparty_user_id": …} and no bank fields). An external
    // transfer whose bank_code we simply failed to resolve must NOT be
    // relabelled as us — that would put the Lazervault logo on money that
    // left the platform.
    if ((metadata['bank_name'] as String?)?.isEmpty ?? true) {
      final counterpartyId =
          (metadata['counterparty_user_id'] ?? '').toString();
      final hasBankCode =
          ((metadata['bank_code'] ?? metadata['destination_bank_code']) ?? '')
              .toString()
              .isNotEmpty;
      if (counterpartyId.isNotEmpty && !hasBankCode) {
        metadata['bank_name'] = BrandBank.displayName;
      }
    }

    // Generate title, enriched with counterparty name for transfers
    String title = _generateTransactionTitle(protoTx.category, protoTx.type,
        protoTx.description, protoTx.reference, protoTx.serviceName);
    // A LAZERBEAM IS NOT A TRANSFER TO A PERSON.
    //
    // On a move between the user's own accounts the counterparty IS the user,
    // so the generic titling below rendered "Transfer from Praiz Onah" to
    // Praiz Onah — their own name, in place of the one fact that matters:
    // which of their accounts the money came from. The row's description
    // already said it ("Transfer from Personal to Business"), and that
    // two-sided form is the beam's own signature, so it is matched here
    // BEFORE counterparty_name gets to overwrite it. A custom narration does
    // not match and keeps the existing behaviour.
    final beamTitle = selfTransferTitle(
      description: protoTx.description,
      isIncoming: isIncoming,
    );
    if (beamTitle != null) {
      title = beamTitle;
    } else if (counterpartyName != null && counterpartyName.isNotEmpty) {
      final categoryLower = protoTx.category.toLowerCase();
      final typeLower = protoTx.type.toLowerCase();
      final isInternational =
          protoTx.description.toLowerCase().contains('international') ||
              (metadata['exchange_type'] as String?) == 'international';
      if (isInternational) {
        title = 'International transfer to $counterpartyName';
      } else if (categoryLower.contains('transfer') ||
          _domainFromText(protoTx.category, protoTx.description,
                  protoTx.reference, protoTx.serviceName) ==
              'transfer') {
        title = typeLower == 'credit'
            ? 'Transfer from $counterpartyName'
            : 'Transfer to $counterpartyName';
      }
    }

    // SEND-WITH-AUTO-BUY: the shortfall buy is a fiat debit that otherwise reads
    // as a surprise stand-alone "Crypto buy" sitting beside the send the user
    // actually made. crypto-service tags that buy's metadata (funds_send) so it
    // can be named for what it is — the top-up that funded the send — and read
    // as one action. Done last so it wins over the generic crypto-buy title.
    if ((metadata['funds_send']?.toString() ?? '') == 'true') {
      title = 'Top-up for send';
    }

    // Currency belongs to the TRANSACTION, not to whichever account happens to
    // be selected while browsing history: a GBP row read while an NGN account
    // was active rendered "₦" in front of a £ amount, on screen AND on the
    // generated receipt. The ledger proto carries no currency field, so the
    // row's own metadata is the only per-transaction source — accepted only
    // when it names a currency we actually operate in, and never for crypto
    // rows, whose `currency` metadata is the ASSET (USDT/BTC) and is already
    // rendered through amountDisplayOverride/assetSymbol. Anything else falls
    // back to the active account, exactly as before.
    const supportedFiat = {
      'NGN',
      'GBP',
      'USD',
      'EUR',
      'GHS',
      'KES',
      'ZAR',
      'CAD',
      'AUD',
    };
    final metaCurrency =
        (metadata['currency']?.toString() ?? '').trim().toUpperCase();
    final currency =
        (!isCryptoSwap && !isCryptoSend && supportedFiat.contains(metaCurrency))
            ? metaCurrency
            : (fallbackCurrency ?? activeAccountSnapshot()?.currency ?? 'NGN');

    // Prefer the ORIGINATING reference stashed in metadata (TRF-…, C2C-…,
    // DEP-…) over the ledger row's internal bookkeeping reference
    // (HOLD-CAP-{holdID}, IDEM-…) — the internal one means nothing to the
    // user and doesn't match the receipt/provider trail.
    final metaReference = metadata['reference'] as String?;
    // Fall back to the ledger reference ONLY when it is a real, quotable one.
    // Internal bookkeeping references are DERIVED, not issued: accounts-service
    // builds them as "IDEM-DR-{idempotency key}", and a caller that already
    // namespaces its key (group-accounts sends "IDEM-DR-{txid}") yields
    // "IDEM-DR-IDEM-DR-{txid}". That string was reaching contribution receipts
    // verbatim and reads as corruption. Showing NOTHING beats showing an
    // internal key the user cannot quote to support and that matches no
    // provider trail — which is what the comment above always intended.
    // Deliberately display-only: the STORED reference is untouched, because
    // changing how it is derived would break idempotency on retries.
    final ledgerRef = protoTx.reference;
    // The SAME test has to apply to the metadata reference, not just the
    // ledger one. metadata.reference was preferred unconditionally, so a
    // withdrawal whose row held
    //   reference        = "WD-8fd5920e-556000"      (correct, quotable)
    //   metadata.reference = "HOLD-WD-WD-8fd5920e-556000"  (the hold id)
    // showed the hold id on the receipt while the perfectly good ledger
    // reference sat unused one field away. Trusting metadata blindly is what
    // let an internal reference win over a real one.
    //
    // `HOLD-` rather than the three specific prefixes: holds are namespaced
    // per flow (HOLD-CAP-, HOLD-REL-, HOLD-WD-, HOLD-BUY-…) and a new one
    // should not have to be remembered here to stay out of the UI.
    final displayReference =
        quotableReference(metaReference) ?? quotableReference(ledgerRef);

    return UnifiedTransaction(
      id: protoTx.id,
      serviceType: serviceType,
      title: title,
      description: descriptionOverride ??
          (protoTx.description.isNotEmpty ? protoTx.description : null),
      amount: protoTx.amount,
      currency: currency,
      createdAt: createdAt,
      status: status,
      flow: flow,
      transactionReference: displayReference,
      metadata: metadata.isNotEmpty ? metadata : null,
      counterpartyName: counterpartyName,
      counterpartyAccount: counterpartyAccount,
      amountDisplayOverride: amountDisplayOverride,
      fiatEstimateDisplay: fiatEstimateDisplay,
      assetSymbol: assetSymbol,
      // Wallet balance either side of this movement.
      //
      // accounts-service has recorded these all along (transactions
      // .balance_before / .balance_after — populated on every one of the 246
      // rows in the last 30 days) and already returns them on the wire; nothing
      // read them. A statement that shows what moved but not what it moved
      // FROM cannot be reconciled against a bank's own statement.
      //
      // A crypto leg is deliberately left null: it has no NGN wallet balance,
      // and printing 0.00 there would read as an emptied account. assetSymbol
      // is set exactly for those rows, so it is the marker used here.
      balanceBefore: assetSymbol != null ? null : protoTx.balanceBefore,
      balanceAfter: assetSymbol != null ? null : protoTx.balanceAfter,
    );
  }

  /// Trims a full-precision ledger amount string ("1.7000000000000000000")
  /// to its human form ("1.7") without float round-tripping, so 18-decimal
  /// crypto precision can never be corrupted by double parsing.
  // Transaction classification (domain/title/type) lives in
  // `transaction_classifier.dart` as pure, unit-testable functions. These thin
  // wrappers keep the call sites in this file unchanged.
  String _domainFromText(String category, String description, String reference,
          [String serviceName = '']) =>
      classifier.classifyDomain(category, description, reference, serviceName);

  TransactionServiceType? _serviceTypeForDomain(String domain) =>
      classifier.serviceTypeForDomain(domain);

  String _generateTransactionTitle(
          String category, String type, String description, String reference,
          [String serviceName = '']) =>
      classifier.generateTransactionTitle(
          category, type, description, reference, serviceName);

  /// Parse metadata JSON string to Map
  Map<String, dynamic>? _parseMetadata(String metadataJson) {
    try {
      final decoded = jsonDecode(metadataJson);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  TransactionServiceType _inferServiceTypeFromCategory(
          String category, String type, String description, String reference,
          [String serviceName = '']) =>
      classifier.inferServiceTypeFromCategory(
          category, type, description, reference, serviceName);

  bool _looksLikeUtilityRef(String reference) =>
      classifier.looksLikeUtilityRef(reference);

  TransactionServiceType _refineUtilityServiceType(
    TransactionServiceType current,
    String reference,
    String description,
    String category,
  ) =>
      classifier.refineUtilityServiceType(
          current, reference, description, category);

  /// Map TransactionServiceType to service name string using centralized mapping
  String? _mapServiceTypeToServiceName(TransactionServiceType type) {
    return type.backendServiceName;
  }

  /// Map service name string to TransactionServiceType using centralized mapping
  TransactionServiceType _mapServiceNameToServiceType(String serviceName) {
    // FIRST MATCH WINS over a SHARED backend service name. Several
    // AppServiceName values return 'financial-products-service'
    // (vendorCampaigns, ticketing, and the crowdfund/uplift family), so this
    // loop cannot tell those products apart and whichever is declared first
    // decides. Today that is vendorCampaigns, which returns `unknown` — and
    // `unknown` is what opens the domain-resolution gate above, where the
    // CATEGORY correctly separates tickets from insurance from crowdfund.
    //
    // So the gate is load-bearing: if a future AppServiceName on this shared
    // service name is declared earlier AND returns a concrete type, the gate
    // stops opening and every financial-products row silently takes that type.
    // Add new products to classifyDomain by category, not here.
    for (final appService in AppServiceName.values) {
      if (appService.backendServiceName == serviceName) {
        final txType = appService.toTransactionServiceType;
        return txType;
      }
    }

    // Fallback for services not in AppServiceName enum
    final serviceLower = serviceName.toLowerCase();
    if (serviceLower.contains('deposit')) return TransactionServiceType.deposit;
    if (serviceLower.contains('withdrawal')) {
      return TransactionServiceType.withdrawal;
    }
    // Lazerspray writes its ledger rows as `sprayme-service`, and there is no
    // AppServiceName entry for it, so wallet top-ups, sprays and gifts all fell
    // through to `unknown` and rendered the grey help-outline glyph.
    if (serviceLower.contains('spray')) return TransactionServiceType.sprayme;
    // A Lazerpoints conversion is written by referral-service, which likewise
    // has no AppServiceName entry — so the credit that lands when someone cashes
    // out their rewards fell through to `unknown`, showing the grey
    // help-outline glyph in their history beside every properly-iconed row.
    if (serviceLower.contains('referral') ||
        serviceLower.contains('lazerpoint')) {
      return TransactionServiceType.lazerpoints;
    }

    return TransactionServiceType.unknown;
  }

  /// Map TransactionServiceType to category string
  String? _mapServiceTypeToCategory(TransactionServiceType type) {
    switch (type) {
      case TransactionServiceType.airtime:
        return 'airtime';
      case TransactionServiceType.giftCard:
        return 'gift_card';
      case TransactionServiceType.electricity:
        return 'utility';
      case TransactionServiceType.transfer:
        return 'transfer';
      case TransactionServiceType.crypto:
        return 'investment';
      case TransactionServiceType.stocks:
        return 'investment';
      case TransactionServiceType.insurance:
        return 'insurance';
      case TransactionServiceType.invoice:
        return 'invoice';
      case TransactionServiceType.deposit:
        return 'deposit';
      case TransactionServiceType.withdrawal:
        return 'withdrawal';
      default:
        return null;
    }
  }

  /// Map UnifiedTransactionStatus to proto status string
  String? _mapStatusToString(UnifiedTransactionStatus status) {
    switch (status) {
      case UnifiedTransactionStatus.pending:
        return 'pending';
      case UnifiedTransactionStatus.processing:
        return 'processing';
      case UnifiedTransactionStatus.completed:
        return 'completed';
      case UnifiedTransactionStatus.failed:
        return 'failed';
      case UnifiedTransactionStatus.cancelled:
        return 'cancelled';
      case UnifiedTransactionStatus.refunded:
        return 'refunded';
      case UnifiedTransactionStatus.expired:
        return 'expired';
      case UnifiedTransactionStatus.scheduled:
        return 'scheduled';
    }
  }

  /// Map proto status string to UnifiedTransactionStatus
  UnifiedTransactionStatus _mapStatusFromProto(String status) {
    final statusLower = status.toLowerCase();
    if (statusLower == 'completed') return UnifiedTransactionStatus.completed;
    if (statusLower == 'pending') return UnifiedTransactionStatus.pending;
    if (statusLower == 'processing') return UnifiedTransactionStatus.processing;
    if (statusLower == 'failed') return UnifiedTransactionStatus.failed;
    if (statusLower == 'cancelled') return UnifiedTransactionStatus.cancelled;
    if (statusLower == 'refunded') return UnifiedTransactionStatus.refunded;
    if (statusLower == 'expired') return UnifiedTransactionStatus.expired;
    // A future-dated transfer not yet fired — keep it distinct so it renders
    // "Scheduled" instead of collapsing to Pending below.
    if (statusLower == 'scheduled') return UnifiedTransactionStatus.scheduled;
    // A provider reversal of a completed transfer stamps 'reversed'; surface it
    // as Refunded (money-returned) rather than falling through to Pending —
    // otherwise a reversed transfer reads as still in-flight. Also accept the
    // provider's success synonyms so a 'success'/'successful' ledger row isn't
    // mislabelled Pending.
    if (statusLower == 'reversed') return UnifiedTransactionStatus.refunded;
    if (statusLower == 'success' || statusLower == 'successful') {
      return UnifiedTransactionStatus.completed;
    }
    return UnifiedTransactionStatus.pending;
  }
}

/// The first value that is a real, non-placeholder name.
///
/// Placeholders are filtered here as well as in the description parse: a
/// provider that puts "Anonymous customer" in a FIELD is as wrong to print on
/// a receipt as one that puts it in a sentence.
String? _firstNonEmpty(List<Object?> candidates) {
  for (final c in candidates) {
    final v = c?.toString().trim() ?? '';
    if (v.isEmpty) continue;
    if (_isDepositPlaceholderName(v)) continue;
    return v;
  }
  return null;
}

/// Recovers the sender's name from a deposit description.
///
/// banking-service writes "Deposit from {name}" and leaves counterparty_name
/// empty, so this is the only place the payer is recorded. Returns null when
/// there is no real name to show — including for the provider's own
/// placeholders, which must never be printed on a receipt as though they were
/// a person.
String? _senderFromDepositDescription(String description) {
  final text = description.trim();
  if (text.isEmpty) return null;

  final match =
      RegExp(r'^deposit\s+from\s+(.+)$', caseSensitive: false).firstMatch(text);
  if (match == null) return null;

  final name = match.group(1)?.trim() ?? '';
  if (name.isEmpty) return null;

  // "Deposit from Anonymous customer" / "Unknown" are provider placeholders,
  // not people. A receipt naming them reads as a real counterparty.
  if (_isDepositPlaceholderName(name)) return null;

  return name;
}

/// Provider placeholders that are NOT people.
///
/// Shared by the metadata read and the description parse, so a name refused
/// in one path cannot be printed by the other — which is the shape of bug
/// that puts "Anonymous customer" on a receipt as though somebody by that
/// name had sent money.
bool _isDepositPlaceholderName(String name) {
  const placeholders = {
    'anonymous customer',
    'anonymous',
    'unknown',
    'unknown customer',
    'n/a',
    'na',
    'null',
    '-',
  };
  return placeholders.contains(name.trim().toLowerCase());
}
