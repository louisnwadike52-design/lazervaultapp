part of 'crypto_grpc_client.dart';

/// Saved send addresses: a per-user address book for the crypto send flow,
/// the crypto equivalent of a saved utility-bill payee. These calls only read
/// and write the address book; the real withdraw still runs its own address
/// and Quidax checks at send time, so nothing here authorises or moves money.
extension CryptoSavedAddressCalls on CryptoGrpcClient {
  /// Saves (or re-labels) an external destination. The server dedupes on
  /// coin+network+address+tag, so saving the same address twice just refreshes
  /// its label rather than adding a duplicate.
  Future<SaveCryptoAddressResponse> saveCryptoAddress({
    required String label,
    required String currency,
    required String network,
    required String address,
    String destinationTag = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = SaveCryptoAddressRequest()
      ..label = label
      ..currency = currency
      ..network = network
      ..address = address
      ..destinationTag = destinationTag;
    return _client.saveCryptoAddress(request, options: options);
  }

  /// Lists the current user's saved addresses, newest/most-used first.
  /// [currency] and [network] optionally narrow the list to one asset+chain
  /// so a send screen can show only the destinations valid for its coin.
  Future<GetSavedCryptoAddressesResponse> getSavedCryptoAddresses({
    String currency = '',
    String network = '',
  }) async {
    final options = await _callOptionsHelper.withAuth();
    final request = GetSavedCryptoAddressesRequest()
      ..currency = currency
      ..network = network;
    return _client.getSavedCryptoAddresses(request, options: options);
  }

  /// Removes a saved address by id.
  Future<DeleteSavedCryptoAddressResponse> deleteSavedCryptoAddress(
      String id) async {
    final options = await _callOptionsHelper.withAuth();
    final request = DeleteSavedCryptoAddressRequest()..id = id;
    return _client.deleteSavedCryptoAddress(request, options: options);
  }
}
