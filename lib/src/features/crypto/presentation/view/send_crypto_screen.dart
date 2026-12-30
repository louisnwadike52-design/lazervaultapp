import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lazervault/core/services/account_manager.dart';
import 'all_assets_screen.dart';
import 'package:lazervault/core/utils/currency_formatter.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/src/core/grpc/crypto_grpc_client.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/top_up_before_send_sheet.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/send_autobuy_breakdown.dart';
import 'package:lazervault/core/services/active_account_snapshot.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_config_cubit.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_cubit.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_state.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_withdraw_cubit.dart';
import 'package:lazervault/src/features/crypto/domain/entities/crypto_entity.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/crypto_asset_avatar.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/crypto_fiat_wallet_pill.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/crypto_flow_guidance.dart';
import 'package:lazervault/src/features/crypto/presentation/utils/crypto_address_validator.dart';
import 'package:lazervault/src/features/crypto/presentation/view/crypto_address_scanner_screen.dart';
import 'package:lazervault/src/features/crypto/presentation/view/send_crypto_receipt_screen.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/network_picker_sheet.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/crypto_kyc_gate.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/asset_network_badge.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/saved_crypto_address_sheet.dart';
import 'package:lazervault/core/widgets/save_beneficiary_controls.dart';
import 'package:lazervault/src/features/transaction_pin/mixins/transaction_pin_mixin.dart';
import 'package:lazervault/src/features/transaction_pin/services/transaction_pin_service.dart';
import 'package:lazervault/src/generated/crypto.pbgrpc.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import 'package:lazervault/src/features/recipients/presentation/widgets/unified_user_search_sheet.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import '../../domain/trade_precision.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';
part 'send_crypto_screen_widgets.dart';

// SendCryptoScreen (PR6) — single-screen send flow:
//   1. Pick asset (from user's holdings).
//   2. Pick network from the holding's `networks` list.
//   3. Enter recipient (address or Lazervault user_id for internal).
//   4. Enter amount + optional note/narration/destination tag.
//   5. PIN bottom sheet via TransactionPinMixin.
//   6. Submit → CryptoWithdrawCubit → receipt sheet.
//
// Server is the security boundary; client-side gating is purely UX (e.g. min
// order from CryptoConfigCubit). Network list comes from the holding's
// per-asset metadata, never hardcoded.

/// What the network cross-check sheet came back with. A plain bool could not
/// express "change it" — which is the action the user actually wants when the
/// warning names a chain they did not choose.
enum _NetworkCheckOutcome { confirmed, cancelled, change }

class SendCryptoScreen extends StatefulWidget {
  final CryptoHolding? preselectedHolding;

  const SendCryptoScreen({super.key, this.preselectedHolding});

  @override
  State<SendCryptoScreen> createState() => _SendCryptoScreenState();
}

