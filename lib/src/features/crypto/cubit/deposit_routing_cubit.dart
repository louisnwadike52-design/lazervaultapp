import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grpc/grpc.dart';

import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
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
        super(_seed());

  final CryptoGrpcClient _client;

  // ── STALE-WHILE-REVALIDATE cache (in memory, per user) ────────────────────
  //
  // The screen is rebuilt with a FRESH cubit every time it is opened, so
  // before this each open showed a spinner and re-fetched. We keep the last
  // good state, render it INSTANTLY on the next open (no loading state) and
  // revalidate in the background, swapping the UI silently when the fresh data
  // lands.
  //
  // MEMORY-ONLY AND PER-USER ON PURPOSE. It holds a customer's bank
  // destinations, so it must never outlive the process or reach another user
  // on a shared device: the id guard below refuses a cache that belongs to a
  // different signed-in user, and [forgetCache] drops it on sign-out. Not
  // persisted to disk for the same reason.
  static DepositRoutingState? _cachedState;
  static String? _cachedUserId;

  /// Drop the cache (call on sign-out / account switch). The id guard already
  /// makes a stale cache unreachable for a different user; this frees it.
  static void forgetCache() {
    _cachedState = null;
    _cachedUserId = null;
  }

  static String? _currentUserId() {
    try {
      return serviceLocator<AuthenticationCubit>().currentProfile?.user.id;
    } catch (_) {
      return null;
    }
  }

  /// The initial state: the last good one when it belongs to the current user,
  /// so the very first frame is already populated and no spinner flashes before
  /// [load] runs. Otherwise the empty initial state.
  static DepositRoutingState _seed() {
    final uid = _currentUserId();
    if (uid != null && uid == _cachedUserId && _cachedState != null) {
      // Drop any stale one-shot notice/error from the cached snapshot.
      return _cachedState!.copyWith(error: null, notice: null);
    }
    return const DepositRoutingState();
  }

  /// Remember the current state for the signed-in user, for the next open.
  void _cache() {
    final uid = _currentUserId();
    if (uid == null) return;
    _cachedUserId = uid;
    _cachedState = state.copyWith(error: null, notice: null);
  }

  /// Emits only while this cubit is alive.
  ///
  /// EVERY emit here follows an await, and the screen can be popped during any
  /// of them — the destination sheet and the PIN sheet alone are two chances.
  /// BlocProvider disposes the cubit on pop, and flutter_bloc's emit throws
  /// StateError once closed, so an unguarded emit surfaces as an unhandled
  /// async error AFTER the customer has left: no screen to show it on, and on
  /// the save path, after their PIN was accepted.
  ///
  /// One helper rather than a check at each site, so a method added later
  /// cannot forget it. The codebase convention (AccountVerificationCubit) is
  /// the same test, written per method.
  void _safeEmit(DepositRoutingState next) {
    if (isClosed) return;
    emit(next);
  }

  /// The currency token standing for "every asset I have not set
  /// individually". Must match repository.DepositRoutingGlobalCurrency.
  static const String globalCurrency = '*';

  Future<void> load({bool withReceipts = true}) async {
    if (isClosed) return;
    // SWR: only show the spinner on a truly COLD load (nothing to display yet).
    // When a populated state is already on screen — from the per-user cache or
    // a prior load — revalidate SILENTLY in the background and leave it up, so
    // re-opening the screen never flashes a loading state.
    final hadData = state.policy != null;
    if (!hadData) {
      _safeEmit(state.copyWith(status: DepositRoutingStatus.loading));
    }
    try {
      final res = await _client.getDepositRouting();
      // The coins the customer can receive, so the per-coin picker can list
      // them even under a non-enumerable policy. Non-fatal: a failed lookup
      // leaves the list empty and the section falls back to the deposit-sheet
      // path rather than failing the screen.
      var coins = state.availableCoins;
      try {
        final sa = await _client.getSupportedAssets(perPage: 200);
        coins = sa.assets
            .map((a) => a.symbol.trim().toLowerCase())
            .where((x) => x.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
      } catch (_) {
        // keep whatever we had; the picker degrades gracefully.
      }
      var next = state.copyWith(
        status: DepositRoutingStatus.ready,
        policy: res.policy,
        assetPrefs: res.assetPrefs.toList(),
        availableCoins: coins,
        // hasDefaultPref, not a null check on the field: a proto message field
        // that was never set reads back as a DEFAULT INSTANCE, not null, so
        // `res.defaultPref` is always non-null and testing it would make every
        // customer look as though they had configured a 'hold' instruction.
        defaultPref: res.hasDefaultPref() ? res.defaultPref : null,
        clearDefaultPref: !res.hasDefaultPref(),
      );
      _safeEmit(next);
      _cache();
      if (withReceipts) await refreshReceipts();
    } catch (e) {
      // A revalidation that fails must NOT tear down a screen already showing
      // good data — the customer keeps their last-known settings. Only a cold
      // load with nothing to show surfaces the failure.
      if (hadData) return;
      _safeEmit(state.copyWith(
        status: DepositRoutingStatus.failure,
        error: _readable(e, 'We could not load your deposit settings.'),
      ));
    }
  }

  /// The receipts are loaded separately and their failure is NOT the screen's
  /// failure: a customer must still be able to change where their deposits go
  /// when the history query is having a bad day.
  Future<void> refreshReceipts({int? limit}) async {
    if (isClosed) return;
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
      _safeEmit(state.copyWith(
        routings: page,
        receiptsLimit: want,
        moreReceipts: more,
        loadingMoreReceipts: false,
      ));
      _cache();
    } catch (_) {
      // Left silent on purpose: there is nothing for the customer to do about
      // it and the settings above are unaffected. The spinner is cleared, or
      // a failed "show more" would spin for ever.
      _safeEmit(state.copyWith(loadingMoreReceipts: false));
    }
  }

  /// Shows the next page of receipts.
  ///
  /// Grows the window rather than appending a page, because the list is small,
  /// strictly ordered and re-read on every save — a cursor would have to be
  /// invalidated on each of those and buys nothing at this size.
  Future<void> showMoreReceipts() async {
    if (state.loadingMoreReceipts || !state.moreReceipts) return;
    _safeEmit(state.copyWith(loadingMoreReceipts: true));
    await refreshReceipts(
      limit: state.receiptsLimit + DepositRoutingState.receiptsPageSize,
    );
  }

  /// Switches an asset — or the `*` default — back to keeping deposits in the
  /// crypto wallet. Takes no PIN: it only ever stops money moving.
  Future<void> holdInWallet(String currency) =>
      _write(() => _client.holdDepositsInWallet(currency: currency),
          currency: currency,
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
        currency: currency,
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
        currency: currency,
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
        currency: currency,
        notice: 'Deposits will be sold and sent to your bank.',
      );

  /// Removes a per-asset override so the asset follows the `*` default again.
  Future<void> clearAssetOverride(String currency) => _write(
        () => _client.clearDepositRoutingPref(currency: currency),
        currency: currency,
        notice: 'This coin now follows your default.',
      );

  Future<void> _write(
    Future<void> Function() call, {
    required String currency,
    String? notice,
  }) async {
    if (isClosed) return;
    if (state.saving) return; // a double-tap must not send two writes
    // savingCurrency drives the per-card loader: the spinner lands on the exact
    // coin ('*' = the every-coin default) the customer tapped, not the screen.
    _safeEmit(state.copyWith(saving: true, savingCurrency: currency));
    try {
      await call();
      // Re-read BEFORE reporting success, so what the customer is shown is
      // what the server now holds rather than what we asked for.
      await load(withReceipts: false);
      _safeEmit(state.copyWith(
          saving: false, clearSavingCurrency: true, notice: notice));
    } catch (e) {
      _safeEmit(state.copyWith(
        saving: false,
        clearSavingCurrency: true,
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
