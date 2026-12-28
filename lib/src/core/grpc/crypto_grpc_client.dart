import 'package:fixnum/fixnum.dart';
import 'package:grpc/grpc.dart';
import 'package:lazervault/core/services/grpc_call_options_helper.dart';
import '../../generated/crypto.pbgrpc.dart';

// Deposit-routing calls live in a part file rather than here. A `part` shares
// this library's imports AND its private scope, so _client and
// _callOptionsHelper resolve exactly as they do above and the compiled program
// is identical — the zero-behaviour-change split root CLAUDE.md §4 names for
// Dart. An extension in a separate library could not reach either field.
part 'crypto_grpc_client_deposit_routing.dart';
part 'crypto_grpc_client_saved_addresses.dart';

/// Wrapper class for Crypto gRPC client
/// This provides a clean interface to interact with the crypto-microservice
/// Uses the Investment Gateway (8090) injected from injection_container
class CryptoGrpcClient {
  final ClientChannel _channel;
  final GrpcCallOptionsHelper _callOptionsHelper;
  late CryptoServiceClient _client;

  /// Accepts an injected ClientChannel (Investment Gateway from injection_container)
  /// and GrpcCallOptionsHelper for automatic JWT authentication.
  CryptoGrpcClient({
    required ClientChannel channel,
    required GrpcCallOptionsHelper callOptionsHelper,
  })  : _channel = channel,
        _callOptionsHelper = callOptionsHelper {
    _client = CryptoServiceClient(_channel);
  }

  // ============================================================
  // PUBLIC MARKET DATA (no auth required)
  // ============================================================