class _SendCryptoScreenState extends State<SendCryptoScreen>
    with TransactionPinMixin {
  final _addressController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _narrationController = TextEditingController();
  final _destinationTagController = TextEditingController();
  final _networkController = TextEditingController();

  CryptoHolding? _selected;
  bool _isInternal = false;
  bool _isSubmitting = false;

  // Idempotency intent for the CURRENT form contents. Minted once (UUID v4) and
  // REUSED across retries so a timeout-then-retry short-circuits server-side to
  // the same withdrawal instead of firing a second irreversible send (the old
  // per-tap 'WD-<millis>-<sym>' id defeated the server's intent dedup entirely
  // and could even collide across users). Cleared whenever the user edits any
  // send-defining field (amount/recipient/network/asset) or a send completes,
  // so a NEW send never reuses a consumed intent.
  String? _pendingIntentId;
  String _claimIntentId() => _pendingIntentId ??= const Uuid().v4();
  void _invalidateIntent() => _pendingIntentId = null;

  // The amount field can be entered in FIAT or CRYPTO; the toggle flips the unit
  // and converts the current value so the trade size is preserved. Defaults to
  // crypto (send is quantity-first). Fiat entry needs a live price; when the
  // price is unknown the toggle is disabled and we stay in crypto.
  bool _amountInFiat = false;
  double get _typedAmount =>
      double.tryParse(_amountController.text.trim()) ?? 0.0;
  double get _priceOf => _selected?.currentPrice ?? 0.0;

  /// Our own send fee, formatted, or null when no fee is configured.
  ///
  /// Read from the ADMIN TUNABLES the server publishes (opFee['send']), so
  /// this is whatever an operator set and never a number written here. Two
  /// shapes, matching the server exactly:
  ///
  ///   percentage — charged in the SENT CRYPTO's units
  ///                (SendCryptoFeeMinor), so it shows in the asset.
  ///   fixed      — a flat ₦ fee debited from the fiat wallet
  ///                (SendFixedFiatMinor), so it shows in naira.
  ///
  /// Null for an internal Lazervault transfer and whenever the configured fee
  /// is zero — a permanent "₦0.00" row teaches people to stop reading it.
  String? _platformSendFeeLabel() {
    if (_isInternal && !_advancedOnNetwork) return null;
    final CryptoOpFee? f;
    try {
      f = GetIt.I<CryptoConfigCubit>().config.opFees['send'];
    } catch (_) {
      return null;
    }
    if (f == null) return null;

    if (f.mode == 'fixed') {
      if (f.fixedNgnMinor <= 0) return null;
      return '${CurrencySymbols.currentSymbol}'
          '${(f.fixedNgnMinor / 100.0).toStringAsFixed(2)}';
    }
    if (f.bps <= 0) return null;
    final qty = _cryptoAmount;
    if (qty <= 0) return null;
    // Proportional, in the asset — the same arithmetic the server applies to
    // the amount's minor units. The cap and floor are ₦-denominated and so
    // do not apply to a crypto-denominated fee.
    final fee = qty * (f.bps / 10000.0);
    if (fee <= 0) return null;
    return '${_trimNum(fee)} ${_selected?.cryptoSymbol.toUpperCase() ?? ''}';
  }

  // Fiat value of a holding's full balance (locale currency). Prefers the
  // server-computed totalValue; falls back to quantity × current price.
  double _fiatBalanceOf(CryptoHolding h) =>
      h.totalValue > 0 ? h.totalValue : h.quantity * h.currentPrice;
  // The crypto quantity being sent, whichever unit was typed.
  double get _cryptoAmount => _amountInFiat
      ? (_priceOf > 0 ? _typedAmount / _priceOf : 0.0)
      : _typedAmount;
  // The fiat value of the send, whichever unit was typed.
  double get _fiatAmount =>
      _amountInFiat ? _typedAmount : _typedAmount * _priceOf;

  void _toggleAmountUnit() {
    final price = _priceOf;
    if (price <= 0) return; // no rate → can't convert; stay in crypto
    final typed = _typedAmount;
    setState(() {
      if (_amountInFiat) {
        _amountController.text = typed > 0 ? _trimNum(typed / price) : '';
      } else {
        _amountController.text =
            typed > 0 ? (typed * price).toStringAsFixed(2) : '';
      }
      _amountInFiat = !_amountInFiat;
    });
  }

  // Selected Lazervault recipient (internal / user-to-user send). When set, the
  // send routes as a free/instant INTERNAL Quidax transfer — the server
  // resolves the recipient's sub-account from _recipientUserId (no address, no
  // network). External-address sends leave these null and use _addressController.
  String? _recipientUserId;
  String? _recipientUsername;
  String? _recipientDisplay;

  // Advanced (internal mode): when true, send to the recipient's on-network
  // deposit address on the selected chain instead of the default free/instant
  // internal transfer. The address is resolved server-side at send time.
  bool _advancedOnNetwork = false;

  /// Single entry point for the "send on a specific network" switch.
  ///
  /// OFF is the default and the right one for a Lazervault-to-Lazervault send:
  /// both sides are on our system, so we resolve the rail ourselves and the
  /// transfer is instant and free. Turning it on is an explicit request to pin
  /// a chain, and only then does the wrong-network warning make sense.
  void _setAdvancedOnNetwork(bool v) {
    setState(() => _advancedOnNetwork = v);
    if (v) _resolveAdvancedRecipientAddress();
  }

  // Network catalogue (dropdown sourced from GetSupportedAssetNetworks). Loaded
  // once per asset; filtered to withdraw-enabled networks. Falls back to the
  // free-text field when the asset has no configured networks.
  List<QuidaxAssetNetwork> _networks = const [];
  String? _selectedNetwork;
  bool _loadingNetworks = false;

  // Inline validation error for the external destination address, keyed to the
  // currently-selected network. Null when the address is empty or plausible.
  String? _addressError;

  // Saved-address book state. _savingAddress gates the save toggle while the
  // RPC is in flight; _addressSaved reflects a just-saved address so the toggle
  // reads back as done. Both reset whenever the address text changes, since a
  // changed address is a different destination that has not been saved.
  bool _savingAddress = false;
  bool _addressSaved = false;

  // Snapshot of the last submitted send, used to build the receipt screen once
  // the cubit reports Processing / Completed.
  _SentDetails? _lastSent;
  bool _receiptShown = false;

  CryptoGrpcClient get _client => GetIt.I<CryptoGrpcClient>();

  @override
  ITransactionPinService get transactionPinService =>
      GetIt.I<ITransactionPinService>();

  @override
  void initState() {
    super.initState();
    _selected = widget.preselectedHolding;
    // Quidax-as-source-of-truth: refresh holdings from the backend
    // (which itself overlays Quidax-live balances) on every mount,
    // so a deposit that landed on the user's Quidax sub-account from
    // an external wallet shows up here immediately. Without this the
    // screen could read a stale CryptoCubit snapshot from the last
    // landing-page load and miss assets the user can legitimately
    // send.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      context.read<CryptoCubit>().refreshHoldingsLive();
    });
    if (_selected != null) _loadNetworks();
    // Any edit to the send-defining fields voids the pending idempotency
    // intent: a retry after an edit is a NEW send, not a replay.
    _amountController.addListener(_invalidateIntent);
    _addressController.addListener(_invalidateIntent);
    _networkController.addListener(_invalidateIntent);
    // Auto-select the network matching a pasted address's format (the user
    // can still change it manually — the dropdown stays enabled).
    _addressController.addListener(_autoDetectNetwork);
  }

  /// True when the current network selection came from address-format
  /// detection (drives the "auto-detected" hint under the selector).
  bool _networkAutoDetected = false;

  /// Infer the network slug from an address's FORMAT, constrained to this
  /// asset's withdraw-enabled networks. Null when ambiguous or unrecognized —
  /// never guesses across look-alike chains.
  String? _inferNetworkFromAddress(String raw) {
    final a = raw.trim();
    if (a.length < 20 || _networks.isEmpty) return null;
    bool has(String slug) => _networks.any((n) => n.network == slug);
    final evm = RegExp(r'^0x[0-9a-fA-F]{40}$');
    if (evm.hasMatch(a)) {
      // A 0x address is valid on EVERY EVM chain. Auto-pick only when the
      // asset offers exactly one EVM network; otherwise prefer its default
      // network if that default is EVM — else leave the choice to the user.
      const evmNets = [
        'erc20',
        'bep20',
        'polygon',
        'arbitrum',
        'optimism',
        'celo',
        'base',
        'lisk',
        'avax',
        'espace',
        'zksync',
      ];
      final avail = evmNets.where(has).toList();
      if (avail.length == 1) return avail.first;
      if (avail.isEmpty) return null;
      final def = _networks.firstWhere((n) => n.isDefault,
          orElse: () => _networks.first);
      return avail.contains(def.network) ? def.network : null;
    }
    if (RegExp(r'^T[1-9A-HJ-NP-Za-km-z]{33}$').hasMatch(a) && has('trc20')) {
      return 'trc20';
    }
    if ((a.startsWith('bc1') ||
            RegExp(r'^[13][1-9A-HJ-NP-Za-km-z]{25,39}$').hasMatch(a)) &&
        has('btc')) {
      return 'btc';
    }
    if (RegExp(r'^r[1-9A-HJ-NP-Za-km-z]{24,34}$').hasMatch(a) && has('xrp')) {
      return 'xrp';
    }
    if ((a.startsWith('EQ') || a.startsWith('UQ')) && has('ton')) return 'ton';
    if ((a.startsWith('ltc1') ||
            RegExp(r'^[LM][1-9A-HJ-NP-Za-km-z]{25,39}$').hasMatch(a)) &&
        has('ltc')) {
      return 'ltc';
    }
    if (RegExp(r'^[1-9A-HJ-NP-Za-km-z]{32,44}$').hasMatch(a)) {
      if (has('solana')) return 'solana';
      if (has('sol')) return 'sol';
    }
    return null;
  }

  void _autoDetectNetwork() {
    if (_isInternal || _networks.isEmpty) return;
    final inferred = _inferNetworkFromAddress(_addressController.text);
    if (inferred != null && inferred != _selectedNetwork) {
      setState(() {
        _selectedNetwork = inferred;
        _networkAutoDetected = true;
      });
    }
  }

  /// Load the withdraw-enabled network catalogue for the selected asset from
  /// GetSupportedAssetNetworks. Picks the `is_default` network (or the first
  /// withdraw-enabled one). On failure/empty the selector falls back to a
  /// free-text field so the user is never blocked.
  Future<void> _loadNetworks() async {
    final sym = _selected?.cryptoSymbol.toLowerCase();
    if (sym == null || sym.isEmpty) return;
    setState(() => _loadingNetworks = true);
    try {
      final resp = await _client.getSupportedAssetNetworks(currency: sym);
      final withdrawable =
          resp.networks.where((n) => n.withdrawEnabled).toList();
      String? def;
      if (withdrawable.isNotEmpty) {
        final d = withdrawable.firstWhere((n) => n.isDefault,
            orElse: () => withdrawable.first);
        def = d.network;
      }
      if (!mounted) return;
      setState(() {
        _networks = withdrawable;
        _selectedNetwork = def;
      });
    } catch (_) {
      // Leave _networks empty → the free-text fallback field renders.
    } finally {
      if (mounted) setState(() => _loadingNetworks = false);
    }
  }

  /// Resolve the network string to submit: empty for an ordinary internal
  /// transfer; the dropdown selection when networks are configured; otherwise
  /// the free-text fallback field.
  String _networkValue() {
    // An ordinary internal send carries NO network — the recipient is paid at
    // whichever deposit address they already hold.
    //
    // But "Send on a specific network" is an explicit request to pin one, and
    // this returned '' for it too. The submit guard reads the same function,
    // so every internal send with that toggle on was refused with "Pick a
    // network to send on" — while the chosen network was displayed in the card
    // directly above the button. The toggle could not be satisfied at all.
    if (_isInternal && !_advancedOnNetwork) return '';
    if (_networks.isNotEmpty) return _selectedNetwork ?? '';
    return _networkController.text.trim();
  }

  /// Human label for the currently-selected network (for the review sheet).
  String _networkLabel() {
    final net = _networkValue();
    if (net.isEmpty) return 'Default';
    final match = _networks.where((n) => n.network == net);
    if (match.isNotEmpty && match.first.networkName.isNotEmpty) {
      return '${match.first.networkName} (${net.toUpperCase()})';
    }
    return net.toUpperCase();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _narrationController.dispose();
    _destinationTagController.dispose();
    _networkController.dispose();
    super.dispose();
  }

  int _toMinor(double major) {
    // QUANTISE FIRST — send's chokepoint, the equivalent of what
    // runSwapFlow does for buy/sell/swap (send does not go through it; it
    // runs via crypto_withdraw_cubit).
    //
    // The backend truncates the amount to quidax.CurrencyDecimals before the
    // provider call, so an un-quantised send quotes and confirms a figure it
    // will then shrink — the same shape as the reported sell. Flooring can
    // only leave sub-precision dust behind, never over-send.
    major = floorToOrderPrecision(major, _selected?.cryptoSymbol ?? 'usdt');
    try {
      return GetIt.I<CryptoConfigCubit>().config.toMinorUnits(
            major,
            _selected?.cryptoSymbol ?? 'usdt',
          );
    } catch (_) {
      // Fallback when the cubit isn't registered (tests). Mirror the backend
      // ledger scale (quidax.LedgerMinorUnitDecimals): fiat=2, 6-dp stables=6,
      // every other coin=8 — a flat 1e8 would under/over-scale usdt & fiat.
      final s = (_selected?.cryptoSymbol ?? 'usdt').toLowerCase();
      final dp = const {
            'ngn': 2,
            'ghs': 2,
            'usd': 2,
            'usdt': 6,
            'usdc': 6,
            'qdx': 6
          }[s] ??
          8;
      return (major * math.pow(10, dp)).round();
    }
  }

  /// Releases the send re-entrancy claim taken synchronously at the top of
  /// _onSend + refreshes the CTA busy state. Called on every early-return
  /// validation path so a rejected send never leaves the button frozen.
  void _releaseSend() {
    if (mounted) {
      setState(() => _isSubmitting = false);
    } else {
      _isSubmitting = false;
    }
  }

  /// Blocking network confirmation for ON-CHAIN sends.
  ///
  /// Loops: "Change network" opens the picker and re-asks about whatever was
  /// chosen, so the user can correct the chain from the warning itself. It
  /// used to offer only "Go back", which dropped them on the form with no
  /// indication of what to do next — and on the internal path the picker is
  /// behind a toggle they had already set, so the only visible action was the
  /// one that cancelled the send.
  ///
  /// Returns true only on an explicit confirmation of the final network.
  Future<bool> _confirmNetworkCrossCheck(String network, String token) async {
    var net = network;
    // Bounded: each pass needs a fresh user decision, and the cap stops a
    // pathological loop from pinning the UI if the picker ever returns
    // instantly.
    for (var pass = 0; pass < 10; pass++) {
      final outcome = await _askNetworkCrossCheck(net, token);
      switch (outcome) {
        case _NetworkCheckOutcome.confirmed:
          return true;
        case _NetworkCheckOutcome.cancelled:
          return false;
        case _NetworkCheckOutcome.change:
          await _pickSendNetwork();
          if (!mounted) return false;
          final next = _networkValue();
          // Picker dismissed without a choice — ask again about the same
          // network rather than silently proceeding on it.
          if (next.isNotEmpty) net = next;
      }
    }
    return false;
  }

  Future<_NetworkCheckOutcome> _askNetworkCrossCheck(
      String network, String token) async {
    final net = network.toUpperCase();
    final canChange = _networks.length > 1;
    final res = await showAppBottomSheet<_NetworkCheckOutcome>(
      context: context,
      isDismissible: false,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 28.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.warning_amber_rounded,
                color: const Color(0xFFF59E0B), size: 40.sp),
            SizedBox(height: 12.h),
            Text('Sending $token on $net',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            SizedBox(height: 8.h),
            Text(
              'Crypto sent on the wrong network is lost forever and cannot be '
              'recovered by anyone. Double-check that the recipient\'s wallet '
              'or exchange accepts $token on the $net network.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  color: Colors.white.withValues(alpha: 0.65),
                  height: 1.45),
            ),
            SizedBox(height: 20.h),
            // Offered only when there is another chain to move to. With a
            // single withdraw-enabled network the button would open a picker
            // containing the one network already selected.
            if (canChange) ...[
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  key: const Key('change_send_network'),
                  onPressed: () =>
                      Navigator.of(ctx).pop(_NetworkCheckOutcome.change),
                  icon: Icon(Icons.swap_horiz_rounded,
                      size: 18.sp, color: const Color(0xFF7C5CFF)),
                  label: Text('Change network',
                      style: GoogleFonts.inter(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF7C5CFF))),
                ),
              ),
              SizedBox(height: 4.h),
            ],
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.of(ctx).pop(_NetworkCheckOutcome.cancelled),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side:
                        BorderSide(color: Colors.white.withValues(alpha: 0.22)),
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                  ),
                  child: const Text('Go back'),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(ctx).pop(_NetworkCheckOutcome.confirmed),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C5CFF),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                  ),
                  child: Text('Yes, it\'s $net'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
    // Dismissal is not consent for an irreversible on-chain send.
    return res ?? _NetworkCheckOutcome.cancelled;
  }

  /// Modal (not a toast) for network-incompatibility on the advanced internal
  /// path — the user needs to actually read this and pick another network.
  void _showNetworkIssueSheet(String title, String message) {
    showAppBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 28.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.link_off_rounded,
                color: const Color(0xFFEF4444), size: 38.sp),
            SizedBox(height: 12.h),
            Text(title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            SizedBox(height: 8.h),
            Text(message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    color: Colors.white.withValues(alpha: 0.65),
                    height: 1.45)),
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C5CFF),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 13.h),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              child: const Text('Choose another network'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSend() async {
    if (_selected == null || _isSubmitting) return;
    // Claim SYNCHRONOUSLY to close the double-tap window: _isSubmitting was
    // previously only set (line ~304) AFTER the KYC gate + validation awaits, so
    // two fast taps both passed the guard above and drove two independent
    // withdrawals (the send cubit mints a fresh intentId per call). Every early
    // return below releases it via _releaseSend().
    _isSubmitting = true;
    // Preventive KYC gate — sending crypto out is a regulated money movement.
    if (!await ensureCryptoTradeAllowed(context, operation: 'send crypto')) {
      _releaseSend();
      return;
    }
    if (!mounted) return;
    // Always resolve to the CRYPTO quantity, regardless of whether the user
    // typed fiat or crypto — the withdraw + balance check are crypto-denominated.
    final amount = _cryptoAmount;
    if (amount <= 0) {
      _toast('Enter a valid amount');
      _releaseSend();
      return;
    }
    // SHORT, NOT STUCK. The naira to buy the difference is usually sitting in
    // the wallet. Two ways to handle it:
    //   • ONE-PIN auto top-up (when enabled for this user): carry consent to the
    //     single send below; the BACKEND buys the shortfall from naira and sends
    //     once the coin is delivered — no client-side buy, no second PIN. The
    //     review sheet shows the top-up cost first.
    //   • Legacy two-PIN top-up: buy on the client with its own PIN, wait for the
    //     coin to land, then resume the send.
    // The two paths are mutually exclusive and must never both run.
    var autoFund = false;
    if (amount > _selected!.quantity) {
      final auth = context.read<AuthenticationCubit>();
      final sendAutobuyOn = FeatureFlags.cryptoSendAutobuyAvailable(
        email: auth.currentProfile?.user.email,
        userId: auth.currentProfile?.user.id,
      );
      if (sendAutobuyOn) {
        // One action, one PIN. The server refuses auto-fund for a user it has
        // not enabled, in which case the send falls back to the normal
        // insufficient-balance validation — so forcing this true gains nothing.
        autoFund = true;
      } else {
        // The purchase is a SEPARATE authorisation with its own PIN, and the
        // send only resumes once the coin has actually landed. If anything goes
        // wrong the customer is left holding either their naira or their
        // crypto; there is no in-between state for a worker to clean up.
        final bought = await _offerTopUp(amount);
        if (!mounted) return;
        if (!bought) {
          _releaseSend();
          return;
        }
        // Re-read the holding rather than assuming the fill. The sheet only
        // returns true once the asset is there, but the amount delivered is the
        // exchange's, not ours, and a send over the new balance must still be
        // refused rather than attempted.
        await _refreshHoldings();
        if (!mounted) {
          _releaseSend();
          return;
        }
        if (amount > _selected!.quantity) {
          _toast('Your ${_selected!.cryptoSymbol.toUpperCase()} is still '
              'settling. Try the send again in a moment.');
          _releaseSend();
          return;
        }
      }
    }
    // Quidax minimum: the crypto amount must clear Quidax's floor (from
    // GetCryptoConfig — Quidax /markets minimum_order_size + the ~$1 notional).
    // Validated BEFORE the confirm/tx-PIN sheet, mirroring buy/sell/swap, so a
    // sub-min send never reaches Quidax (which would debit the sub then reject).
    try {
      final cfg = GetIt.I<CryptoConfigCubit>().config;
      final sym = _selected!.cryptoSymbol.toLowerCase();
      final minMinor = cfg.minOrderFor(sym);
      if (minMinor != null && minMinor > 0) {
        final minCrypto = minMinor / math.pow(10, cfg.decimalsFor(sym));
        if (amount < minCrypto) {
          // Speak both units when the price is known — the user may be
          // typing in fiat mode and a crypto-only floor reads as noise.
          final minFiat = _priceOf > 0 ? minCrypto * _priceOf : 0.0;
          _toast('Minimum is $minCrypto ${sym.toUpperCase()}'
              '${minFiat > 0 ? ' (≈ ${CurrencySymbols.currentSymbol}${minFiat.toStringAsFixed(2)})' : ''}');
          _releaseSend();
          return;
        }
      }
    } catch (_) {}
    // Validate the recipient (display string used in review/receipt).
    final String recipient;
    if (_isInternal) {
      if ((_recipientUserId ?? '').isEmpty) {
        _toast('Select a Lazervault recipient');
        _releaseSend();
        return;
      }
      recipient = _recipientDisplay ?? _recipientUsername ?? 'Lazervault user';
      if (_advancedOnNetwork && _networkValue().isEmpty) {
        _toast('Pick a network to send on');
        _releaseSend();
        return;
      }
    } else {
      recipient = _addressController.text.trim();
      if (recipient.isEmpty) {
        _toast('Enter a destination address');
        _releaseSend();
        return;
      }
      // An EXTERNAL (coin_address) send MUST carry a network. When the asset has
      // no configured networks the picker falls back to a free-text field; if it
      // is left blank validateCryptoAddress(network:'') fails OPEN (returns null),
      // silently disabling the wrong-chain guard and letting the send go to
      // Quidax's default chain — an irreversible mis-send. Require a network.
      if (_networkValue().isEmpty) {
        _toast('Select the network to send on');
        _releaseSend();
        return;
      }
      // Client-side address validation (mirrors the server) — catches the
      // catastrophic wrong-chain paste before we ever submit.
      final addrErr = validateCryptoAddress(
        network: _networkValue(),
        address: recipient,
      );
      if (addrErr != null) {
        setState(() => _addressError = addrErr);
        _toast(addrErr);
        _releaseSend();
        return;
      }
    }

    final accountId = _resolveAccountId();
    if (accountId == null) {
      _toast('No active account. Add one to continue.');
      _releaseSend();
      return;
    }

    // ON-CHAIN cross-check: a deliberate, blocking confirm of the NETWORK
    // before any money step. Wrong-network sends are irreversible — inline
    // validation catches structurally-wrong addresses, but an EVM address is
    // valid on every EVM chain, so only the user can confirm the recipient's
    // side actually receives on this network.
    if (!_isInternal || _advancedOnNetwork) {
      final okNet = await _confirmNetworkCrossCheck(
        _networkValue(),
        _selected!.cryptoSymbol.toUpperCase(),
      );
      if (!mounted) return;
      if (!okNet) {
        _releaseSend();
        return;
      }
    }

    setState(() => _isSubmitting = true);

    // Compute the on-wire routing:
    //  • internal + advanced → resolve the recipient's on-network deposit
    //    address and send it as a normal coin_address (recipient_user_id kept
    //    for audit).
    //  • internal (default) → recipient_user_id + empty fund_uid → the server
    //    does a free/instant Quidax sub→sub transfer (no network).
    //  • external → the pasted on-chain address.
    final String recipientType;
    final String fundUid;
    final String sendNetwork;
    if (_isInternal && _advancedOnNetwork) {
      final net = _networkValue();
      try {
        // The backend provisions the recipient's sub-account AND the
        // (currency, network) deposit address on demand — a first-ever send
        // to this recipient may return an address that is still GENERATING.
        // Address creation normally completes within seconds, so retry the
        // resolve briefly before giving up instead of bouncing the user.
        var address = '';
        for (var attempt = 0; attempt < 3; attempt++) {
          if (attempt > 0) {
            await Future<void>.delayed(const Duration(seconds: 2));
            if (!mounted) return;
          }
          final res = await _client.resolveRecipientWallet(
            recipientUserId: _recipientUserId!,
            currency: _selected!.cryptoSymbol.toLowerCase(),
            network: net,
          );
          if (!mounted) return;
          address = res.address;
          if (address.isNotEmpty) break;
        }
        if (address.isEmpty) {
          setState(() => _isSubmitting = false);
          _showNetworkIssueSheet(
              'Wallet still being set up',
              'The recipient\'s ${net.toUpperCase()} address is still being '
                  'created. Try again in a moment, or use the default '
                  'Lazervault transfer (no network), which is instant and free.');
          return;
        }
        recipientType = 'coin_address';
        fundUid = address;
        sendNetwork = net;
      } catch (e) {
        if (mounted) setState(() => _isSubmitting = false);
        // Surface the server's specific reason when it sent one (recipient
        // can't receive on this network / not set up yet / transient) —
        // claiming "network not supported" for every failure was misleading.
        final serverMsg = e is GrpcError ? (e.message ?? '') : '';
        _showNetworkIssueSheet(
            'Couldn\'t resolve recipient\'s wallet',
            serverMsg.isNotEmpty
                ? '$serverMsg\n\nThe default Lazervault transfer (no network) '
                    'is always instant and free.'
                : 'The recipient\'s wallet doesn\'t accept ${_selected!.cryptoSymbol.toUpperCase()} '
                    'on ${_networkValue().toUpperCase()}. Choose a network their '
                    'wallet supports, the default Lazervault transfer (no network) '
                    'is always instant and free.');
        return;
      }
    } else if (_isInternal) {
      recipientType = 'internal';
      fundUid = '';
      sendNetwork = '';
    } else {
      recipientType = 'coin_address';
      fundUid = _addressController.text.trim();
      sendNetwork = _networkValue();
    }

    // Review sheet FIRST (mirrors the buy/sell/swap quote sheet): the user
    // reviews the send details, then entering the PIN finalizes. Send has no
    // Quidax rate quote, so this is a plain summary rather than a timed quote.
    final confirmed = await _showSendReviewSheet(amount, recipient);
    if (confirmed != true || !mounted) {
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    // PRE-PIN naira check. A send larger than the held balance auto-buys the
    // difference from the naira wallet, and the backend refuses an under-funded
    // top-up (insufficient_funds). Catch the clear shortfall HERE — before the
    // PIN — so the customer gets an actionable message instead of authorising a
    // send that fails at submit. Indicative (held-price × shortfall, no fee
    // buffer): the backend stays the authority on the exact figure, so this only
    // blocks the unambiguous "balance can't cover it" case and never a borderline
    // one it would actually accept.
    final heldCoin = _selected?.quantity ?? 0;
    final shortfallCoin = amount - heldCoin;
    if (shortfallCoin > 0 && _priceOf > 0) {
      // Resolve the funding account with the ASYNC accessor. The synchronous
      // one returns null until the account-cards summary has loaded, and
      // coercing that null to ₦0 would FALSE-BLOCK a customer who actually has
      // ample naira. An unresolved balance is UNKNOWN, not zero: fail open and
      // let the backend be the authority (mirrors confirm_crypto_payment.dart).
      final snap = await ensureActiveAccountSnapshot();
      if (!mounted) return;
      // The top-up is always bought from the NAIRA wallet. Only pre-check when
      // the balance we can read is a naira one; if the active account is a
      // foreign-currency wallet (or unknown), its balance is not comparable to
      // a naira top-up cost, so skip rather than compare across currencies —
      // the backend still refuses a genuinely under-funded top-up at submit.
      final isNaira = (snap?.currency ?? 'NGN').toUpperCase() == 'NGN';
      final nairaBalance = snap?.balanceMajor;
      if (isNaira && nairaBalance != null) {
        final topUpNaira = shortfallCoin * _priceOf;
        if (nairaBalance < topUpNaira) {
          if (mounted) setState(() => _isSubmitting = false);
          _showNetworkIssueSheet(
            'Not enough naira for the top-up',
            'Sending ${amount.toStringAsFixed(6)} '
                '${_selected!.cryptoSymbol.toUpperCase()} buys about '
                '${CurrencySymbols.currentSymbol}${topUpNaira.toStringAsFixed(2)} '
                'from your naira wallet to cover what you don\'t already hold, '
                'but your balance is ${CurrencySymbols.currentSymbol}'
                '${nairaBalance.toStringAsFixed(2)}. Add naira, or send a '
                'smaller amount.');
          return;
        }
      }
    }

    final intentId = _claimIntentId();
    final cubit = context.read<CryptoWithdrawCubit>();

    // PIN bottom-sheet. onPinValidated callback runs the saga. The mixin
    // keeps the sheet open through the processing phase; we explicitly
    // disable the built-in processing phase (showProcessingPhase: false) so
    // the bloc listener can show our own receipt sheet on terminal state.
    await validateTransactionPin(
      context: context,
      transactionId: intentId,
      transactionType: 'crypto_send',
      amount: amount,
      currency: _selected!.cryptoSymbol.toUpperCase(),
      title: 'Confirm Send',
      // The PIN sheet is the LAST thing shown before money moves, and it was
      // the only screen in the flow with no naira anywhere — its big figure
      // renders as "USDC1.00" from `amount`+`currency`. Carrying the fiat
      // value in the message means the number the user is authorising is
      // legible in the currency they think in, at the exact moment they
      // commit.
      message: _fiatAmount > 0
          ? 'Send ${amount.toStringAsFixed(6)} '
              '${_selected!.cryptoSymbol.toUpperCase()}'
              '  ·  ≈ ${CurrencySymbols.currentSymbol}'
              '${_fiatAmount.toStringAsFixed(2)}'
          : 'Send ${amount.toStringAsFixed(6)} ${_selected!.cryptoSymbol.toUpperCase()}',
      showProcessingPhase: false,
      onPinValidated: (verificationToken) async {
        if (!mounted) return;
        // Snapshot the submitted send so the receipt screen can render the
        // crypto amount / recipient / network without re-reading the form.
        _lastSent = _SentDetails(
          amount: amount,
          symbol: _selected!.cryptoSymbol.toUpperCase(),
          recipient: recipient,
          network: sendNetwork,
          note: _noteController.text.trim(),
          narration: _narrationController.text.trim(),
          isInternal: _isInternal,
        );
        _receiptShown = false;
        await cubit.submit(
          accountId: accountId,
          recipientType: recipientType,
          currency: _selected!.cryptoSymbol,
          amountMinor: _toMinor(amount),
          fundUid: fundUid,
          network: sendNetwork,
          destinationTag: _destinationTagController.text.trim(),
          transactionNote: _noteController.text.trim(),
          narration: _narrationController.text.trim(),
          // Keep the recipient user id for audit on BOTH internal paths
          // (default sub→sub and advanced on-network address).
          recipientUserId: _isInternal ? (_recipientUserId ?? '') : '',
          recipientUsername: _isInternal ? (_recipientUsername ?? '') : '',
          // Server-side PIN gate: the saga now REJECTS sends without a PIN /
          // verification token (send was the only irreversible money path
          // that skipped it). Every other crypto flow already forwards this.
          transactionPin: verificationToken,
          // MUST be the same id the PIN sheet minted the token against — the
          // saga validates token↔client_intent_id as a pair.
          clientIntentId: intentId,
          // One-PIN auto top-up consent: when the held balance is short, the
          // backend buys the shortfall from naira and sends on delivery. Only
          // ever true after the review sheet showed the top-up cost; the server
          // still refuses it unless the feature is enabled for the user.
          autoFund: autoFund,
        );
      },
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    // Navigate to the receipt NOW that the PIN sheet has closed. cubit.submit
    // was awaited inside onPinValidated, so the terminal state is already set.
    // Navigating from the BlocConsumer listener instead raced the still-open
    // PIN modal (receipt landed under it / got popped when the sheet closed).
    final st = context.read<CryptoWithdrawCubit>().state;
    if (st is CryptoWithdrawProcessing || st is CryptoWithdrawCompleted) {
      _openReceipt(st);
    }
  }

  /// Review-before-PIN sheet. Shows the send summary and returns `true` when
  /// the user taps Confirm (proceed to PIN), `false`/`null` on cancel/dismiss.
  Future<bool?> _showSendReviewSheet(double amount, String recipient) {
    final symbol = _selected!.cryptoSymbol.toUpperCase();
    final networkLabel = _networkLabel();
    final note = _noteController.text.trim();
    return showAppBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Material(
          color: const Color(0xFF0A0A0A),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Confirm Send',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _reviewRow('Asset', symbol),
                // Amount in BOTH units.
                //
                // "1.000000 USDC" alone asks the user to authorise a transfer
                // whose value they cannot see — six decimal places of a token
                // is not a sum anyone holds in their head. Their balance, the
                // amount field above and every other screen in the app are in
                // naira, so the review that precedes the PIN must be too.
                //
                // The crypto figure stays FIRST and exact: it is what actually
                // moves on-chain, and the fiat line is an approximation of it
                // at the current rate, not a second instruction.
                _reviewRow(
                  'Amount',
                  _fiatAmount > 0
                      ? '${amount.toStringAsFixed(6)} $symbol'
                          '  ·  ≈ ${CurrencySymbols.currentSymbol}'
                          '${_fiatAmount.toStringAsFixed(2)}'
                      : '${amount.toStringAsFixed(6)} $symbol',
                ),
                // TOP-UP DISCLOSURE. Reaching this sheet with the amount still
                // over the holding means the one-PIN auto top-up path (the
                // two-PIN path refreshes to a covering balance before here). The
                // customer is about to spend naira to buy the shortfall, so the
                // cost is shown BEFORE the single PIN — the exact figure is the
                // market's at execution, hence "approx".
                ..._buildTopUpReviewRows(amount, symbol),
                _reviewRow(_isInternal ? 'To (Lazervault)' : 'To', recipient),
                // Show the network for external sends AND advanced on-network
                // user-to-user sends (the default internal transfer has none).
                if (!_isInternal || _advancedOnNetwork)
                  _reviewRow('Network', networkLabel),
                if (_isInternal && !_advancedOnNetwork)
                  _reviewRow('Transfer', 'Instant Lazervault transfer'),
                if (note.isNotEmpty) _reviewRow('Note', note),
                // Transaction fee — labeled like the Buy/Sell/Swap sheets so the
                // user always sees whether a fee applies BEFORE authorizing.
                // Internal Lazervault transfers are free; an external on-network
                // send incurs a network fee the provider sets at send time.
                _reviewRow(
                  // Named 'Network fee': this is the chain's withdraw cost set
                  // by the provider, NOT a LazerVault charge. Our margin is in
                  // the rate and is never a separate line
                  // (see cryptoPlatformFeePolicy).
                  'Network fee',
                  (_isInternal && !_advancedOnNetwork)
                      ? 'Free'
                      // The selected network's withdraw fee is already known
                      // client-side — show the real number, not a vague label.
                      : () {
                          final n = _networks
                              .where((n) => n.network == _selectedNetwork)
                              .toList();
                          final fee = n.isNotEmpty
                              ? n.first.withdrawFeeDecimal.trim()
                              : '';
                          return fee.isNotEmpty && fee != '0'
                              ? '$fee ${_selected?.cryptoSymbol.toUpperCase() ?? ''} network fee'
                              : 'Network fee applies';
                        }(),
                ),
                // OUR send fee, when an operator has configured one.
                //
                // The server charges it (SendCryptoFeeMinor for a percentage,
                // in the SENT crypto's units; SendFixedFiatMinor for a flat ₦
                // fee, debited from the fiat wallet) and this screen showed
                // only the NETWORK fee. With no crypto.fee.send.* rows the
                // charge is zero, so nothing was visibly wrong — but the
                // moment an operator sets one from the admin dashboard the
                // app would charge it without ever naming it. A fee the user
                // is not shown before authorising is the thing this row
                // exists to prevent.
                //
                // Rendered only when non-zero, so the review stays clean in
                // the (current) no-fee configuration rather than carrying a
                // permanent "₦0.00" line.
                if (_platformSendFeeLabel() != null)
                  _reviewRow('Lazervault fee', _platformSendFeeLabel()!),
                if (!_isInternal || _advancedOnNetwork) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'The network fee is set by the network/provider at send time and '
                    'deducted from the amount; the exact figure appears on your receipt.',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C3AED),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Confirm'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The naira-top-up breakdown on the one-PIN auto-buy path, shown in the review
  /// sheet before the single PIN. Empty when the held balance already covers the
  /// send. SendAutobuyBreakdown fetches a live buy quote and shows the rate,
  /// buy cost, platform fee and all-in naira total so the customer sees — and
  /// consents to — the naira spend; it falls back to an indicative figure and
  /// never blocks the send if the quote cannot be fetched.
  List<Widget> _buildTopUpReviewRows(double amount, String symbol) {
    final held = _selected?.quantity ?? 0;
    final shortfall = amount - held;
    if (shortfall <= 0) return const [];
    final accountId = _resolveAccountId();
    if (accountId == null) return const [];
    int decimals;
    try {
      decimals = GetIt.I<CryptoConfigCubit>().config.decimalsFor(symbol.toLowerCase());
    } catch (_) {
      decimals = 6;
    }
    return [
      SendAutobuyBreakdown(
        accountId: accountId,
        symbol: symbol,
        heldCoin: held,
        shortfallCoin: shortfall,
        decimals: decimals,
        indicativeUnitPrice: _priceOf,
      ),
    ];
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF9CA3AF))),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _resolveAccountId() {
    try {
      return GetIt.I<AccountManager>().activeAccountId;
    } catch (_) {
      return null;
    }
  }

  void _toast(String msg) {
    Get.snackbar('Send', msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xCCEF4444),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3));
  }

  @override
  Widget build(BuildContext context) {
    // Block back-nav while a submit is in flight: popping mid-send closes the
    // cubit under the awaited submit — the send still executes server-side but
    // the user loses the receipt and any error surface.
    return PopScope(
      canPop: !_isSubmitting,
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        elevation: 0,
        title: Text('Send Crypto',
            style: GoogleFonts.inter(
                color: Colors.white, fontWeight: FontWeight.w600)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocConsumer<CryptoWithdrawCubit, CryptoWithdrawState>(
        listener: _onWithdrawState,
        builder: (context, state) {
          // Read the user's holdings from the CryptoCubit (passed in by
          // the route's BlocProvider.value). If the user has no
          // spendable balance, render an empty-state instead of the
          // form — gives them a path forward (Buy / Receive) rather
          // than a dead-end input they can't fill out.
          final cryptoState = context.watch<CryptoCubit>().state;
          if (cryptoState is! CryptosLoaded) {
            // Holdings still loading — a loader, not the empty state (which
            // would wrongly claim "no crypto to send" mid-load).
            return const Center(child: LazerVaultLoader.small());
          }
          final holdings =
              cryptoState.holdings.where((h) => h.quantity > 0).toList();
          // SENDABLE INCLUDES COINS NOT YET HELD. "Send 40 USDT" when the
          // balance is zero was unreachable: the asset was never offered, so
          // the customer with naira in the wallet and no USDT had no way to
          // start. The picker now also lists supported assets at a zero
          // balance, and the amount check offers to buy what is missing.
          //
          // DELIBERATELY NOT MERGED INTO `holdings`. That list drives
          // auto-select, the empty state and the Max button; adding zero
          // balances to it would auto-select a coin the customer does not
          // own and offer "Max" of nothing.
          final sendable = _withUnheldAssets(holdings, cryptoState);
          if (sendable.isEmpty) {
            return _buildEmptyState();
          }
          // Auto-select so the form is immediately usable. The old screen
          // showed "No asset selected" with no picker, which dead-ended the
          // whole send flow from the main entry.
          //
          // VALIDITY IS CHECKED AGAINST `sendable`, NOT `holdings`. Checking
          // the held list would reject a coin the customer had just chosen
          // from the picker at a zero balance and silently auto-select
          // something else out from under them — the top-up flow could never
          // be reached. The PREFERENCE for a held coin stays, though: with a
          // balance to send from, that is what the screen opens on.
          final hasValidSelection = _selected != null &&
              sendable.any((h) => h.cryptoId == _selected!.cryptoId);
          if (!hasValidSelection) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final stillInvalid = _selected == null ||
                  !sendable.any((h) => h.cryptoId == _selected!.cryptoId);
              if (stillInvalid) {
                _selectAsset(
                    holdings.isNotEmpty ? holdings.first : sendable.first);
              }
            });
          }
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: ListView(
                children: [
                  _buildAssetCard(sendable),
                  // One row: the asset's active network badge (left) and the
                  // user's personal fiat wallet balance as a compact chip at
                  // the row's right edge — declutters two stacked full-width
                  // rows into one.
                  if (_selected != null) ...[
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: AssetNetworkBadge(
                            symbol: _selected!.cryptoSymbol,
                            heldHint: true,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        const CryptoFiatWalletPill(compact: true),
                      ],
                    ),
                  ] else ...[
                    SizedBox(height: 10.h),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: CryptoFiatWalletPill(compact: true),
                    ),
                  ],
                  SizedBox(height: 12.h),
                  CryptoFlowGuidance(
                    icon: Icons.warning_amber_rounded,
                    text: _isInternal
                        ? 'Lazervault-to-Lazervault transfers are instant and free.'
                        : 'On-chain sends can\'t be reversed, double-check the address and network before you confirm.',
                  ),
                  SizedBox(height: 12.h),
                  _buildRecipientToggle(),
                  SizedBox(height: 12.h),
                  if (!_isInternal) _buildNetworkSelector(),
                  if (!_isInternal) SizedBox(height: 12.h),
                  if (_isInternal)
                    _buildRecipientPicker()
                  else
                    _buildAddressField(),
                  // Advanced (internal only): send on a specific chain to the
                  // recipient's on-network deposit address instead of the
                  // default free/instant internal transfer.
                  if (_isInternal && (_recipientUserId ?? '').isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    _buildAdvancedNetworkToggle(),
                    if (_advancedOnNetwork) ...[
                      SizedBox(height: 12.h),
                      _buildNetworkSelector(),
                    ],
                  ],
                  SizedBox(height: 12.h),
                  _buildAmountCard(),
                  if (!_isInternal) ...[
                    SizedBox(height: 12.h),
                    _buildField(
                        _destinationTagController, 'Destination tag (optional)',
                        maxLength: 64),
                  ],
                  SizedBox(height: 12.h),
                  _buildField(_noteController, 'Transaction note (optional)'),
                  SizedBox(height: 12.h),
                  _buildField(_narrationController, 'Narration (optional)'),
                  SizedBox(height: 24.h),
                  _buildSendCta(
                      busy: state is CryptoWithdrawSubmitting || _isSubmitting),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onWithdrawState(BuildContext context, CryptoWithdrawState state) {
    // Only the failure path is surfaced here. The receipt navigation happens in
    // _onSend AFTER the PIN sheet closes (a listener push races the open modal).
    if (state is CryptoWithdrawFailed) {
      Get.snackbar('Send failed', state.reason,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xCCEF4444),
          colorText: const Color(0xFFFFFFFF),
          duration: const Duration(seconds: 4));
    }
  }

  /// Navigate once to the Revolut-style send receipt, which polls
  /// GetCryptoWithdrawalStatus until the send reaches a terminal state.
  void _openReceipt(CryptoWithdrawState state) {
    if (_receiptShown) return;
    final sent = _lastSent;
    if (sent == null) return;

    String transactionId;
    String reference;
    String txid = '';
    UnifiedTransactionStatus status;
    if (state is CryptoWithdrawCompleted) {
      transactionId = state.transactionId;
      reference = state.reference;
      txid = state.txid;
      status = UnifiedTransactionStatus.completed;
    } else if (state is CryptoWithdrawProcessing) {
      transactionId = state.transactionId;
      reference = state.reference;
      status = UnifiedTransactionStatus.processing;
    } else {
      return;
    }
    _receiptShown = true;
    // The intent is consumed — a future send from this screen is a NEW send.
    _invalidateIntent();

    // Push the receipt and REMOVE the send screen (+ any intermediate routes)
    // down to the named crypto landing, so ONE Back from the receipt returns to
    // the crypto landing (not the send form), and a second Back to the dashboard
    // (carousel state preserved). The receipt is self-contained (polls via a
    // GetIt gRPC client), so removing the send screen's cubit is safe.
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => SendCryptoReceiptScreen(
          transactionId: transactionId,
          reference: reference,
          amount: sent.amount,
          symbol: sent.symbol,
          recipient: sent.recipient,
          network: sent.network,
          note: sent.note,
          narration: sent.narration,
          isInternal: sent.isInternal,
          createdAt: DateTime.now(),
          initialStatus: status,
          initialTxid: txid,
        ),
      ),
      (route) => route.settings.name == AppRoutes.crypto || route.isFirst,
    );
  }

  /// Empty-state render when the user has zero spendable holdings.
  /// Replaces the prior crypto-screen snackbar dead-end with an
  /// actionable screen: explains the situation, then routes the user
  /// to Buy or Receive (the two paths that produce a spendable
  /// balance). Mirrors the empty-state UX the giftcards screens already
  /// use for new users.
  Widget _buildEmptyState() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 72.sp,
              color: Colors.white.withValues(alpha: 0.35),
            ),
            SizedBox(height: 24.h),
            Text(
              'No crypto to send yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'To send crypto, you first need a balance to send from. '
              'Buy crypto with your wallet or receive it from an external address.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: const Color(0xFF9CA3AF),
                fontSize: 14.sp,
                height: 1.4,
              ),
            ),
            SizedBox(height: 32.h),
            ElevatedButton(
              onPressed: () {
                // Route into the integrated buy path (asset picker → buy bottom
                // sheet). Pass the shared CryptoCubit so a completed buy
                // refreshes the same holdings this screen watches. Captured
                // before Get.back() pops this dead-end (no balance to send
                // from) screen.
                final cubit = context.read<CryptoCubit>();
                Get.back();
                Get.to(() => BlocProvider.value(
                      value: cubit,
                      child:
                          const AllAssetsScreen(mode: AssetSelectionMode.buy),
                    ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text(
                'Buy crypto',
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp),
              ),
            ),
            SizedBox(height: 12.h),
            OutlinedButton(
              onPressed: () {
                // Open the receive/deposit picker directly (pick asset →
                // deposit-address sheet) instead of bouncing to the landing.
                final cubit = context.read<CryptoCubit>();
                Get.back();
                Get.to(() => BlocProvider.value(
                      value: cubit,
                      child: const AllAssetsScreen(
                          mode: AssetSelectionMode.receive),
                    ));
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF3B82F6)),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text(
                'Receive crypto',
                style: GoogleFonts.inter(
                    color: const Color(0xFF3B82F6),
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Trim a crypto quantity to a clean string (≤8 dp, no trailing zeros).
  String _trimNum(double v) {
    var s = v.toStringAsFixed(8);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s.isEmpty ? '0' : s;
  }

  /// Per-asset avatar: the asset's REAL logo (resolved by symbol), with a
  /// deterministic initials chip fallback — so USDT/TRX/etc. never borrow the
  /// Bitcoin logo. See [CryptoAssetAvatar].
  Widget _assetChip(String symbol, {double size = 40}) {
    return CryptoAssetAvatar(
      symbol: symbol,
      imageUrl: _imageForSymbol(symbol),
      size: size,
    );
  }

  /// Resolves an asset's logo URL by ticker from whatever the CryptoCubit has
  /// loaded (holdings + supported + full catalogue all carry the CoinGecko/
  /// Quidax `image`). Null when not found → the avatar shows its initials chip.
  String? _imageForSymbol(String symbol) {
    final s = symbol.trim().toLowerCase();
    if (s.isEmpty) return null;
    try {
      final st = context.read<CryptoCubit>().state;
      if (st is! CryptosLoaded) return null;
      for (final c in [...st.cryptos, ...st.supportedAssets]) {
        if (c.symbol.toLowerCase() == s && c.image.trim().isNotEmpty) {
          return c.image;
        }
      }
    } catch (_) {
      // No CryptoCubit in scope → avatar shows its initials chip.
    }
    return null;
  }

  /// Offers to buy the missing amount, and reports whether it landed.
  ///
  /// Only the DIFFERENCE is bought — what the customer already holds is left
  /// alone — and the purchase takes its own PIN, because buying from the
  /// naira wallet and sending on-chain are two movements of money and the
  /// second one cannot be undone.
  Future<bool> _offerTopUp(double wanted) async {
    final holding = _selected;
    final accountId = _resolveAccountId();
    if (holding == null || accountId == null) return false;

    final shortfall = wanted - holding.quantity;
    if (shortfall <= 0) return true;

    final sym = holding.cryptoSymbol.toLowerCase();
    int decimals;
    try {
      decimals = GetIt.I<CryptoConfigCubit>().config.decimalsFor(sym);
    } catch (_) {
      // The ledger scale is config-driven everywhere else and must not be
      // guessed here either: with no config there is no reliable minor-unit
      // scale to quote a target in, so decline rather than buy the wrong
      // amount.
      return false;
    }

    return TopUpBeforeSendSheet.open(
      context,
      accountId: accountId,
      symbol: holding.cryptoSymbol,
      shortfall: shortfall,
      unitPrice: _priceOf,
      decimals: decimals,
      // The PIN is raised by the SCREEN, not the sheet: validateTransactionPin
      // comes from TransactionPinMixin and mints a token bound to the id it
      // is given, which is the contract the swap saga validates against.
      requestPin: (costMajor, label) async {
        String? token;
        final purchaseIntent = 'TOPUP-${DateTime.now().microsecondsSinceEpoch}';
        await validateTransactionPin(
          context: context,
          transactionId: purchaseIntent,
          transactionType: 'crypto_buy',
          amount: costMajor,
          currency: CurrencySymbols.currentCurrency,
          title: 'Confirm purchase',
          message: label,
          showProcessingPhase: false,
          onPinValidated: (verificationToken) async {
            token = verificationToken;
          },
        );
        return token;
      },
    );
  }

  /// Re-reads holdings from the backend and re-points [_selected] at the
  /// fresh row.
  ///
  /// THE RE-POINT IS THE POINT. `_selected` is a snapshot taken when the asset
  /// was picked, so refreshing the cubit alone leaves this screen comparing
  /// the send against a stale quantity — which after a top-up is precisely the
  /// number that changed.
  Future<void> _refreshHoldings() async {
    final cubit = context.read<CryptoCubit>();
    await cubit.refreshHoldingsAfterSwap();
    if (!mounted) return;
    final st = cubit.state;
    if (st is! CryptosLoaded) return;
    final id = _selected?.cryptoId;
    if (id == null) return;
    for (final h in st.holdings) {
      if (h.cryptoId == id) {
        setState(() => _selected = h);
        return;
      }
    }
  }

  /// Set the asset to send: reset the network selection + reload the network
  /// catalogue for the new asset.
  void _selectAsset(CryptoHolding h) {
    if (!mounted) return;
    setState(() {
      _selected = h;
      _invalidateIntent();
      _networks = const [];
      _selectedNetwork = null;
      _networkController.clear();
    });
    _loadNetworks();
  }

  /// Appends the supported-but-unheld assets to the sendable list.
  ///
  /// Zero-balance rows exist so the top-up path is reachable at all; the
  /// amount check turns "you don't have this" into "buy the difference and
  /// continue". Held coins stay first, so nothing about the common case
  /// changes.
  ///
  /// Price is carried across from the catalogue entry — without it the sheet
  /// cannot show an indicative cost, and the fiat/crypto toggle on this screen
  /// has nothing to convert with.
  List<CryptoHolding> _withUnheldAssets(
    List<CryptoHolding> held,
    CryptosLoaded state,
  ) {
    final out = List<CryptoHolding>.of(held);
    final have = held.map((h) => h.cryptoSymbol.toLowerCase()).toSet();
    final now = DateTime.now();
    for (final a in state.supportedAssets) {
      final sym = a.symbol.toLowerCase();
      if (sym.isEmpty || have.contains(sym)) continue;
      have.add(sym);
      out.add(CryptoHolding(
        id: 'unheld-$sym',
        cryptoId: a.id,
        cryptoSymbol: a.symbol,
        cryptoName: a.name,
        quantity: 0,
        averagePrice: 0,
        currentPrice: a.currentPrice,
        totalValue: 0,
        totalGainLoss: 0,
        totalGainLossPercentage: 0,
        purchaseDate: now,
        lastUpdated: now,
      ));
    }
    return out;
  }

  /// Bottom-sheet asset picker over the user's sendable holdings.
  Future<void> _pickAsset(List<CryptoHolding> holdings) async {
    final picked = await showAppBottomSheet<CryptoHolding>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // StatefulBuilder so the search field can filter live — the sheet used
      // to be a bare unsorted list a 20-wallet user had to scroll blind.
      builder: (sheetCtx) => StatefulBuilder(builder: (ctx, setSheetState) {
        var query = '';
        return StatefulBuilder(builder: (ctx2, setInner) {
          final q = query.trim().toLowerCase();
          final filtered = q.isEmpty
              ? holdings
              : holdings
                  .where((h) =>
                      h.cryptoSymbol.toLowerCase().contains(q) ||
                      h.cryptoName.toLowerCase().contains(q))
                  .toList();
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              border: Border.all(color: const Color(0xFF2D2D2D)),
            ),
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                        color: const Color(0xFF2D2D2D),
                        borderRadius: BorderRadius.circular(2.r)),
                  ),
                ),
                SizedBox(height: 16.h),
                Text('Select asset to send',
                    style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                SizedBox(height: 10.h),
                TextField(
                  autofocus: false,
                  onChanged: (v) => setInner(() => query = v),
                  style:
                      GoogleFonts.inter(color: Colors.white, fontSize: 14.sp),
                  decoration: InputDecoration(
                    hintText: 'Search by name or symbol',
                    hintStyle: GoogleFonts.inter(
                        color: const Color(0xFF6B7280), fontSize: 13.sp),
                    prefixIcon: Icon(Icons.search,
                        color: const Color(0xFF9CA3AF), size: 20.sp),
                    filled: true,
                    fillColor: const Color(0xFF161616),
                    contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Flexible(
                  child: filtered.isEmpty
                      ? Padding(
                          padding: EdgeInsets.all(24.w),
                          child: Center(
                            child: Text('No matching assets',
                                style: GoogleFonts.inter(
                                    color: const Color(0xFF9CA3AF),
                                    fontSize: 13.sp)),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final h = filtered[i];
                            return ListTile(
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 4.w),
                              onTap: () => Navigator.of(sheetCtx).pop(h),
                              leading: _assetChip(h.cryptoSymbol, size: 38),
                              title: Text(h.cryptoSymbol.toUpperCase(),
                                  style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15.sp)),
                              subtitle: Text(h.cryptoName,
                                  style: GoogleFonts.inter(
                                      color: const Color(0xFF9CA3AF),
                                      fontSize: 12.sp)),
                              trailing: Text(_trimNum(h.quantity),
                                  style: GoogleFonts.inter(
                                      color: Colors.white, fontSize: 14.sp)),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        });
      }),
    );
    if (picked != null) _selectAsset(picked);
  }

  /// Tappable asset card — opens the picker; shows the selected asset + balance.
  Widget _buildAssetCard(List<CryptoHolding> holdings) {
    final h = _selected;
    return GestureDetector(
      onTap: () => _pickAsset(holdings),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF161616), Color(0xFF0C0C0C)],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.28)),
        ),
        child: Row(children: [
          _assetChip(h?.cryptoSymbol ?? '?'),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h == null ? 'Select asset' : h.cryptoSymbol.toUpperCase(),
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.sp)),
                SizedBox(height: 2.h),
                Text(
                    h == null
                        ? 'Choose what to send'
                        : 'Balance ${_trimNum(h.quantity)} ${h.cryptoSymbol.toUpperCase()}',
                    style: GoogleFonts.inter(
                        color: const Color(0xFF9CA3AF), fontSize: 12.sp)),
                if (h != null && _fiatBalanceOf(h) > 0) ...[
                  SizedBox(height: 2.h),
                  Text('≈ ${CurrencySymbols.formatAmount(_fiatBalanceOf(h))}',
                      style: GoogleFonts.inter(
                          color: const Color(0xFF7C3AED),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp)),
                ],
              ],
            ),
          ),
          Icon(Icons.keyboard_arrow_down,
              color: const Color(0xFF9F7AEA), size: 22.sp),
        ]),
      ),
    );
  }

  /// Amount input card with a Max button, unit toggle (fiat/crypto), live ≈
  /// conversion, and over-balance error.
  /// Effective send floor for the SELECTED network in token units:
  /// max(Quidax minimum_withdrawal, Quidax network fee) — both synced
  /// server-side into the network catalogue. The fee floor mirrors the
  /// backend gate: sending less than the on-chain fee is never sensible.
  /// 0 = unknown/no floor.
  double _minSendCrypto() {
    final sel = _networks.where((n) => n.network == _selectedNetwork).toList();
    if (sel.isEmpty) return 0;
    final min = double.tryParse(sel.first.minWithdrawDecimal.trim()) ?? 0;
    final fee = double.tryParse(sel.first.withdrawFeeDecimal.trim()) ?? 0;
    return fee > min ? fee : min;
  }

  /// The network fee this send will actually incur, in crypto units.
  ///
  /// Zero for the default Lazervault-to-Lazervault transfer (nothing touches a
  /// chain). An external send — or an internal one pinned to a specific
  /// network — pays the chain's withdraw fee ON TOP of the amount.
  double _effectiveSendFee() =>
      (_isInternal && !_advancedOnNetwork) ? 0.0 : _selectedNetworkFee();

  /// What the balance must cover: the amount PLUS the network fee.
  ///
  /// The overdraft check used to compare the amount alone against the balance,
  /// so sending your entire holding passed here and was then refused by the
  /// provider. Measured 2026-10-08: a 1 USDC send on a 1 USDC balance, with a
  /// 1 USDC ERC20 fee, reached Quidax and came back
  /// "quidax api error 400 (110112): Insufficient account balance" — after the
  /// PIN. The fee was even displayed on the confirm sheet; nothing added it up.
  double _totalDebitCrypto() => _cryptoAmount + _effectiveSendFee();

  /// Whether one-PIN auto top-up is available for this user — the same gate
  /// _onSend uses to decide autoFund. Read here so the over-balance hint matches
  /// what the flow will actually do (top up) rather than contradicting it.
  bool _sendAutobuyAvailable() {
    try {
      final auth = context.read<AuthenticationCubit>();
      return FeatureFlags.cryptoSendAutobuyAvailable(
        email: auth.currentProfile?.user.email,
        userId: auth.currentProfile?.user.id,
      );
    } catch (_) {
      return false;
    }
  }

  Widget _buildAmountCard() {
    final h = _selected;
    // Only an ENTERED amount can be "over" the balance. Without the amount gate
    // the network fee alone (e.g. 1 USDT) made `over` true at 0.00, so the card
    // showed a red "Amount plus the 1 USDT network fee exceeds your balance"
    // before the user had typed anything.
    final over = h != null && _cryptoAmount > 0 && _totalDebitCrypto() > h.quantity;
    // A short balance is not a dead end when auto top-up is on: the review sheet
    // names the cost and the single PIN buys the shortfall. So the over-balance
    // line is an informational top-up hint (amber), not a red error that says
    // "you can't" on a send that will succeed.
    final topUpWillCover = over && _cryptoAmount > 0 && _sendAutobuyAvailable();
    // The top-up is bought from naira. If naira is KNOWN to be short, say so and
    // (via _canSubmit) keep the Send button disabled, instead of promising a
    // top-up that would fail at submit.
    final nairaShort = topUpWillCover && _nairaCoversTopUp() == false;
    final canToggle = _priceOf > 0;
    final sym = h?.cryptoSymbol.toUpperCase() ?? '';
    final fiatCode = CurrencySymbols.currentCurrency.toUpperCase();
    final fiatSym = CurrencySymbols.currentSymbol;
    // The "≈" line shows the OTHER unit's value.
    final approx = _amountInFiat
        ? (_cryptoAmount > 0 ? '≈ ${_trimNum(_cryptoAmount)} $sym' : '')
        : (_fiatAmount > 0
            ? '≈ $fiatSym${_fiatAmount.toStringAsFixed(2)}'
            : '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF161616), Color(0xFF0C0C0C)],
            ),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
                color: over
                    ? const Color(0xFFEF4444).withValues(alpha: 0.55)
                    : const Color(0xFF7C3AED).withValues(alpha: 0.28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Amount',
                      style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.7))),
                  if (h != null)
                    GestureDetector(
                      // FLOOR both units so Max never parses back ABOVE the
                      // holding: fiat rounds UP → implied crypto (fiat/price)
                      // exceeds balance → "Amount exceeds your balance"; crypto
                      // _trimNum rounds at 8dp → same over-balance tick. Flooring
                      // leaves only dust unsent (money-safe, never an over-send).
                      onTap: () => setState(() {
                        // External sends: Quidax deducts the network fee on
                        // top, so a full-balance Max always failed or starved
                        // the fee. Subtract the selected network's withdraw
                        // fee so Max is actually sendable.
                        var maxQty = h.quantity;
                        if (!_isInternal || _advancedOnNetwork) {
                          maxQty -= _selectedNetworkFee();
                          if (maxQty < 0) maxQty = 0;
                        }
                        _amountController.text = _amountInFiat
                            ? ((maxQty * _priceOf * 100).floorToDouble() / 100)
                                .toStringAsFixed(2)
                            // Floored to the EXCHANGE's precision, not a
                            // flat 8 dp. Offering 29.0198 USDT when the
                            // provider accepts 2 dp made Max promise more
                            // than the send would move.
                            : _trimNum(floorToOrderPrecision(
                                maxQty, _selected?.cryptoSymbol ?? 'usdt'));
                      }),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF3B82F6).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(9.r),
                          border: Border.all(
                              color: const Color(0xFF3B82F6)
                                  .withValues(alpha: 0.3)),
                        ),
                        child: Text('Max',
                            style: GoogleFonts.inter(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3B82F6))),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 14.h),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    onChanged: (_) => setState(() {}),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      // Some locale keyboards only offer a comma decimal
                      // separator — accept it and normalize to '.' so the
                      // value parses instead of silently becoming 0.
                      TextInputFormatter.withFunction((oldV, newV) =>
                          newV.copyWith(text: newV.text.replaceAll(',', '.'))),
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$'))
                    ],
                    style: GoogleFonts.inter(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      hintText: '0.00',
                      hintStyle: GoogleFonts.inter(
                          fontSize: 26.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withValues(alpha: 0.25)),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                // Unit chip doubles as the fiat<->crypto toggle.
                GestureDetector(
                  onTap: canToggle ? _toggleAmountUnit : null,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9F7AEA).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9.r),
                      border: Border.all(
                          color:
                              const Color(0xFF9F7AEA).withValues(alpha: 0.35)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(_amountInFiat ? fiatCode : sym,
                          style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF9F7AEA))),
                      if (canToggle) ...[
                        SizedBox(width: 4.w),
                        Icon(Icons.swap_vert_rounded,
                            size: 16.sp, color: const Color(0xFF9F7AEA)),
                      ],
                    ]),
                  ),
                ),
              ]),
              if (approx.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(approx,
                    style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        color: Colors.white.withValues(alpha: 0.55))),
              ],
              // Network minimum (Quidax's minimum_withdrawal, synced server-
              // side) — shown in the unit being typed so the floor is visible
              // BEFORE the send is rejected. Applies to every ON-CHAIN send:
              // external addresses AND the advanced internal-on-network path.
              // Default internal Lazervault transfers have no network minimum.
              if ((!_isInternal || _advancedOnNetwork) && h != null) ...[
                () {
                  final minC = _minSendCrypto();
                  if (minC <= 0) return const SizedBox.shrink();
                  final minFiat = _priceOf > 0 ? minC * _priceOf : 0.0;
                  final belowMin = _cryptoAmount > 0 && _cryptoAmount < minC;
                  final label = _amountInFiat && minFiat > 0
                      ? 'Min $fiatSym${minFiat.toStringAsFixed(2)} (${_trimNum(minC)} $sym)'
                      : 'Min ${_trimNum(minC)} $sym'
                          '${minFiat > 0 ? ' (≈$fiatSym${minFiat.toStringAsFixed(2)})' : ''}';
                  return Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Text(label,
                        style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight:
                                belowMin ? FontWeight.w600 : FontWeight.w400,
                            color: belowMin
                                ? const Color(0xFFEF4444)
                                : Colors.white.withValues(alpha: 0.45))),
                  );
                }(),
              ],
            ],
          ),
        ),
        // Shown BY DEFAULT (before any over-balance), so the user knows naira is
        // the safety net: if the crypto runs short we top up the rest from it.
        // The moment the entered amount goes `over`, the validation line below
        // replaces this — the `over` flag flips on each keystroke (setState in
        // the amount field), so no extra listener is needed.
        if (!over && _sendAutobuyAvailable() && h != null)
          Padding(
            padding: EdgeInsets.only(top: 8.h, left: 4.w),
            child: Row(children: [
              Icon(Icons.auto_awesome,
                  size: 13.sp, color: const Color(0xFF8B5CF6)),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  'If your $sym runs short, the rest is topped up from your '
                  '${CurrencySymbols.currentCurrency.toUpperCase()} balance.',
                  style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      color: Colors.white.withValues(alpha: 0.5)),
                ),
              ),
            ]),
          ),
        if (over)
          Padding(
            padding: EdgeInsets.only(top: 8.h, left: 4.w),
            child: Row(children: [
              Icon(
                  (topUpWillCover && !nairaShort)
                      ? Icons.auto_awesome
                      : Icons.error_outline,
                  size: 13.sp,
                  color: (topUpWillCover && !nairaShort)
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFFEF4444)),
              SizedBox(width: 4.w),
              // Three cases: the naira top-up can cover it (say what will
              // happen), the naira is short (say so, CTA stays disabled), or the
              // crypto/fee simply exceeds the balance.
              Expanded(
                child: Text(
                  nairaShort
                      // TWO-STEP, so the user sees we checked BOTH: the crypto
                      // first, then the naira that would cover the rest.
                      ? "Your $sym isn't enough, and you don't have enough naira "
                          'to top up the rest. Add naira, or send a smaller amount.'
                      : topUpWillCover
                          ? "You're a little short. We'll top up the difference "
                              'from your ${CurrencySymbols.currentCurrency.toUpperCase()} '
                              'balance and send it.'
                          : (_effectiveSendFee() > 0 &&
                                  _cryptoAmount <= h.quantity
                              ? 'Amount plus the '
                                  '${_trimNum(_effectiveSendFee())} '
                                  '${h.cryptoSymbol.toUpperCase()} network fee '
                                  'exceeds your balance'
                              : 'Exceeds your ${h.cryptoSymbol.toUpperCase()} balance'),
                  style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      color: (topUpWillCover && !nairaShort)
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFFEF4444)),
                ),
              ),
            ]),
          ),
      ],
    );
  }

  Widget _buildRecipientToggle() {
    Widget seg(String label, IconData icon, bool selected, VoidCallback onTap) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.symmetric(vertical: 11.h),
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF8B5CF6), Color(0xFF4E03D0)])
                  : null,
              color: selected ? null : const Color(0xFF161616),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                  color:
                      selected ? Colors.transparent : const Color(0xFF2D2D2D)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon,
                  size: 15.sp,
                  color: selected ? Colors.white : const Color(0xFF9CA3AF)),
              SizedBox(width: 6.w),
              Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color:
                          selected ? Colors.white : const Color(0xFF9CA3AF))),
            ]),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0C0C0C),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFF2D2D2D)),
      ),
      child: Row(children: [
        seg('External address', Icons.link_rounded, !_isInternal,
            () => setState(() => _isInternal = false)),
        SizedBox(width: 4.w),
        seg('Lazervault user', Icons.person_rounded, _isInternal,
            () => setState(() => _isInternal = true)),
      ]),
    );
  }

  // Recipient picker for the "Lazervault user" (internal) mode. Opens the
  // canonical unified user search; the picked user's id drives a free/instant
  // internal transfer (the server resolves their Quidax sub-account — no
  // address, no network to match).
  Widget _buildRecipientPicker() {
    final hasRecipient = (_recipientUserId ?? '').isNotEmpty;
    return GestureDetector(
      onTap: _pickRecipient,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF161616),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFF2D2D2D)),
        ),
        child: Row(children: [
          Icon(Icons.person_search_rounded,
              size: 18.sp, color: const Color(0xFF9CA3AF)),
          SizedBox(width: 10.w),
          Expanded(
            child: hasRecipient
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_recipientDisplay ?? 'Lazervault user',
                          style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600)),
                      if ((_recipientUsername ?? '').isNotEmpty)
                        Text('@${_recipientUsername!}',
                            style: GoogleFonts.inter(
                                color: const Color(0xFF9CA3AF),
                                fontSize: 12.sp)),
                      // Advanced on-network sends: surface the recipient's
                      // resolved deposit address + chain so the user sees
                      // exactly where the crypto will land, not just a name.
                      if (_advancedOnNetwork) ...[
                        SizedBox(height: 3.h),
                        Text(
                          _advRecipientAddress == null
                              ? 'Resolving ${_networkLabel()} address…'
                              : _advRecipientAddress!.isEmpty
                                  ? '${_networkLabel()} address is being created…'
                                  : '${_networkLabel()} · ${_shortAddr(_advRecipientAddress!)}',
                          style: GoogleFonts.inter(
                              color: const Color(0xFF10B981), fontSize: 11.sp),
                        ),
                      ],
                    ],
                  )
                : Text('Select a Lazervault recipient',
                    style: GoogleFonts.inter(
                        color: const Color(0xFF9CA3AF), fontSize: 14.sp)),
          ),
          if (hasRecipient)
            GestureDetector(
              onTap: () => setState(() {
                _recipientUserId = null;
                _invalidateIntent();
                _recipientUsername = null;
                _recipientDisplay = null;
              }),
              child: Icon(Icons.close_rounded,
                  size: 18.sp, color: const Color(0xFF9CA3AF)),
            )
          else
            Icon(Icons.chevron_right_rounded,
                size: 18.sp, color: const Color(0xFF9CA3AF)),
        ]),
      ),
    );
  }

  Widget _buildAdvancedNetworkToggle() {
    return GestureDetector(
      // The row and the switch must do the SAME thing. Tapping the row used to
      // flip the flag without resolving the recipient's address on the chosen
      // chain, so an advanced send enabled by tapping the card (the larger,
      // easier target) started with no address while one enabled from the
      // switch started with one.
      onTap: () => _setAdvancedOnNetwork(!_advancedOnNetwork),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF0C0C0C),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFF2D2D2D)),
        ),
        child: Row(children: [
          Icon(Icons.hub_outlined, size: 16.sp, color: const Color(0xFF9CA3AF)),
          SizedBox(width: 10.w),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Send on a specific network',
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600)),
              Text(
                  _advancedOnNetwork
                      ? 'Uses the recipient’s deposit address on the chosen chain'
                      : 'Advanced. Default is an instant, free internal transfer',
                  style: GoogleFonts.inter(
                      color: const Color(0xFF9CA3AF), fontSize: 11.sp)),
            ]),
          ),
          Switch.adaptive(
            value: _advancedOnNetwork,
            activeTrackColor: const Color(0xFF4E03D0),
            onChanged: _setAdvancedOnNetwork,
          ),
        ]),
      ),
    );
  }

  Future<void> _pickRecipient() async {
    final result = await UnifiedUserSearchSheet.show(
      context,
      title: 'Send crypto to',
      subtitle: 'Search any Lazervault user',
      // Crypto send routes an internal Quidax sub→sub transfer keyed on the
      // recipient's userId; a bank account has none and cannot receive it.
      mode: RecipientPickerMode.lazervaultUsers,
      // Crypto variant: only Lazervault users (they receive an internal Quidax
      // sub→sub transfer) — external/bank recipients are filtered out inside
      // the sheet, so there's nothing here that can't receive crypto.
      internalOnly: true,
    );
    if (result == null || !mounted) return;
    // Defensive: internalOnly should guarantee a userId, but never proceed
    // without one (an internal transfer is keyed entirely on the recipient's
    // userId).
    if (result.userId.isEmpty) {
      _toast("That recipient can't receive crypto, pick a Lazervault user");
      return;
    }
    setState(() {
      _recipientUserId = result.userId;
      _invalidateIntent();
      _recipientUsername = result.username;
      _recipientDisplay = result.displayName.isNotEmpty
          ? result.displayName
          : (result.name.isNotEmpty ? result.name : result.username);
    });
    _resolveAdvancedRecipientAddress();
  }

  /// Recipient's resolved deposit address for the advanced on-network path.
  /// null = not resolved yet / not applicable; '' = provisioning in progress.
  String? _advRecipientAddress;

  String _shortAddr(String a) =>
      a.length <= 18 ? a : '${a.substring(0, 10)}…${a.substring(a.length - 6)}';

  /// Eagerly resolve (and provision if missing) the internal recipient's
  /// deposit address for the chosen network so the card can SHOW where the
  /// crypto will land before the user confirms. Best-effort — the submit path
  /// re-resolves authoritatively with retries.
  Future<void> _resolveAdvancedRecipientAddress() async {
    if (!_isInternal || !_advancedOnNetwork) return;
    final uid = _recipientUserId;
    final net = _networkValue();
    final sym = _selected?.cryptoSymbol.toLowerCase();
    if (uid == null || uid.isEmpty || net.isEmpty || sym == null) return;
    setState(() => _advRecipientAddress = null);
    try {
      final res = await _client.resolveRecipientWallet(
        recipientUserId: uid,
        currency: sym,
        network: net,
      );
      if (!mounted) return;
      setState(() => _advRecipientAddress = res.address);
    } catch (_) {
      if (!mounted) return;
      // Leave as unresolved — the submit path surfaces the real error.
      setState(() => _advRecipientAddress = '');
    }
  }

  Widget _buildNetworkSelector() {
    // Dropdown sourced from GetSupportedAssetNetworks (withdraw-enabled rows).
    // While loading: a compact loader. When the asset has no configured
    // networks (or the call failed): fall back to a free-text field so the
    // user is never blocked — an empty value means Quidax's default network.
    if (_loadingNetworks) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 14.w),
        decoration: BoxDecoration(
            color: const Color(0xFF1F1F1F),
            borderRadius: BorderRadius.circular(12.r)),
        child: Row(children: [
          LazerVaultLoader.tiny(),
          SizedBox(width: 12.w),
          Text('Loading networks…',
              style: GoogleFonts.inter(
                  color: const Color(0xFF9CA3AF), fontSize: 13.sp)),
        ]),
      );
    }
    if (_networks.isEmpty) {
      return _buildField(
        _networkController,
        'Network (e.g. trc20, erc20, bep20)',
        onChanged: (_) => _revalidateAddress(),
      );
    }
    // Emphasized network card. Sending on the wrong chain can lose funds,
    // so the choice is loud (accent border + prominent "Change" affordance)
    // and opens the shared picker sheet rather than a subtle dropdown.
    const accent = Color(0xFF7C3AED);
    final sym = _selected!.cryptoSymbol.toUpperCase();
    final hasSelection = _networks.any((n) => n.network == _selectedNetwork);
    final label =
        hasSelection ? _networkNameFor(_selectedNetwork!) : 'Choose network';
    final canChange = _networks.length > 1;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.16),
            accent.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: accent.withValues(alpha: 0.40)),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.lan_rounded,
                color: const Color(0xFF93C5FD), size: 18.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send network',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF9CA3AF),
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  hasSelection
                      ? 'Sending $sym on $label'
                      : 'Pick the network to send on',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasSelection && _networkAutoDetected) ...[
                  SizedBox(height: 2.h),
                  Text(
                    'Auto-detected from the address, change if needed',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF10B981),
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Material(
            color: canChange ? accent : accent.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(10.r),
            child: InkWell(
              onTap: canChange || !hasSelection ? _pickSendNetwork : null,
              borderRadius: BorderRadius.circular(10.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      canChange ? 'Change' : label,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (canChange) ...[
                      SizedBox(width: 4.w),
                      Icon(Icons.keyboard_arrow_down_rounded,
                          color: Colors.white, size: 16.sp),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Plain network name for a slug (no fee suffix), for the emphasized card.
  String _networkNameFor(String slug) {
    for (final n in _networks) {
      if (n.network == slug) {
        return n.networkName.isEmpty ? n.network.toUpperCase() : n.networkName;
      }
    }
    return slug.toUpperCase();
  }

  /// Opens the shared network picker for the send flow. `_networks` is already
  /// filtered to withdraw-enabled chains at load time. Stores the chosen slug
  /// in `_selectedNetwork` (the same var the withdraw call reads).
  Future<void> _pickSendNetwork() async {
    if (_selected == null || _networks.isEmpty) return;
    final sym = _selected!.cryptoSymbol.toUpperCase();
    final chosen = await showNetworkPickerSheet(
      context,
      currency: _selected!.cryptoSymbol.toLowerCase(),
      networks: _networks,
      selectedNetwork: _selectedNetwork,
      title: 'Send $sym via',
      subtitle:
          'Pick the network to send on. Sending on the wrong network can lose funds.',
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _selectedNetwork = chosen;
      _networkAutoDetected = false; // manual pick overrides auto-detection
    });
    // A valid address for the old chain may be invalid for the new one.
    _revalidateAddress();
    _resolveAdvancedRecipientAddress();
  }

  /// Re-runs address validation against the current network. Called when the
  /// address text OR the selected network changes (a valid ETH address becomes
  /// invalid the moment the user switches to the TRON network, etc.).
  void _revalidateAddress() {
    final err = validateCryptoAddress(
      network: _networkValue(),
      address: _addressController.text,
    );
    // Always rebuild on an address change: beyond the inline error, the Send
    // CTA and the "Save this address" affordance both read the live address
    // text, and a valid paste can leave the error unchanged (null -> null).
    // A changed address is also a different destination, so any "saved" badge
    // must drop — it no longer describes what is in the field.
    setState(() {
      _addressError = err;
      _addressSaved = false;
    });
  }

  /// Opens the saved-address book for the current coin+network and, when the
  /// user picks one, fills the destination, tag and network from it.
  Future<void> _openSavedAddressPicker() async {
    final symbol = _selected?.cryptoSymbol ?? '';
    if (symbol.isEmpty) return;
    final picked = await showSavedCryptoAddressPicker(
      context,
      currency: symbol,
      network: _networkValue(),
    );
    if (picked == null || !mounted) return;
    _addressController.text = picked.address;
    _destinationTagController.text = picked.destinationTag;
    // Adopt the saved network when the asset's catalogue offers it, so the
    // wrong-network guard lines up with the address we just filled.
    final adoptNetwork = picked.network.isNotEmpty &&
        _networks.any((n) => n.network == picked.network);
    // Validate against the (possibly adopted) network and mark the field as
    // coming from the book in one setState — _revalidateAddress clears the
    // saved flag, so the ordering must set it last.
    if (adoptNetwork) {
      _selectedNetwork = picked.network;
    }
    final err = validateCryptoAddress(
      network: _networkValue(),
      address: _addressController.text,
    );
    setState(() {
      _addressError = err;
      _addressSaved = true;
    });
  }

  /// Saves the current destination to the address book under a nickname the
  /// user chooses. Server-side the address is format-checked against the
  /// network and deduped, so saving the same address twice just re-labels it.
  Future<void> _promptAndSaveAddress() async {
    final symbol = _selected?.cryptoSymbol ?? '';
    final address = _addressController.text.trim();
    if (symbol.isEmpty || address.isEmpty || _addressError != null) return;
    final label = await promptBeneficiaryNickname(
      context,
      accent: const Color(0xFF8B5CF6),
      title: 'Save this address',
      prompt: 'Give this address a name so you can pick it next time.',
      hint: 'e.g. My Binance, Mum, Cold wallet',
    );
    if (label == null || !mounted) return;
    setState(() => _savingAddress = true);
    try {
      await _client.saveCryptoAddress(
        label: label,
        currency: symbol,
        network: _networkValue(),
        address: address,
        destinationTag: _destinationTagController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _addressSaved = true;
        _savingAddress = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _savingAddress = false);
      final msg = e is GrpcError && (e.message ?? '').isNotEmpty
          ? e.message!
          : 'Could not save this address. Please try again.';
      Get.snackbar(
        'Not saved',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  /// True when the form can be submitted. External sends additionally require a
  /// non-empty, structurally-valid destination address.
  /// The selected network's withdraw fee (crypto units) from the synced
  /// catalogue; 0 when unknown (free-text fallback / internal default path).
  double _selectedNetworkFee() {
    final net = _networkValue().toLowerCase();
    for (final n in _networks) {
      if (n.network.toLowerCase() == net) {
        return double.tryParse(n.withdrawFeeDecimal.trim()) ?? 0.0;
      }
    }
    return 0.0;
  }

  /// Whether the customer's naira can cover the auto-buy top-up this send would
  /// need. null = UNKNOWN (snapshot not loaded yet, non-naira active account, or
  /// no price): callers treat null as "do not block", leaving the backend and
  /// the pre-PIN check as the authority. true = no top-up needed, or naira is
  /// enough. false = naira is known to be short.
  bool? _nairaCoversTopUp() {
    final h = _selected;
    if (h == null || _priceOf <= 0) return null;
    final shortfallCoin = _cryptoAmount - h.quantity;
    if (shortfallCoin <= 0) return true; // no top-up needed
    final snap = activeAccountSnapshot();
    if (snap == null) return null;
    if (snap.currency.toUpperCase() != 'NGN') return null; // not comparable
    return snap.balanceMajor >= shortfallCoin * _priceOf;
  }

  bool get _canSubmit {
    if (_cryptoAmount <= 0) return false;
    // The top-up resolves a COIN shortfall, but only if the customer has the
    // naira to fund it. If naira is KNOWN to be short, do not light the CTA on
    // a send that would be refused at submit. Unknown naira stays permissive.
    if (_nairaCoversTopUp() == false) return false;
    // BEING SHORT OF COIN IS NOT A DEAD END — IT IS WHY THE TOP-UP EXISTS.
    //
    // This used to return false whenever amount + network fee exceeded the
    // holding. The reasoning was sound and is preserved below: the CTA must
    // not stay lit on a send that will simply be refused, which it once did,
    // leaving the customer to discover it only after entering their PIN.
    //
    // But _onSend — the ONLY thing this gates — calls _offerTopUp first, which
    // buys the shortfall and resumes the send once the coin has landed. So the
    // guard was disabling the single path that resolves the very condition it
    // was detecting: the buy-then-send flow was built, correct, and
    // unreachable. A customer holding 0.1698 USDT who asked to send 5,000 got
    // "Exceeds your USDT balance" and a dead button — exactly the dead end the
    // top-up sheet was written to remove.
    //
    // THE ORIGINAL CONCERN DOES NOT APPLY TO THIS PATH. It was about a refusal
    // discovered AFTER the PIN; the top-up sheet names the cost and asks
    // BEFORE any PIN, and declining it releases the send without charging
    // anything. _offerTopUp also refuses on its own terms — no holding, no
    // account, undecodable decimals — and returns false, which stops the send.
    // Nothing is ever sent on coin that was not actually bought: the fill is
    // re-read from the holding before the send resumes.
    //
    // The inline "Exceeds your balance" warning stays, so the shortfall is
    // still visible before the tap. The customer is simply no longer stranded
    // by it.
    if (_isInternal) {
      // A recipient must be chosen — the CTA used to light up on a fully
      // empty internal form and every miss was a post-tap toast.
      return (_recipientUserId ?? '').isNotEmpty;
    }
    final addr = _addressController.text.trim();
    if (addr.isEmpty) return false;
    return _addressError == null;
  }

  /// Open the camera to scan the recipient's crypto-address QR, then fill the
  /// address field with the parsed address. Validated against the selected
  /// network exactly like a typed/pasted address — a scanned wrong-chain address
  /// is caught the same way (an irreversible-loss guard), never silently sent.
  Future<void> _scanRecipientAddress() async {
    final scanned = await Get.to<String>(
      () => const CryptoAddressScannerScreen(),
      fullscreenDialog: true,
    );
    if (scanned == null || !mounted) return;
    final addr = scanned.trim();
    if (addr.isEmpty) return;
    _addressController.text = addr;
    final err = validateCryptoAddress(network: _networkValue(), address: addr);
    setState(() => _addressError = err);
    if (err != null) {
      Get.snackbar(
        'Check the network',
        "The scanned address doesn't match the selected "
            '${_networkValue().toUpperCase()} network. Make sure you picked the '
            'right network before sending.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFB923C),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }

  /// Destination-address field for external sends, with inline per-network
  /// validation and a hard max-length cap.
  Widget _buildAddressField() {
    final hasAddress = _addressController.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Address-book shortcut: pick a destination the user saved before,
        // instead of re-typing a long on-chain address.
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _openSavedAddressPicker,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(Icons.bookmark_rounded,
                size: 16.sp, color: const Color(0xFF8B5CF6)),
            label: Text('Saved addresses',
                style: GoogleFonts.inter(
                    color: const Color(0xFF8B5CF6),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        SizedBox(height: 4.h),
        TextField(
          controller: _addressController,
          maxLength: kMaxCryptoAddressLength,
          buildCounter: (_,
                  {required int currentLength,
                  required bool isFocused,
                  int? maxLength}) =>
              null,
          onChanged: (_) => _revalidateAddress(),
          style: GoogleFonts.inter(color: Colors.white, fontSize: 14.sp),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1F1F1F),
            hintText: 'Destination address',
            hintStyle: GoogleFonts.inter(color: const Color(0xFF9CA3AF)),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: _addressError == null
                    ? BorderSide.none
                    : const BorderSide(color: Color(0xFFEF4444))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                    color: _addressError == null
                        ? const Color(0xFF7C3AED)
                        : const Color(0xFFEF4444))),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            // Scan the recipient's address QR — the alternative to typing/
            // pasting. Fills the same field, validated the same way.
            suffixIcon: IconButton(
              tooltip: 'Scan address QR',
              icon: Icon(Icons.qr_code_scanner_rounded,
                  color: const Color(0xFF7C3AED), size: 22.sp),
              onPressed: _scanRecipientAddress,
            ),
          ),
        ),
        if (_addressError != null) ...[
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.error_outline,
                  size: 14.sp, color: const Color(0xFFEF4444)),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  _addressError!,
                  style: GoogleFonts.inter(
                      color: const Color(0xFFEF4444), fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ],
        // Save-this-address affordance: shown once there is a valid address to
        // save. Reads back as "Saved" after a save (or after the user filled
        // the field from the book), so the same address is never double-saved.
        if (hasAddress && _addressError == null) ...[
          SizedBox(height: 10.h),
          _buildSaveAddressControl(),
        ],
      ],
    );
  }

  Widget _buildSaveAddressControl() {
    if (_addressSaved) {
      return Row(
        children: [
          Icon(Icons.check_circle_rounded,
              size: 16.sp, color: const Color(0xFF10B981)),
          SizedBox(width: 6.w),
          Text('Saved to your addresses',
              style: GoogleFonts.inter(
                  color: const Color(0xFF10B981),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600)),
        ],
      );
    }
    return InkWell(
      onTap: _savingAddress ? null : _promptAndSaveAddress,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Row(
          children: [
            _savingAddress
                ? SizedBox(
                    width: 14.sp,
                    height: 14.sp,
                    child: const CircularProgressIndicator(
                        strokeWidth: 2, color: Color(0xFF8B5CF6)),
                  )
                : Icon(Icons.bookmark_add_outlined,
                    size: 16.sp, color: const Color(0xFF8B5CF6)),
            SizedBox(width: 6.w),
            Text('Save this address',
                style: GoogleFonts.inter(
                    color: const Color(0xFF8B5CF6),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  /// Bottom send CTA — purple gradient (matches the crypto theme; the flow was
  /// the only screen still on the generic blue) with a send icon. Disabled +
  /// greyed while submitting or when the form isn't submittable.
  Widget _buildSendCta({required bool busy}) {
    final enabled = !busy && _canSubmit;
    return GestureDetector(
      onTap: enabled ? _onSend : null,
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF4E03D0)])
              : null,
          color: enabled ? null : const Color(0xFF3A3A3A),
          borderRadius: BorderRadius.circular(12.r),
        ),
        alignment: Alignment.center,
        child: busy
            ? LazerVaultLoader.tiny()
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.arrow_upward_rounded,
                      size: 18.sp,
                      color: enabled ? Colors.white : const Color(0xFF9CA3AF)),
                  SizedBox(width: 8.w),
                  Text('Send',
                      style: GoogleFonts.inter(
                          color:
                              enabled ? Colors.white : const Color(0xFF9CA3AF),
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp)),
                ],
              ),
      ),
    );
  }

  Widget _buildField(TextEditingController c, String label,
      {TextInputType? keyboardType,
      List<TextInputFormatter>? inputFormatters,
      ValueChanged<String>? onChanged,
      int maxLength = 140}) {
    return TextField(
      controller: c,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      maxLength: maxLength,
      buildCounter: (_,
              {required int currentLength,
              required bool isFocused,
              int? maxLength}) =>
          null,
      style: GoogleFonts.inter(color: Colors.white, fontSize: 14.sp),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF1F1F1F),
        hintText: label,
        hintStyle: GoogleFonts.inter(color: const Color(0xFF9CA3AF)),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      ),
    );
  }
}
