import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grpc/grpc.dart';

import '../../../core/grpc/crypto_grpc_client.dart';
import 'deposit_routing_state.dart';

/// Drives the deposit-routing screen.
///
/// EVERY WRITE RE-READS. A save returns the row it wrote, but this refetches
/// instead of trusting that echo: the policy can have moved between the read
/// and the write (an operator turning the feature off, a cap filling up), and a
/// screen that renders the echo would keep showing a destination the server has
/// since stopped honouring. The same reason pay-settings/page.tsx awaits a
/// refetch rather than believing its own response.
class DepositRoutingCubit extends Cubit<DepositRoutingState> {
  DepositRoutingCubit({required CryptoGrpcClient client})
      : _client = client,
        super(const DepositRoutingState());

  final CryptoGrpcClient _client;

  /// The currency token standing for "every asset I have not set
  /// individually". Must match repository.DepositRoutingGlobalCurrency.
  static const String globalCurrency = '*';

  Future<void> load({bool withReceipts = true}) async {
    emit(state.copyWith(status: DepositRoutingStatus.loading));
    try {
      final res = await _client.getDepositRouting();
      var next = state.copyWith(
        status: DepositRoutingStatus.ready,
        policy: res.policy,
        assetPrefs: res.assetPrefs.toList(),
        // hasDefaultPref, not a null check on the field: a proto message field
        // that was never set reads back as a DEFAULT INSTANCE, not null, so
        // `res.defaultPref` is always non-null and testing it would make every
        // customer look as though they had configured a 'hold' instruction.
        defaultPref: res.hasDefaultPref() ? res.defaultPref : null,
        clearDefaultPref: !res.hasDefaultPref(),
      );
      emit(next);
      if (withReceipts) await refreshReceipts();
    } catch (e) {
      emit(state.copyWith(
        status: DepositRoutingStatus.failure,
        error: _readable(e, 'We could not load your deposit settings.'),
      ));
    }
  }

  /// The receipts are loaded separately and their failure is NOT the screen's
  /// failure: a customer must still be able to change where their deposits go
  /// when the history query is having a bad day.
  Future<void> refreshReceipts({int? limit}) async {
    final want = limit ?? state.receiptsLimit;
    try {
      // ASKED FOR ONE MORE THAN WE SHOW. That extra row is the whole
      // "is there more" signal, and it is computed from the RAW page before
      // anything is trimmed or merged — deriving it afterwards is how a list
      // silently stops, which is precisely how this app's transaction history
      // stopped at a date and was reported as missing transactions.
      final res = await _client.listDepositRoutings(limit: want + 1);
      final page = res.routings.toList();
      final more = page.length > want;
      if (more) page.removeRange(want, page.length);
      emit(state.copyWith(
        routings: page,
        receiptsLimit: want,
        moreReceipts: more,
        loadingMoreReceipts: false,
      ));
    } catch (_) {
      // Left silent on purpose: there is nothing for the customer to do about
      // it and the settings above are unaffected. The spinner is cleared, or
      // a failed "show more" would spin for ever.
      emit(state.copyWith(loadingMoreReceipts: false));
    }
  }

  /// Shows the next page of receipts.
  ///
  /// Grows the window rather than appending a page, because the list is small,
  /// strictly ordered and re-read on every save — a cursor would have to be
  /// invalidated on each of those and buys nothing at this size.
  Future<void> showMoreReceipts() async {
    if (state.loadingMoreReceipts || !state.moreReceipts) return;
    emit(state.copyWith(loadingMoreReceipts: true));
    await refreshReceipts(
      limit: state.receiptsLimit + DepositRoutingState.receiptsPageSize,
    );
  }

  /// Switches an asset — or the `*` default — back to keeping deposits in the
  /// crypto wallet. Takes no PIN: it only ever stops money moving.
  Future<void> holdInWallet(String currency) =>
      _write(() => _client.holdDepositsInWallet(currency: currency),
          notice: currency == globalCurrency
              ? 'Deposits will stay in your crypto wallet.'
              : 'Deposits of this coin will stay in your crypto wallet.');

  /// Sells an arriving deposit and keeps the naira in the Lazervault wallet.
  Future<void> routeToLazervaultWallet({
    required String currency,
    required String transactionPin,
  }) =>
      _write(
        () => _client.routeDepositsToLazervaultWallet(
          currency: currency,
          transactionPin: transactionPin,
        ),
        notice: 'Deposits will be sold into your Lazervault wallet.',
      );

  /// Points an asset — or `*` — at a bank the customer has linked.
  Future<void> routeToLinkedAccount({
    required String currency,
    required String linkedAccountId,
    required String accountName,
    required String transactionPin,
  }) =>
      _write(
        () => _client.routeDepositsToLinkedAccount(
          currency: currency,
          linkedAccountId: linkedAccountId,
          accountName: accountName,
          transactionPin: transactionPin,
        ),
        notice: 'Deposits will be sold and sent to your bank.',
      );

  /// Points an asset — or `*` — at an account number the customer typed.
  /// [accountName] must be the name a name enquiry resolved.
  Future<void> routeToTypedAccount({
    required String currency,
    required String bankCode,
    required String accountNumber,
    required String accountName,
    required String transactionPin,
  }) =>
      _write(
        () => _client.routeDepositsToTypedAccount(
          currency: currency,
          bankCode: bankCode,
          accountNumber: accountNumber,
          accountName: accountName,
          transactionPin: transactionPin,
        ),
        notice: 'Deposits will be sold and sent to your bank.',
      );

  /// Removes a per-asset override so the asset follows the `*` default again.
  Future<void> clearAssetOverride(String currency) => _write(
        () => _client.clearDepositRoutingPref(currency: currency),
        notice: 'This coin now follows your default.',
      );

  Future<void> _write(Future<void> Function() call, {String? notice}) async {
    if (state.saving) return; // a double-tap must not send two writes
    emit(state.copyWith(saving: true));
    try {
      await call();
      // Re-read BEFORE reporting success, so what the customer is shown is
      // what the server now holds rather than what we asked for.
      await load(withReceipts: false);
      emit(state.copyWith(saving: false, notice: notice));
    } catch (e) {
      emit(state.copyWith(
        saving: false,
        error: _readable(e, 'We could not save that. Please try again.'),
      ));
    }
  }

  /// Surfaces the SERVER's wording wherever there is one.
  ///
  /// crypto-service writes these refusals for the customer — "automatic
  /// payouts to a typed account number are not available. Choose a bank you
  /// have linked", "invalid transaction PIN" — and they say more than any
  /// generic sentence this screen could substitute. The fallback is used only
  /// for a transport failure, which has no message worth showing.
  String _readable(Object e, String fallback) {
    if (e is GrpcError) {
      final m = e.message?.trim() ?? '';
      if (m.isNotEmpty) return m;
    }
    return fallback;
  }
}