  /// Get list of cryptocurrencies
  ///
  /// [page] - Page number (default: 1)
  /// [perPage] - Items per page (default: 100)
  /// [vsCurrency] - Currency for prices (default: 'usd')
  Future<GetCryptosResponse> getCryptos({
    int page = 1,
    int perPage = 100,
    String vsCurrency = 'usd',
  }) async {
    try {
      final request = GetCryptosRequest()
        ..page = page
        ..perPage = perPage
        ..vsCurrency = vsCurrency;

      final response = await _client.getCryptos(request);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get cryptocurrency by ID
  ///
  /// [id] - Cryptocurrency ID (e.g., 'bitcoin', 'ethereum')
  /// [vsCurrency] - Currency for prices (default: 'usd')
  Future<GetCryptoByIdResponse> getCryptoById(String id,
      {String vsCurrency = 'usd'}) async {
    try {
      final request = GetCryptoByIdRequest()
        ..id = id
        ..includeMarketData = true
        ..vsCurrency = vsCurrency;

      final response = await _client.getCryptoById(request);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Search cryptocurrencies by query
  ///
  /// [query] - Search query (name or symbol)
  Future<SearchCryptosResponse> searchCryptos(String query) async {
    try {
      final request = SearchCryptosRequest()..query = query;

      final response = await _client.searchCryptos(request);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get trending cryptocurrencies
  ///
  /// [limit] - Number of results (default: 10)
  Future<GetTrendingCryptosResponse> getTrendingCryptos(
      {int limit = 10}) async {
    // Include currency metadata so backend returns prices in user's fiat currency
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetTrendingCryptosRequest()..limit = limit;

      final response =
          await _client.getTrendingCryptos(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get top cryptocurrencies by market cap
  ///
  /// [limit] - Number of results (default: 100)
  /// [vsCurrency] - Currency for prices (default: 'usd')
  Future<GetTopCryptosResponse> getTopCryptos(
      {int limit = 100, String vsCurrency = 'usd'}) async {
    try {
      final request = GetTopCryptosRequest()
        ..limit = limit
        ..vsCurrency = vsCurrency;

      final response = await _client.getTopCryptos(request);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get Quidax-supported assets (tradeable coins enriched with CoinGecko data)
  ///
  /// Requires JWT auth: the investment-gateway does NOT list
  /// GetSupportedAssets in its `isPublicEndpoint()` allowlist, so an
  /// unauthenticated call returns `Unauthenticated`. Attach the bearer
  /// token like every other authed method in this client.
  Future<GetSupportedAssetsResponse> getSupportedAssets({
    int page = 1,
    int perPage = 50,
    String vsCurrency = 'usd',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetSupportedAssetsRequest()
        ..vsCurrency = vsCurrency
        ..page = page
        ..perPage = perPage;

      final response =
          await _client.getSupportedAssets(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get cryptocurrency price history
  ///
  /// [id] - Cryptocurrency ID
  /// [range] - Time range ('1d', '7d', '30d', '90d', '1y', 'all')
  /// [vsCurrency] - Currency for prices (default: 'usd')
  Future<GetCryptoPriceHistoryResponse> getCryptoPriceHistory(String id,
      {String range = '7d', String vsCurrency = 'usd'}) async {
    try {
      final request = GetCryptoPriceHistoryRequest()
        ..id = id
        ..range = range
        ..vsCurrency = vsCurrency;

      final response = await _client.getCryptoPriceHistory(request);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // AUTHENTICATED WALLET & TRANSACTION OPERATIONS
  // These methods require JWT auth via GrpcCallOptionsHelper
  // ============================================================

  /// Get user's crypto holdings
  ///
  /// Returns list of user's cryptocurrency holdings with current values.
  /// When [unitsOnly] is true the server skips per-asset CoinGecko/Quidax
  /// price lookups and returns FiatValue=0 — callers fan out per-asset
  /// rate fetches to fill in fiat values progressively.
  Future<GetCryptoHoldingsResponse> getHoldings(
      {bool unitsOnly = false}) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetCryptoHoldingsRequest()..unitsOnly = unitsOnly;
      final response =
          await _client.getCryptoHoldings(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Provisions the Quidax sub-account (if missing) and creates zero-balance
  /// wallet mirrors for every supported asset. Idempotent on the server side.
  /// Used by the crypto landing-page fallback when holdings come back empty.
  /// The user's provisioned wallets — deposit address, chain and type per
  /// asset — from crypto-service's own wallet table (user from the auth
  /// context; the request carries nothing). Holdings are Quidax balances and
  /// know no address, so this is the only source of one.
  Future<GetWalletsResponse> getWallets() async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetWalletsRequest();
    return await _client.getWallets(request, options: options);
  }

  Future<BatchCreateWalletsResponse> batchCreateWallets() async {
    final options = await _callOptionsHelper.withAuth();
    final request = BatchCreateWalletsRequest();
    return await _client.batchCreateWallets(request, options: options);
  }

  /// Fetch server-driven crypto runtime config (min orders, currency
  /// decimals, quick amounts, supported currencies, default spread). The
  /// CryptoConfigCubit calls this at app start + on pull-to-refresh so the
  /// buy/sell flow stops carrying hardcoded values (PR5d.5).
  Future<GetCryptoConfigResponse> getCryptoConfig() async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetCryptoConfigRequest();
    return await _client.getCryptoConfig(request, options: options);
  }

  // ============================================================
  // SEND CRYPTO (PR6) — user-initiated withdrawal
  // ============================================================

  /// Withdraw initiates a Quidax send. Returns `Processing` (or terminal
  /// `Done` for synchronous internal transfers); the terminal external state
  /// arrives via the `withdraw.successful` / `withdraw.rejected` webhook.
  Future<WithdrawResponse> withdraw({
    required String accountId,
    required String recipientType, // "coin_address" | "internal"
    required String currency,
    required Int64 amountMinorUnits,
    required String fundUid,
    required String clientIntentId,
    String network = '',
    String destinationTag = '',
    String transactionNote = '',
    String narration = '',
    String transactionPin = '',
    String recipientUserId = '', // user-to-user send (internal by default)
    String recipientUsername = '',
    bool autoFund = false, // consent to buy the shortfall from naira (one PIN)
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = WithdrawRequest()
      ..accountId = accountId
      ..recipientType = recipientType
      ..currency = currency
      ..amountMinorUnits = amountMinorUnits
      ..fundUid = fundUid
      ..network = network
      ..destinationTag = destinationTag
      ..transactionNote = transactionNote
      ..narration = narration
      ..clientIntentId = clientIntentId
      ..transactionPin = transactionPin
      ..recipientUserId = recipientUserId
      ..recipientUsername = recipientUsername
      ..autoFund = autoFund;
    return await _client.withdraw(request, options: options);
  }

  /// Advanced user-to-user on-network send: resolves (provisioning if needed)
  /// the recipient's deposit address for the network the sender is sending on.
  Future<ResolveRecipientWalletResponse> resolveRecipientWallet({
    required String recipientUserId,
    required String currency,
    required String network,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = ResolveRecipientWalletRequest()
      ..recipientUserId = recipientUserId
      ..currency = currency
      ..network = network;
    return await _client.resolveRecipientWallet(request, options: options);
  }

  Future<GetCryptoWithdrawalStatusResponse> getCryptoWithdrawalStatus(
      String transactionId) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetCryptoWithdrawalStatusRequest()
      ..transactionId = transactionId;
    return await _client.getCryptoWithdrawalStatus(request, options: options);
  }

  /// Resolve a crypto send by its CRYPTO-SEND-* reference. Backs the p2p
  /// money-bubble receipt: the server authorizes the SENDER or (for internal
  /// sends) the RECIPIENT.
  Future<GetCryptoWithdrawalStatusResponse> getCryptoWithdrawalByReference(
      String reference) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetCryptoWithdrawalStatusRequest()..reference = reference;
    return await _client.getCryptoWithdrawalStatus(request, options: options);
  }

  Future<GetUserCryptoWithdrawalsResponse> getUserCryptoWithdrawals({
    int page = 1,
    int perPage = 25,
    String status = '',
    String currency = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetUserCryptoWithdrawalsRequest()
      ..page = page
      ..perPage = perPage
      ..status = status
      ..currency = currency;
    return await _client.getUserCryptoWithdrawals(request, options: options);
  }

  // ============================================================
  // RECEIVE / DEPOSIT (PR7)
  // ============================================================

  /// Returns the per-currency, per-network catalogue (deposit_enabled,
  /// withdraw_enabled, min_deposit, default network). Drives the Receive
  /// network dropdown and the Send network picker.
  Future<GetSupportedAssetNetworksResponse> getSupportedAssetNetworks(
      {String currency = ''}) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetSupportedAssetNetworksRequest()..currency = currency;
    return await _client.getSupportedAssetNetworks(request, options: options);
  }

  /// Whether the user may create a wallet / trade / withdraw crypto, gated on
  /// their KYC tier vs the admin-tunable minimum. The app uses this to show a
  /// "verify to trade" banner + gate the buy/sell/swap/send entries up front.
  Future<GetCryptoEligibilityResponse> getCryptoEligibility() async {
    final options = await _callOptionsHelper.withAuth();
    return await _client.getCryptoEligibility(
      GetCryptoEligibilityRequest(),
      options: options,
    );
  }

  /// Cheap DB-only per-asset network state: whether the user holds the asset,
  /// the active network, and every enabled network with a `provisioned` flag.
  /// Backs the network badges (accordion, wallet sheet, detail, sell) and the
  /// network pickers on buy/sell/send/swap. Safe to lazy-call per asset.
  Future<GetAssetNetworkStatusResponse> getAssetNetworkStatus(
      {required String currency}) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetAssetNetworkStatusRequest()..currency = currency;
    return await _client.getAssetNetworkStatus(request, options: options);
  }

  /// Idempotently provisions a deposit address. Quidax generates async — the
  /// initial call may return `ready=false`; the actual address arrives via
  /// the `wallet.address.generated` webhook (forwarded to Flutter via WS).
  Future<EnsureWalletAddressResponse> ensureWalletAddress({
    required String currency,
    String network = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = EnsureWalletAddressRequest()
      ..currency = currency
      ..network = network;
    return await _client.ensureWalletAddress(request, options: options);
  }

  /// User-scoped read of crypto_deposits — pending + recent deposits with
  /// confirmation progress, status, txid, etc.
  Future<GetUserCryptoDepositsResponse> getUserCryptoDeposits({
    int page = 1,
    int perPage = 25,
    String status = '',
    String currency = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetUserCryptoDepositsRequest()
      ..page = page
      ..perPage = perPage
      ..status = status
      ..currency = currency;
    return await _client.getUserCryptoDeposits(request, options: options);
  }

  // ============================================================================
  // Swap-quotation flow (PR3) — Quidax SEC-licensed Buy/Sell pipeline
  // ============================================================================
  //
  // CreateSwapQuote: client picks side/from/to/amount + a uuid intent id.
  //   Server holds the user's funds, pushes liquidity to the sub-account, and
  //   returns a 15-second locked quote.
  // ConfirmSwap: must be called before quote.expiresAt; CAS-locks the saga and
  //   commits the swap on Quidax. Final state arrives via webhook (the timer UI
  //   then polls GetSwapStatus once on receipt screen render).

  Future<CreateSwapQuoteResponse> createSwapQuote({
    required String accountId,
    required String side,
    required String fromCurrency,
    required String toCurrency,
    required Int64 fromAmountMinorUnits,
    required String clientIntentId,
    String description = '',
    // Set INSTEAD of fromAmountMinorUnits to denominate a buy in the crypto:
    // "give me exactly 120 USDT" rather than "spend this much naira". The saga
    // rejects both being set, so exactly one is sent.
    Int64? toAmountMinorUnits,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = CreateSwapQuoteRequest()
      ..accountId = accountId
      ..side = side
      ..fromCurrency = fromCurrency
      ..toCurrency = toCurrency
      ..clientIntentId = clientIntentId
      ..description = description;
    if (toAmountMinorUnits != null && toAmountMinorUnits > Int64.ZERO) {
      request.toAmountMinorUnits = toAmountMinorUnits;
    } else {
      request.fromAmountMinorUnits = fromAmountMinorUnits;
    }
    return await _client.createSwapQuote(request, options: options);
  }

  Future<RefreshSwapQuoteResponse> refreshSwapQuote(
      String transactionId) async {
    final options = await _callOptionsHelper.withAuth();
    final request = RefreshSwapQuoteRequest()..transactionId = transactionId;
    return await _client.refreshSwapQuote(request, options: options);
  }

  Future<ConfirmSwapResponse> confirmSwap(String transactionId,
      {String? transactionPin}) async {
    var options = await _callOptionsHelper.withAuth();
    // Carry the transaction PIN (verification token) as x-transaction-pin
    // metadata — the backend ConfirmSwap handler verifies it server-side
    // (the gateway forwards it; metadata values are never logged). Same
    // token the legacy buy/sell path passes as transactionPin.
    if (transactionPin != null && transactionPin.isNotEmpty) {
      options = options.mergedWith(
          CallOptions(metadata: {'x-transaction-pin': transactionPin}));
    }
    final request = ConfirmSwapRequest()..transactionId = transactionId;
    return await _client.confirmSwap(request, options: options);
  }

  Future<GetSwapStatusResponse> getSwapStatus(String transactionId) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetSwapStatusRequest()..transactionId = transactionId;
    return await _client.getSwapStatus(request, options: options);
  }

  /// Get user's crypto transaction history
  ///
  /// [limit] - Maximum number of transactions to return
  /// [offset] - Pagination offset
  Future<GetCryptoTransactionsResponse> getTransactions({
    int limit = 50,
    int offset = 0,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetCryptoTransactionsRequest()
        ..limit = limit
        ..offset = offset;
      final response =
          await _client.getCryptoTransactions(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Buy cryptocurrency
  ///
  /// [cryptoId] - ID of cryptocurrency to buy (e.g., 'bitcoin')
  /// [fiatAmount] - Amount in fiat currency to spend
  /// [fiatCurrency] - Fiat currency code (e.g., 'USD', 'GBP', 'NGN')
  Future<BuyCryptoResponse> buyCrypto({
    required String cryptoId,
    required double fiatAmount,
    required String fiatCurrency,
    String transactionPin = '',
    String idempotencyKey = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = BuyCryptoRequest()
        ..cryptoId = cryptoId
        ..fiatAmount = fiatAmount
        ..fiatCurrency = fiatCurrency
        ..transactionPin = transactionPin
        ..idempotencyKey = idempotencyKey;
      final response = await _client.buyCrypto(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Sell cryptocurrency
  ///
  /// [cryptoId] - ID of cryptocurrency to sell (e.g., 'bitcoin')
  /// [quantity] - Amount of cryptocurrency to sell
  /// [fiatCurrency] - Fiat currency to receive (e.g., 'USD', 'GBP', 'NGN')
  Future<SellCryptoResponse> sellCrypto({
    required String cryptoId,
    required double quantity,
    required String fiatCurrency,
    String transactionPin = '',
    String idempotencyKey = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = SellCryptoRequest()
        ..cryptoId = cryptoId
        ..cryptoAmount = quantity
        ..fiatCurrency = fiatCurrency
        ..transactionPin = transactionPin
        ..idempotencyKey = idempotencyKey;
      final response = await _client.sellCrypto(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Convert cryptocurrency to fiat
  ///
  /// [fromCryptoId] - Source cryptocurrency ID
  /// [toCryptoId] - Target cryptocurrency/fiat ID
  /// [amount] - Amount to convert
  Future<ConvertCryptoResponse> convertCrypto({
    required String fromCryptoId,
    required String toCryptoId,
    required double amount,
    String transactionPin = '',
    String idempotencyKey = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = ConvertCryptoRequest()
        ..fromCryptoId = fromCryptoId
        ..toCryptoId = toCryptoId
        ..fromAmount = amount
        ..transactionPin = transactionPin
        ..idempotencyKey = idempotencyKey;
      final response = await _client.convertCrypto(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // AUTHENTICATED WATCHLIST OPERATIONS
  // ============================================================

  /// Create a new watchlist
  Future<CreateWatchlistResponse> createWatchlist({
    required String name,
    String description = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = CreateWatchlistRequest()
        ..name = name
        ..description = description;
      final response = await _client.createWatchlist(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get user's watchlists
  Future<GetWatchlistsResponse> getWatchlists() async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetWatchlistsRequest();
      final response = await _client.getWatchlists(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Add crypto to a watchlist
  Future<AddToWatchlistResponse> addToWatchlist({
    required String watchlistId,
    required String cryptoId,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = AddToWatchlistRequest()
        ..watchlistId = watchlistId
        ..cryptoId = cryptoId;
      final response = await _client.addToWatchlist(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Remove crypto from a watchlist
  Future<RemoveFromWatchlistResponse> removeFromWatchlist({
    required String watchlistId,
    required String cryptoId,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = RemoveFromWatchlistRequest()
        ..watchlistId = watchlistId
        ..cryptoId = cryptoId;
      final response =
          await _client.removeFromWatchlist(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a watchlist
  Future<DeleteWatchlistResponse> deleteWatchlist({
    required String watchlistId,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = DeleteWatchlistRequest()..watchlistId = watchlistId;
      final response = await _client.deleteWatchlist(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get exchange rate for a crypto/fiat pair
  Future<GetCryptoFiatRateResponse> getExchangeRate({
    required String cryptoId,
    required String fiatCurrency,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetCryptoFiatRateRequest()
        ..cryptoId = cryptoId
        ..fiatCurrency = fiatCurrency;
      final response =
          await _client.getCryptoFiatRate(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get global cryptocurrency market data (market cap, volume, dominance)
  /// Includes currency metadata so values are returned in user's fiat currency
  Future<GetGlobalMarketDataResponse> getGlobalMarketData() async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetGlobalMarketDataRequest();
      final response =
          await _client.getGlobalMarketData(request, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get crypto news for specified currencies
  Future<GetCryptoNewsResponse> getCryptoNews({
    required List<String> currencies,
    int limit = 20,
  }) async {
    try {
      final request = GetCryptoNewsRequest()
        ..currencies.addAll(currencies)
        ..limit = limit;

      final response = await _client.getCryptoNews(request);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // OHLCV CHART DATA
  // ============================================================

  /// Get OHLCV (candlestick) data for a cryptocurrency
  ///
  /// [cryptoId] - Cryptocurrency ID (e.g., 'bitcoin')
  /// [vsCurrency] - Currency for prices (default: 'ngn')
  /// [days] - Number of days of data (e.g., 1, 7, 30, 90, 365)
  Future<GetOHLCVResponse> getOHLCV({
    required String cryptoId,
    String vsCurrency = 'ngn',
    int days = 1,
  }) async {
    // GetOHLCV is public at the gateway, but attaching auth is harmless and
    // keeps every Pro-Exchange market-data call uniform.
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetOHLCVRequest()
        ..cryptoId = cryptoId
        ..vsCurrency = vsCurrency
        ..days = days;
      return await _client.getOHLCV(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // ORDER BOOK & TRADES
  // ============================================================

  /// Order book — requires JWT auth (not in the gateway public allowlist).
  Future<GetOrderBookResponse> getOrderBook(String market) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetOrderBookRequest()..market = market;
      return await _client.getOrderBook(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  /// Recent trades — requires JWT auth (not in the gateway public allowlist).
  Future<GetRecentTradesResponse> getRecentTrades(String market) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetRecentTradesRequest()..market = market;
      return await _client.getRecentTrades(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // FEAR & GREED INDEX
  // ============================================================

  /// Fear & Greed index — requires JWT auth (not in the gateway public
  /// allowlist), so an unauthenticated call returns `Unauthenticated`.
  Future<GetFearGreedIndexResponse> getFearGreedIndex() async {
    final options = await _callOptionsHelper.withAuth();
    try {
      return await _client.getFearGreedIndex(GetFearGreedIndexRequest(),
          options: options);
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // PRICE ALERTS
  // ============================================================

  Future<CreatePriceAlertResponse> createPriceAlert({
    required String cryptoId,
    required double targetPrice,
    required String direction,
    String fiatCurrency = 'USD',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = CreatePriceAlertRequest()
        ..cryptoId = cryptoId
        ..targetPrice = targetPrice
        ..direction = direction
        ..fiatCurrency = fiatCurrency;
      return await _client.createPriceAlert(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  Future<GetPriceAlertsResponse> getPriceAlerts(
      {bool activeOnly = true}) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetPriceAlertsRequest()..activeOnly = activeOnly;
      return await _client.getPriceAlerts(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  Future<DeletePriceAlertResponse> deletePriceAlert(String alertId) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = DeletePriceAlertRequest()..alertId = alertId;
      return await _client.deletePriceAlert(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // Auto-orders (price-triggered trades)
  // ============================================================

  Future<CreateAutoOrderResponse> createAutoOrder({
    required String accountId,
    required String side, // "buy" | "sell"
    required String cryptoId,
    required String fiatCurrency,
    required String triggerDirection, // "above" | "below"
    required double targetPrice,
    required int amountMinor,
    required String transactionPin,
    String idempotencyKey = '',
    int expiresInSeconds = 0,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = CreateAutoOrderRequest()
        ..accountId = accountId
        ..side = side
        ..cryptoId = cryptoId
        ..fiatCurrency = fiatCurrency
        ..triggerDirection = triggerDirection
        ..targetPrice = targetPrice
        ..amountMinor = Int64(amountMinor)
        ..transactionPin = transactionPin
        ..idempotencyKey = idempotencyKey
        ..expiresInSeconds = Int64(expiresInSeconds);
      return await _client.createAutoOrder(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  Future<ListAutoOrdersResponse> listAutoOrders({String status = ''}) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = ListAutoOrdersRequest()..status = status;
      return await _client.listAutoOrders(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  Future<CancelAutoOrderResponse> cancelAutoOrder(String orderId) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = CancelAutoOrderRequest()..orderId = orderId;
      return await _client.cancelAutoOrder(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch published Learn & Earn lessons. Backed by the
  /// crypto_learn_lessons table (migration 031). Public read — no auth
  /// required, but we still attach standard call options so the gateway
  /// can log who fetched what.
  Future<GetLearnLessonsResponse> getLearnLessons(
      {String category = ''}) async {
    final options = await _callOptionsHelper.withAuth();
    try {
      final request = GetLearnLessonsRequest()..category = category;
      return await _client.getLearnLessons(request, options: options);
    } catch (e) {
      rethrow;
    }
  }

  /// Close the gRPC channel
  Future<void> close() async {
    await _channel.shutdown();
  }

  // ============================================================
  // PAY WITH CRYPTO
  // ============================================================

  /// What this customer may actually pay with.
  ///
  /// The SERVER decides — their holdings narrowed by the admin policy, with
  /// stablecoins first. The app never filters this itself: which coins may
  /// move money is an operator decision, and a client-side copy of that rule
  /// would drift the moment an asset is added or removed from the dashboard.
  ///
  /// An empty list is a legitimate answer and means "offer Buy crypto".
  Future<ListPayableAssetsResponse> listPayableAssets({
    String currency = 'NGN',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    return _client.listPayableAssets(
      ListPayableAssetsRequest()..currency = currency,
      options: options,
    );
  }

  /// Starts the conversion that funds an ALREADY-AUTHORISED payment.
  ///
  /// Called AFTER the payment exists, never before: core-payments records the
  /// transfer as awaiting_crypto_funding and returns its reference, and that
  /// reference is what this funds. A conversion started with no payment
  /// waiting for it would sell someone's crypto for an errand nothing tracks.
  ///
  /// [idempotencyKey] is the double-sell guard and must be STABLE across
  /// retries of the same payment — derive it from the payment reference, never
  /// a fresh uuid, or a retry opens a second conversion.
  Future<CreateFundedPaymentResponse> createFundedPayment({
    required String accountId,
    required String paymentReference,
    required Int64 requiredMinor,
    required String asset,
    required String idempotencyKey,
    String service = 'transfer',
    String currency = 'NGN',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    return _client.createFundedPayment(
      CreateFundedPaymentRequest()
        ..accountId = accountId
        ..service = service
        ..paymentReference = paymentReference
        ..currency = currency
        ..requiredMinor = requiredMinor
        ..asset = asset
        ..idempotencyKey = idempotencyKey,
      options: options,
    );
  }

  /// Where a funded payment has got to. `terminal` says stop polling;
  /// `reason` is written for the customer and shown verbatim.
  Future<GetFundedPaymentResponse> getFundedPayment(String id) async {
    final options = await _callOptionsHelper.withAuth();
    return _client.getFundedPayment(
      GetFundedPaymentRequest()..fundedPaymentId = id,
      options: options,
    );
  }
}
