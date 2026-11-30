part of 'crypto_grpc_client.dart';

/// Deposit routing: the standing "sell an arriving deposit and send the naira
/// to my bank" instruction.
///
/// Every refusal here is a gRPC error the caller must surface rather than
/// swallow — a customer who thinks they saved a payout destination and did not
/// will keep expecting money in their bank.
extension CryptoDepositRoutingCalls on CryptoGrpcClient {
  /// Reads the operator's policy and this customer's stored instructions
  /// together, so a screen can explain a refusal instead of just refusing.
  Future<GetDepositRoutingResponse> getDepositRouting() async {
    final options = await _callOptionsHelper.withAuth();
    // user_id is deliberately NOT sent. The server takes the identity from the
    // x-user-id metadata and REFUSES a body that names a different user, so
    // sending it adds a way to get a PermissionDenied and no capability.
    return _client.getDepositRouting(
      GetDepositRoutingRequest(),
      options: options,
    );
  }

  /// Switches an asset (or `*`, the customer's default) to keep-in-wallet.
  ///
  /// No PIN: this only ever stops money moving.
  Future<SetDepositRoutingPrefResponse> holdDepositsInWallet({
    required String currency,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = SetDepositRoutingPrefRequest()
      ..currency = currency
      ..mode = 'hold';
    return _client.setDepositRoutingPref(request, options: options);
  }

  /// Sells an arriving deposit and leaves the naira in the customer's own
  /// Lazervault account.
  ///
  /// NEEDS A PIN, unlike holdDepositsInWallet: this one SELLS their crypto.
  /// 'hold' is the only mode that needs none, because it does nothing. No
  /// destination, no transfer fee, no payout rail — it stops at the credit the
  /// sell already performs.
  Future<SetDepositRoutingPrefResponse> routeDepositsToLazervaultWallet({
    required String currency,
    required String transactionPin,
    String idempotencyKey = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = SetDepositRoutingPrefRequest()
      ..currency = currency
      ..mode = 'wallet'
      ..transactionPin = transactionPin
      ..idempotencyKey = idempotencyKey;
    return _client.setDepositRoutingPref(request, options: options);
  }

  /// Points an asset (or `*`) at a bank account the customer has linked.
  ///
  /// [transactionPin] may be a raw PIN or a pre-minted verification token; when
  /// it is a token, pass the same [idempotencyKey] it was minted against.
  Future<SetDepositRoutingPrefResponse> routeDepositsToLinkedAccount({
    required String currency,
    required String linkedAccountId,
    required String accountName,
    required String transactionPin,
    String idempotencyKey = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = SetDepositRoutingPrefRequest()
      ..currency = currency
      ..mode = 'bank'
      ..destinationKind = 'linked'
      ..linkedAccountId = linkedAccountId
      ..accountName = accountName
      ..transactionPin = transactionPin
      ..idempotencyKey = idempotencyKey;
    return _client.setDepositRoutingPref(request, options: options);
  }

  /// Points an asset (or `*`) at a bank account the customer typed.
  ///
  /// [accountName] must be the name a name enquiry resolved — the server
  /// refuses without it, because the name is the only evidence the account was
  /// ever resolved to a person. Available only while the operator's
  /// allow_unlinked_nuban switch is on; otherwise the server refuses with
  /// FAILED_PRECONDITION and the UI should offer linked accounts instead.
  Future<SetDepositRoutingPrefResponse> routeDepositsToTypedAccount({
    required String currency,
    required String bankCode,
    required String accountNumber,
    required String accountName,
    required String transactionPin,
    String idempotencyKey = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = SetDepositRoutingPrefRequest()
      ..currency = currency
      ..mode = 'bank'
      ..destinationKind = 'nuban'
      ..bankCode = bankCode
      ..accountNumber = accountNumber
      ..accountName = accountName
      ..transactionPin = transactionPin
      ..idempotencyKey = idempotencyKey;
    return _client.setDepositRoutingPref(request, options: options);
  }

  /// Removes a per-asset override so that asset follows the `*` default again.
  /// Removing `*` itself returns the customer to holding everything.
  Future<DeleteDepositRoutingPrefResponse> clearDepositRoutingPref({
    required String currency,
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = DeleteDepositRoutingPrefRequest()..currency = currency;
    return _client.deleteDepositRoutingPref(request, options: options);
  }

  /// The receipts: what happened to each routed deposit, newest first.
  Future<ListDepositRoutingsResponse> listDepositRoutings({
    int limit = 0,
    String status = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = ListDepositRoutingsRequest()
      ..limit = limit
      ..status = status;
    return _client.listDepositRoutings(request, options: options);
  }
}
