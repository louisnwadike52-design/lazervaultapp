import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:lazervault/src/features/crypto_pay/domain/payment_method_breakdown.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/utils/currency_utils.dart';
import 'package:lazervault/src/core/services/analytics_service.dart';
import 'package:lazervault/src/features/banking/services/banking_websocket_service.dart';
import 'package:lazervault/src/features/funds/data/datasources/payments_transfer_data_source.dart';
import 'package:lazervault/src/features/funds/domain/entities/saved_batch_entity.dart';
import 'package:lazervault/src/features/funds/domain/repositories/i_saved_batch_repository.dart';
import 'package:lazervault/src/features/move_money/domain/entities/move_transfer.dart';
import 'package:lazervault/src/features/tag_pay/services/tag_pay_pdf_service.dart';
import 'package:lazervault/src/features/funds/services/batch_transfer_pdf_service.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import 'package:lazervault/core/widgets/bank_logo.dart';
import 'package:lazervault/core/utils/transfer_metadata_keys.dart';
import 'package:lazervault/src/features/funds/presentation/widgets/send_funds/recurring_outcome_notice.dart';
import 'package:lazervault/core/navigation/back_or_home.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

class TransferReceiptScreen extends StatefulWidget {
  const TransferReceiptScreen({super.key});

  /// True while a transfer receipt is on screen.
  ///
  /// The dashboard's WebSocket listener pops a green "Transfer Completed —
  /// your transfer was successful" banner on a transfer_out event. The receipt
  /// is pushed OVER the dashboard, whose listener stays alive, so that banner
  /// landed on top of a receipt reading "Transfer Processing · Pending" and
  /// flatly contradicted it. A transfer that has been submitted is not a
  /// transfer that has settled, and the receipt is the screen telling the
  /// truth — it polls and updates as the rail answers.
  ///
  /// Same guard the deposit receipt already uses
  /// (DepositReceiptScreen.isShowing) and for the same reason: the receipt IS
  /// the confirmation, so nothing should pop the same claim over it.
  /// A DEPTH, not a flag: a batch receipt can have a leg receipt pushed on
  /// top of it. With a plain bool the leg's dispose() set it back to false
  /// while the batch receipt was still on screen, re-arming the very toast
  /// this guard exists to suppress.
  static int _showingDepth = 0;
  static bool get isShowing => _showingDepth > 0;

  @override
  State<TransferReceiptScreen> createState() => _TransferReceiptScreenState();
}

class _TransferReceiptScreenState extends State<TransferReceiptScreen> {
  late final Map<String, dynamic> transferDetails;
  bool _isDownloading = false;
  bool _isSharing = false;
  final GlobalKey _qrKey = GlobalKey();
  final Uuid _uuid = const Uuid();
  String? _qrData;

  // ── Live status (LazerBeam) ──────────────────────────────────────────────
  // The transfer keeps progressing after this receipt is shown (debiting →
  // in transit → delivered / refunded). When the payload carries a
  // 'moveStatusFetch' closure the header reflects the REAL status:
  //   * fetch-on-load (refresh once immediately)
  //   * push: banking WebSocket events filtered by the transfer reference
  //   * pull-to-refresh re-fetches on demand
  // No periodic polling — per the platform receipt-screen rule.
  MoveTransfer? _liveTransfer;
  StreamSubscription<BankingStatusEvent>? _wsSub;
  bool _statusRefreshing = false;

  Future<MoveTransfer> Function()? get _statusFetch =>
      transferDetails['moveStatusFetch'] as Future<MoveTransfer> Function()?;

  // ── Batch variant ────────────────────────────────────────────────────────
  // The same receipt renders a batch transfer when `isBatch == true`. The
  // payload then carries `transfers` (per-recipient rows), `recipientCount`
  // and `batchId` instead of a single recipient. Details collapse to a
  // recipients summary + a "View All Recipients" sheet.
  bool get _isBatch => transferDetails['isBatch'] == true;

  /// The server DECLINED to start this payment, as opposed to attempting it
  /// and failing.
  ///
  /// Set by TransferCubit from the gRPC code (`isSpendRefusal`) — only the
  /// codes that mean the server decided against it, never a lost reply. A
  /// refusal took no hold, sold no coin and moved no money, so it must not
  /// wear the word "Failed".
  ///
  /// Falls back to the message when the flag was not passed: the refusal copy
  /// ends in the promise that nothing was charged, and a receipt carrying
  /// that promise must not simultaneously shout failure. Belt and braces,
  /// because this receipt is reached from several call sites and only some of
  /// them thread the flag.
  bool get _isSpendRefusal {
    if (transferDetails['isSpendRefusal'] == true) return true;
    final m = (transferDetails['failure_reason'] ??
            transferDetails['failureReason'] ??
            transferDetails['message'] ??
            '')
        .toString()
        .toLowerCase();
    if (m.isEmpty) return false;
    return m.contains('you have not been charged') ||
        m.contains('nothing was converted');
  }

  List<Map<String, dynamic>> get _transfers =>
      ((transferDetails['transfers'] as List?) ?? const [])
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
  int get _recipientCount =>
      (transferDetails['recipientCount'] as int?) ?? _transfers.length;

  @override
  void initState() {
    super.initState();
    TransferReceiptScreen._showingDepth++;
    transferDetails = Get.arguments as Map<String, dynamic>? ?? {};

    // Telemetry: single-transfer receipt is a successful terminal view.
    // Skip for the batch variant (it has its own settled metric) and skip
    // when the processing screen already emitted the same settlement.
    if (!_isBatch) {
      AnalyticsService.instance.trackSendFundsScreen(
        'receipt',
        (transferDetails['flow'] as String?) ?? 'unknown',
      );
      if (transferDetails['settledEmitted'] != true) {
        AnalyticsService.instance.trackSendFundsSettled(status: 'success');
      }
    }

    // Report the recurring rule's outcome HERE, once this screen is on
    // screen and staying.
    //
    // Both flows used to announce it on the screen they navigated away from:
    // the long flow raised a snackbar and replaced the route in the next
    // statement (so it flashed and vanished), and both held a blocking modal
    // in front of the receipt the user had just paid for. Posted after the
    // first frame so the sheet has a mounted route to attach to. Does
    // nothing when the transfer had no recurring rule.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showRecurringOutcomeNotice(context, transferDetails);
    });

    // Generate QR data on init
    _generateQrData();
    _initLiveStatus();
  }

  // The reference the backend broadcasts status against. LazerBeam supplies an
  // explicit `liveStatusReference`; a regular transfer uses its own reference
  // (provider ref for external, internal/transfer ref otherwise) — the banking
  // WS `filterByReference` matches on reference OR transferId.
  String? get _liveReference {
    final explicit = transferDetails['liveStatusReference'] as String?;
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final candidates = [
      transferDetails['reference'],
      transferDetails['providerReference'],
      transferDetails['internalReference'],
      transferDetails['transferId'],
      transferDetails['transactionId'],
    ];
    for (final c in candidates) {
      final s = c?.toString() ?? '';
      if (s.isNotEmpty) return s;
    }
    return null;
  }

  bool get _canLiveUpdate => _statusFetch != null || _liveReference != null;

  bool _statusIsTerminal() {
    if (_liveTransfer != null) return _liveTransfer!.status.isTerminal;
    final s = (transferDetails['status'] as String? ?? '').toLowerCase();
    const terminal = {
      'completed',
      'success',
      'successful',
      'delivered',
      'failed',
      'cancelled',
      'canceled',
      'declined',
      'rejected',
      'reversed',
      'refunded',
    };
    return terminal.contains(s);
  }

  void _initLiveStatus() {
    // Batch has its own per-recipient status model: every non-terminal item
    // polls GetTransferStatus by its own reference (the same status feed the
    // SendFunds receipt uses) and listens on the banking WS, so external
    // legs flip to Completed the moment the provider webhook lands.
    if (_isBatch) {
      _initBatchLiveStatus();
      return;
    }
    if (!_canLiveUpdate) return;
    _refreshLiveStatus(); // fetch-on-load
    if (_statusIsTerminal()) return; // already settled — nothing to watch

    if (_statusFetch != null) {
      // LazerBeam / move-money: push via the banking WS (best-effort; fetch-on-
      // load + pull-to-refresh back it up).
      final wsRef = transferDetails['liveStatusReference'] as String?;
      if (wsRef != null && wsRef.isNotEmpty) {
        try {
          _wsSub = serviceLocator<BankingWebSocketService>()
              .filterByReference(wsRef)
              .listen((_) => _refreshLiveStatus());
        } catch (_) {/* WS unavailable — covered by fetch + pull-to-refresh */}
      }
      return;
    }

    // Generic transfer (external/internal): the bounded poll is the reliable
    // driver, and we ALSO subscribe the banking WS on the reference —
    // banking-service now publishes withdrawal/deposit status events to
    // /ws/banking, and any transfer event that lands flips the receipt
    // instantly (best-effort; the poll still covers delivery gaps).
    if (_liveReference != null) {
      try {
        _wsSub = serviceLocator<BankingWebSocketService>()
            .filterByReference(_liveReference!)
            .listen((_) => _refreshLiveStatus());
      } catch (_) {/* WS unavailable — poll covers */}
      _startBoundedStatusPoll();
    }
  }

  static const _statusPollInterval = Duration(seconds: 6);
  static const _statusPollMaxTicks = 20; // ~2 min ceiling, then give up

  /// A SELL DOES NOT FINISH IN TWO MINUTES.
  ///
  /// The ordinary ceiling suits a bank transfer, which either lands or fails
  /// quickly. A crypto-funded payment waits on an exchange and then on a
  /// webhook, so the standard ceiling expires mid-conversion and leaves the
  /// receipt frozen on "Converting crypto" — including in exactly the case
  /// this screen most needs to report, where the conversion lands short and
  /// the naira stays in the wallet. The WebSocket usually beats the poll, but
  /// it is best-effort and its failure is swallowed, so the poll has to be
  /// able to outlast the conversion on its own. Still bounded.
  /// LATCHED, never re-read live. Reading the current status instead would
  /// drop the ceiling back to 20 the moment funding completes — which is the
  /// tick the transfer actually starts executing — and a poll already past 20
  /// would then stop right there, exactly when there is something to watch.
  bool _sawCryptoFunding = false;
  static const _cryptoFundingPollMaxTicks = 60; // ~6 min
  int get _maxPollTicks =>
      _sawCryptoFunding ? _cryptoFundingPollMaxTicks : _statusPollMaxTicks;
  Timer? _statusPollTimer;
  int _statusPollTicks = 0;

  void _latchCryptoFunding() {
    if ((transferDetails['status'] as String? ?? '').toLowerCase() ==
        'awaiting_crypto_funding') {
      _sawCryptoFunding = true;
    }
  }

  void _startBoundedStatusPoll() {
    _latchCryptoFunding(); // the payload may already say so
    _statusPollTimer?.cancel();
    _statusPollTicks = 0;
    _statusPollTimer = Timer.periodic(_statusPollInterval, (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _statusPollTicks++;
      await _refreshLiveStatus();
      _latchCryptoFunding();
      if (_statusIsTerminal() || _statusPollTicks >= _maxPollTicks) {
        timer.cancel();
        _statusPollTimer = null;
      }
    });
  }

  Future<void> _refreshLiveStatus() async {
    if (_statusRefreshing || _isBatch) return;
    _statusRefreshing = true;
    try {
      final fetch = _statusFetch;
      if (fetch != null) {
        // LazerBeam / move-money path — rich MoveTransfer status.
        final t = await fetch();
        if (!mounted) return;
        setState(() => _liveTransfer = t);
        if (t.status.isTerminal) _stopLiveUpdates();
        return;
      }
      // Generic transfer — status-by-reference via GetTransferStatus.
      final ref = _liveReference;
      if (ref == null) return;
      final snap = await serviceLocator<IPaymentsTransferDataSource>()
          .getTransferStatus(reference: ref);
      if (snap == null || !mounted) return;
      setState(() {
        transferDetails['status'] = snap.status;
        // THE REASON IS THE WHOLE POINT FOR A CRYPTO-FUNDED PAYMENT. When a
        // conversion lands short, core-payments records a sentence written
        // for the customer — that the converted amount is in their wallet —
        // and the snapshot has always carried it. Dropping it here left the
        // customer with a bare "Failed" and no idea where their money went.
        if ((snap.failureReason ?? '').trim().isNotEmpty) {
          transferDetails['failureReason'] = snap.failureReason!.trim();
        }
        if (snap.fee != null &&
            (transferDetails['fee'] == null ||
                (transferDetails['fee'] as num).toDouble() == 0)) {
          transferDetails['fee'] = snap.fee;
        }
      });
      if (snap.isTerminal) _stopLiveUpdates();
    } catch (_) {
      // Keep the last known status; pull-to-refresh can retry.
    } finally {
      _statusRefreshing = false;
    }
  }

  void _stopLiveUpdates() {
    _wsSub?.cancel();
    _wsSub = null;
    _statusPollTimer?.cancel();
    _statusPollTimer = null;
  }

  // ── Batch per-item live status ───────────────────────────────────────────
  // Bumped whenever any item's status changes so the recipients sheet (a
  // separate route from this screen) rebuilds its rows too.
  final ValueNotifier<int> _itemsRev = ValueNotifier(0);
  bool _batchRefreshing = false;

  // Rich per-leg detail for the drill-in, keyed by reference. The batch SUBMIT
  // result (BatchTransferResult) carries no narration, provider reference or
  // item id — so a batch leg's receipt read thinner than the same transfer sent
  // via SendFunds. GetBatchItemReceipt needs the item UUID, which the submit
  // result does not have; GetBatchReceipt(batchId) DOES return every item with
  // its reference AND the rich fields, so it is fetched ONCE and merged into a
  // leg's own receipt. Best-effort: a leg still opens with what it has if the
  // fetch is unavailable. No proto change — the backend already exposes this.
  Map<String, BatchReceiptItemEntity>? _legDetailByRef;
  bool _legDetailLoading = false;

  Future<void> _ensureLegDetails() async {
    if (_legDetailByRef != null || _legDetailLoading) return;
    final batchId = transferDetails['batchId']?.toString() ?? '';
    if (batchId.isEmpty) return;
    _legDetailLoading = true;
    try {
      final res =
          await serviceLocator<ISavedBatchRepository>().getBatchReceipt(batchId);
      res.fold((_) {}, (batch) {
        final map = <String, BatchReceiptItemEntity>{};
        for (final it in batch.items) {
          if (it.reference.isNotEmpty) map[it.reference] = it;
        }
        _legDetailByRef = map;
      });
    } catch (_) {
      // Best-effort enrichment: the leg receipt still opens with the submit
      // data. A failed fetch must never block a drill-in.
    } finally {
      _legDetailLoading = false;
    }
  }

  static const _batchTerminalStatuses = {
    'completed',
    'success',
    'successful',
    'failed',
    'cancelled',
    'canceled',
    'declined',
    'rejected',
    'reversed',
    'refunded',
  };

  bool _itemTerminal(Map<String, dynamic> t) => _batchTerminalStatuses
      .contains((t['status'] ?? '').toString().toLowerCase());

  void _initBatchLiveStatus() {
    // Warm the per-leg detail cache now, so the first drill-in is instant.
    // Independent of live status — it is wanted whether or not a leg is still
    // in flight, so it is fired before the early return below.
    _ensureLegDetails();
    final items = _transfers;
    if (items.every(_itemTerminal)) return; // nothing in flight

    // WS: any banking event naming one of our pending item references flips
    // the receipt instantly; the bounded poll below covers delivery gaps.
    final refs = <String>{
      for (final t in items)
        if (!_itemTerminal(t)) ...[
          (t['reference'] ?? '').toString(),
          (t['transferId'] ?? '').toString(),
        ],
    }..remove('');
    if (refs.isNotEmpty) {
      try {
        _wsSub = serviceLocator<BankingWebSocketService>()
            .bankingUpdates
            .where((e) =>
                refs.contains(e.reference) || refs.contains(e.transferId))
            .listen((_) => _refreshBatchItemStatuses());
      } catch (_) {/* WS unavailable — poll covers */}
    }
    _statusPollTimer?.cancel();
    _statusPollTicks = 0;
    _statusPollTimer = Timer.periodic(_statusPollInterval, (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _statusPollTicks++;
      await _refreshBatchItemStatuses();
      if (_transfers.every(_itemTerminal) ||
          _statusPollTicks >= _statusPollMaxTicks) {
        timer.cancel();
        _statusPollTimer = null;
      }
    });
    // Refresh once immediately — externals often settle within seconds now
    // that the provider webhook completes batch items directly.
    _refreshBatchItemStatuses();
  }

  Future<void> _refreshBatchItemStatuses() async {
    if (_batchRefreshing || !mounted) return;
    _batchRefreshing = true;
    try {
      final items = (transferDetails['transfers'] as List?) ?? const [];
      var changed = false;
      for (final raw in items) {
        if (raw is! Map) continue;
        final t = raw;
        final status = (t['status'] ?? '').toString().toLowerCase();
        if (_batchTerminalStatuses.contains(status)) continue;
        final ref = (t['reference'] ?? '').toString();
        if (ref.isEmpty) continue;
        try {
          final snap = await serviceLocator<IPaymentsTransferDataSource>()
              .getTransferStatus(reference: ref);
          if (snap != null &&
              snap.status.isNotEmpty &&
              snap.status.toLowerCase() != status) {
            t['status'] = snap.status;
            changed = true;
          }
        } catch (_) {/* keep last known; next tick retries */}
      }
      if (changed && mounted) {
        setState(_recomputeBatchAggregate);
        _itemsRev.value++;
      }
    } finally {
      _batchRefreshing = false;
    }
  }

  /// Re-derives the header counts/status from the freshest item statuses so
  /// "Processing" flips to "Completed"/"Partially Completed" without leaving
  /// the receipt. Only ever PROMOTES to a terminal aggregate — while any item
  /// is still in flight the backend's original status stands.
  void _recomputeBatchAggregate() {
    final items = _transfers;
    if (items.isEmpty) return;
    var completed = 0, failed = 0;
    for (final t in items) {
      final st = (t['status'] ?? '').toString().toLowerCase();
      if (st == 'completed' || st == 'success' || st == 'successful') {
        completed++;
      } else if (_batchTerminalStatuses.contains(st)) {
        failed++;
      }
    }
    transferDetails['successfulTransfers'] = completed;
    transferDetails['failedTransfers'] = failed;
    if (completed + failed == items.length) {
      transferDetails['status'] = failed == 0
          ? 'completed'
          : (completed == 0 ? 'failed' : 'partial_success');
    }
  }

  /// Opens ONE batch item as its own full receipt — the exact single-transfer
  /// TransferReceiptScreen (live status poll + WS included), so a batch leg's
  /// receipt is indistinguishable from the same transfer sent via SendFunds.
  Future<void> _openItemReceipt(Map<String, dynamic> t) async {
    final currency = transferDetails['currency'] as String? ?? 'NGN';
    // Pull the rich leg detail (narration, provider ref, type) the submit
    // result never carried, so a batch leg reads like a single send-funds
    // receipt. Awaited, but normally already warm from _initBatchLiveStatus, so
    // the drill-in does not stall; on the rare cold path it is one fast fetch.
    await _ensureLegDetails();
    if (!mounted) return;
    final detail = _legDetailByRef?[(t['reference'] ?? '').toString()];
    final narration = (detail?.narration ?? '').trim();
    final providerRef = (detail?.providerRef ?? '').trim();
    final legType = (detail?.transferType ?? '').trim().isNotEmpty
        ? detail!.transferType.trim()
        : (t['transferType'] ?? '').toString();
    // The sheet is its own route — dismiss it, or the leg receipt opens
    // underneath it and the user sees nothing happen.
    if (Get.isBottomSheetOpen ?? false) Get.back();
    // preventDuplicates: false is LOAD-BEARING. This screen is registered at
    // AppRoutes.transferProof, and a batch receipt drilling into one of its
    // legs is a push from that route TO that route. GetX refuses such a push
    // by default and returns null — silently. That is why tapping a recipient
    // did nothing at all: no error, no navigation, no feedback.
    Get.toNamed(AppRoutes.transferProof,
        preventDuplicates: false,
        arguments: <String, dynamic>{
          'amount': (t['amount'] as num?)?.toDouble() ?? 0.0,
          'fee': (t['fee'] as num?)?.toDouble() ?? 0.0,
          'currency': currency,
          'currencySymbol': _currencySymbol(currency),
          'status': (t['status'] ?? '').toString(),
          'reference': (t['reference'] ?? '').toString(),
          'transferId': (t['transferId'] ?? '').toString(),
          'liveStatusReference': (t['reference'] ?? '').toString(),
          'recipientName': (t['recipientName'] ?? 'Recipient').toString(),
          'recipientAccountMasked': (t['recipientAccount'] ?? '').toString(),
          // Resolve the institution the SAME way send funds does: a batch leg
          // often carries only the destination CODE, and passing an empty
          // name through left the leg receipt naming no bank at all. The
          // shared resolver maps code → name, so the batch leg, the send
          // funds receipt and the history row all name one institution.
          'recipientBankName': _legBankName(t),
          'recipientBankCode': (t['destinationBankCode'] ?? '').toString(),
          'transferType': legType,
          // The detail the batch submit result never carried — merged from
          // GetBatchReceipt so the leg's "Transaction Ref" and "Description"
          // rows render exactly as a single send-funds receipt's do. Funding is
          // NOT copied down: a batch is funded collectively, so a per-leg
          // funding breakdown would misreport the whole batch's debit on one
          // recipient.
          if (providerRef.isNotEmpty) 'providerReference': providerRef,
          if (narration.isNotEmpty) 'narration': narration,
          'timestamp': transferDetails['timestamp'],
          'senderAccountName': transferDetails['senderAccountName'],
          'senderAccountInfo': transferDetails['senderAccountInfo'],
          // This is a drill-in, not a fresh settlement — don't double-count.
          'settledEmitted': true,
          // Carry the batch down with the leg so the item receipt can offer its
          // siblings and the full batch. Without this the drill-in is a dead end:
          // the only way back to another recipient is out and in again.
          'parentBatch': transferDetails,
          // True when the batch receipt is the route directly beneath this one, so
          // "All recipients" can pop back to the LIVE instance instead of pushing
          // a second copy of a screen the user is already standing on.
          'batchReceiptBelow': true,
        });
  }

  /// The institution name for a batch leg.
  ///
  /// Prefers what the backend sent; falls back to the shared code→name map
  /// when only the destination code is present, which is the common shape for
  /// a batch item. An internal (Lazervault→Lazervault) leg has no institution
  /// and returns empty, so the receipt omits the row rather than inventing a
  /// bank for a wallet transfer.
  String _legBankName(Map<String, dynamic> t) {
    final name = (t['destinationBankName'] ?? '').toString().trim();
    if (name.isNotEmpty) return name;
    final code = (t['destinationBankCode'] ?? '').toString().trim();
    if (code.isEmpty) return '';
    return TransferMetadataKeys.bankNameForCode(code) ?? '';
  }

  /// The batch payload this receipt was drilled into from, if any.
  Map<String, dynamic>? get _parentBatch =>
      transferDetails['parentBatch'] as Map<String, dynamic>?;

  /// Recipient rows for the batch a single-leg receipt belongs to.
  List<Map<String, dynamic>> get _parentBatchTransfers {
    final raw = _parentBatch?['transfers'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    }
    return const [];
  }

  /// Opens the whole-batch receipt — the same view the transaction history
  /// opens for a batch row.
  ///
  /// Two ways in, so two ways back. Drilled in from the batch receipt, that
  /// screen is still alive underneath and holding the live status poll, so we
  /// pop to it. Opened cold (a deep link, or a single leg tapped in history)
  /// there is nothing to pop to, so we push one built from the payload the leg
  /// carries.
  void _openBatchOverview() {
    final parent = _parentBatch;
    if (parent == null) return;
    Get.back(); // dismiss the sheet first — it is its own route
    if (transferDetails['batchReceiptBelow'] == true) {
      Get.back();
      return;
    }
    // Same reason as _openItemReceipt: leg receipt → batch receipt is a push
    // from this route to this route.
    Get.toNamed(AppRoutes.transferProof, preventDuplicates: false, arguments: {
      ...parent,
      'settledEmitted': true,
    });
  }

  @override
  void dispose() {
    if (TransferReceiptScreen._showingDepth > 0) {
      TransferReceiptScreen._showingDepth--;
    }
    _wsSub?.cancel();
    _statusPollTimer?.cancel();
    _itemsRev.dispose();
    super.dispose();
  }

  void _generateQrData() {
    final amount = (transferDetails['amount'] as num?)?.toDouble() ?? 0.0;
    final currency = transferDetails['currency'] as String? ?? 'NGN';
    // Use provider/internal reference for QR (Flutterwave-trackable)
    final internalRef = transferDetails['internalReference'] as String?;
    final provRef = transferDetails['providerReference'] as String?;
    final reference = provRef ??
        internalRef ??
        transferDetails['transferId']?.toString() ??
        transferDetails['transactionId']?.toString() ??
        _uuid.v4();
    final recipientName =
        transferDetails['recipientName'] as String? ?? 'Recipient';
    final timestamp = transferDetails['timestamp'] as DateTime? ??
        transferDetails['createdAt'] as DateTime? ??
        DateTime.now();

    final qrMap = _isBatch
        ? {
            'type': 'batch_transfer',
            'ref': transferDetails['batchId']?.toString() ?? reference,
            'amount': amount.toStringAsFixed(2),
            'currency': currency,
            'recipients': _recipientCount,
            'date': timestamp.toIso8601String(),
          }
        : {
            'type': 'transfer',
            'ref': reference,
            'amount': amount.toStringAsFixed(2),
            'currency': currency,
            'to': recipientName,
            'date': timestamp.toIso8601String(),
          };
    _qrData = jsonEncode(qrMap);
  }

  /// Ask whether to produce the SENDER's copy (shows the fee + total paid) or
  /// the RECIPIENT's copy (amount received only — no fee). ALWAYS asked for a
  /// single transfer — regardless of fee or of where the receipt was opened
  /// from (user directive: the copy-selection sheet must show no matter the
  /// source). Batch receipts keep the sender default: their PDF has no
  /// per-recipient variant. Returns null if the user dismisses the sheet
  /// (→ caller aborts).
  Future<ReceiptCopyType?> _resolveCopyType() async {
    if (_isBatch) return ReceiptCopyType.sender;
    return _showCopyTypeSheet();
  }

  Future<ReceiptCopyType?> _showCopyTypeSheet() {
    return showAppGetBottomSheet<ReceiptCopyType>(
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2D2D),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text('Choose receipt copy',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700)),
            SizedBox(height: 4.h),
            Text(
              'Pick who this receipt is for, the fee only appears on your (sender) copy.',
              style: TextStyle(
                  color: const Color(0xFF9CA3AF), fontSize: 12.sp, height: 1.3),
            ),
            SizedBox(height: 16.h),
            _copyOptionTile(
              icon: Icons.account_balance_wallet_outlined,
              iconColor: const Color(0xFF3B82F6),
              label: "Sender's copy",
              description: 'Includes the transfer fee and total paid.',
              onTap: () => Get.back(result: ReceiptCopyType.sender),
            ),
            SizedBox(height: 10.h),
            _copyOptionTile(
              icon: Icons.person_outline_rounded,
              iconColor: const Color(0xFF10B981),
              label: "Recipient's copy",
              description: 'Amount received only, no fee shown.',
              onTap: () => Get.back(result: ReceiptCopyType.recipient),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () => Get.back(),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                foregroundColor: const Color(0xFF9CA3AF),
              ),
              child: Text('Cancel',
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _copyOptionTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String description,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: const Color(0xFF161616),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFF2D2D2D)),
          ),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, color: iconColor, size: 22.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600)),
                    SizedBox(height: 2.h),
                    Text(description,
                        style: TextStyle(
                            color: const Color(0xFF9CA3AF),
                            fontSize: 11.sp,
                            height: 1.3)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: const Color(0xFF9CA3AF), size: 20.sp),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadReceipt() async {
    if (_isDownloading) return;
    // Batch receipts are PDF-only (BatchTransferPdfService) and have no
    // sender/recipient split — skip both sheets.
    if (_isBatch) {
      setState(() => _isDownloading = true);
      try {
        final filePath = await BatchTransferPdfService.downloadReceipt(
            receiptData: transferDetails);
        _downloadSavedSnack(filePath);
      } catch (_) {
        _downloadFailedSnack();
      } finally {
        if (mounted) setState(() => _isDownloading = false);
      }
      return;
    }
    final copyType = await _resolveCopyType();
    if (copyType == null) return; // user dismissed the copy-type sheet
    final format = await _showFormatSheet('Download');
    if (format == null) return; // user dismissed the format sheet
    setState(() => _isDownloading = true);

    _attachFundingRowsForPdf();
    try {
      final filePath = await TagPayPdfService.downloadTransferReceipt(
        transferDetails: transferDetails,
        copyType: copyType,
        format: format,
      );
      Get.snackbar(
        'Receipt Saved',
        '${format.ext.toUpperCase()} receipt saved to $filePath',
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: EdgeInsets.all(16.w),
      );
    } catch (e) {
      Get.snackbar(
        'Save Failed',
        'Could not save receipt. Please try again.',
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: EdgeInsets.all(16.w),
      );
    } finally {
      setState(() => _isDownloading = false);
    }
  }

  void _downloadSavedSnack(String filePath) {
    Get.snackbar('Receipt Saved', 'Receipt saved to $filePath',
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: EdgeInsets.all(16.w));
  }

  void _downloadFailedSnack() {
    Get.snackbar('Save Failed', 'Could not save receipt. Please try again.',
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: EdgeInsets.all(16.w));
  }

  Future<void> _shareReceipt() async {
    if (_isSharing) return;
    if (_isBatch) {
      setState(() => _isSharing = true);
      try {
        await BatchTransferPdfService.shareReceipt(
            receiptData: transferDetails);
      } catch (_) {
        _shareFailedSnack();
      } finally {
        if (mounted) setState(() => _isSharing = false);
      }
      return;
    }
    // Capture the iOS share-popover anchor BEFORE the async sheets so we never
    // touch context across an async gap.
    final shareOrigin = TagPayPdfService.shareOriginFromContext(context);
    final copyType = await _resolveCopyType();
    if (copyType == null) return; // user dismissed the copy-type sheet
    final format = await _showFormatSheet('Share');
    if (format == null) return; // user dismissed the format sheet
    setState(() => _isSharing = true);

    try {
      _attachFundingRowsForPdf();
      await TagPayPdfService.shareTransferReceipt(
        transferDetails: transferDetails,
        copyType: copyType,
        format: format,
        sharePositionOrigin: shareOrigin,
      );
    } catch (e) {
      _shareFailedSnack();
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _shareFailedSnack() {
    Get.snackbar('Share Failed', 'Could not share receipt. Please try again.',
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: EdgeInsets.all(16.w));
  }

  /// Second sheet (after the copy-type sheet): choose PDF / JPG / PNG. [action]
  /// is "Download" or "Share" for the copy. Returns null if dismissed.
  Future<ReceiptFileFormat?> _showFormatSheet(String action) {
    Widget tile(
        ReceiptFileFormat fmt, IconData icon, Color color, String desc) {
      return _copyOptionTile(
        icon: icon,
        iconColor: color,
        label: '$action as ${fmt.ext.toUpperCase()}',
        description: desc,
        onTap: () => Get.back(result: fmt),
      );
    }

    return showAppGetBottomSheet<ReceiptFileFormat>(
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2D2D),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text('Choose format',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700)),
            SizedBox(height: 4.h),
            Text('Pick the file type for your receipt.',
                style: TextStyle(
                    color: const Color(0xFF9CA3AF),
                    fontSize: 12.sp,
                    height: 1.3)),
            SizedBox(height: 16.h),
            tile(ReceiptFileFormat.pdf, Icons.picture_as_pdf_outlined,
                const Color(0xFFEF4444), 'Vector document, best for printing.'),
            SizedBox(height: 10.h),
            tile(
                ReceiptFileFormat.jpg,
                Icons.image_outlined,
                const Color(0xFF3B82F6),
                'Compact image, easy to share in chats.'),
            SizedBox(height: 10.h),
            tile(
                ReceiptFileFormat.png,
                Icons.photo_outlined,
                const Color(0xFF10B981),
                'Lossless image, sharp on any screen.'),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () => Get.back(),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                foregroundColor: const Color(0xFF9CA3AF),
              ),
              child: Text('Cancel',
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final amount = (transferDetails['amount'] as num?)?.toDouble() ?? 0.0;
    final currency = transferDetails['currency'] as String? ?? 'NGN';
    final isScheduled = transferDetails['scheduledAt'] != null;

    // Intercept the hardware / edge-swipe back so it runs the same flow-safe
    // handler as the on-screen arrow — otherwise a raw system pop would drop the
    // user onto whatever route survived beneath the receipt (the stale amount
    // screen bug).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleReceiptBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        body: SafeArea(
          child: Column(
            children: [
              _buildBackButton(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshLiveStatus,
                  color: const Color(0xFF3B82F6),
                  backgroundColor: const Color(0xFF1F1F1F),
                  notificationPredicate: (_) => _canLiveUpdate,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 8.h),

                        // Compact header: icon + amount + status
                        _buildHeader(amount, currency, isScheduled),
                        SizedBox(height: 16.h),

                        // Transaction details with QR at bottom
                        _buildTransactionDetails(),

                        // Recipients CTA. On the batch receipt it lists the legs;
                        // on a LEG it lists its siblings plus a way back to the
                        // whole batch. Without the second case a drill-in is a dead
                        // end: the only route to another recipient is out and in
                        // again.
                        if (_isBatch || _parentBatchTransfers.isNotEmpty) ...[
                          SizedBox(height: 14.h),
                          _buildAllRecipientsCTA(),
                        ],
                        SizedBox(height: 8.h),
                      ],
                    ),
                  ),
                ),
              ),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  // Send-funds flow routes the receipt must NEVER fall back into. A completed
  // transfer's receipt is terminal — going "back" onto the amount / recipient /
  // review / processing screen is always wrong (and is exactly the reported bug
  // where a stale long-flow amount route, left beneath the receipt after a
  // mid-session flow-flag change + preventDuplicates:false push, gets popped to).
  static const Set<String> _sendFlowRoutes = {
    AppRoutes.initiateSendFunds,
    AppRoutes.selectRecipient,
    AppRoutes.reviewFundsTransfer,
    AppRoutes.transferProcessing,
    AppRoutes.sendFundReceipt,
    // The transparent short-flow host (amount sheet over this screen).
    AppRoutes.quickSend,
    // The standalone PIN screen: input_pin_screen pushes the receipt via a
    // plain `toNamed`, so it — and the long-flow ACCOUNT (initiate) screen it
    // sits on — survive BENEATH the receipt. Without it here, `_handleReceiptBack`
    // read `prev == /input-pin` (not a known send route) and did `Get.back()`,
    // popping the receipt to REVEAL the PIN → account screen: the reported
    // "long-flow account screen keeps showing after the receipt" bug.
    AppRoutes.inputPin,
    // Move-money / wallet transfer flow screens (their completion also lands on
    // this shared receipt) — never fall back onto the amount/transfer screen.
    AppRoutes.moveMoneyTransfer,
    AppRoutes.walletTransfer,
  };

  /// Origin-aware, flow-safe back:
  ///  • an explicit `backRoute` (e.g. Beam) always wins;
  ///  • if this receipt was PUSHED to VIEW a past transfer (e.g. from a P2P
  ///    chat) — i.e. the route beneath is NOT a send-funds flow screen — pop
  ///    back to exactly where we came from;
  ///  • otherwise (the route beneath is a send-funds flow screen, or nothing is
  ///    below) reset to the dashboard. This guarantees the receipt can never
  ///    drop the user back onto the (short OR long) amount screen, regardless of
  ///    how the stack was built or whether the flow flag flipped mid-journey.
  void _handleReceiptBack() {
    final canPop = Get.context != null && Navigator.of(Get.context!).canPop();
    final prevRoute = Get.previousRoute.split('?').first;
    final beneathIsFlow = _sendFlowRoutes.any((r) => prevRoute == r);

    final backRoute = transferDetails['backRoute'] as String?;
    if (backRoute != null) {
      // When this receipt was PUSHED to VIEW a past transfer (e.g. from Beam
      // history), the origin screen is still alive underneath — so pop to it.
      //
      // offAllNamed here tore the stack down and REBUILT the destination, and
      // Beam's backRoute is the dashboard-with-initialTab, so the rebuild
      // painted the dashboard's default tab for a frame before switching to
      // Beam: the reported flash. Popping restores the live screen with no
      // rebuild and no intermediate frame.
      //
      // The send-flow guard still applies: after COMPLETING a transfer the
      // screen beneath is the amount/transfer screen, which the user must never
      // be dropped back onto — that case still resets via backRoute.
      if (canPop && prevRoute.isNotEmpty && !beneathIsFlow) {
        Get.back();
        return;
      }
      offAllKeepingHome(backRoute, arguments: transferDetails['backArgs']);
      return;
    }
    // prevRoute/beneathIsFlow are computed above (the query/args suffix is
    // already stripped, so a route like `/initiate-send-funds?x=1` still
    // matches the flow set — an exact match would miss it and pop into the
    // amount screen, the very bug this guard exists for).
    //
    // Pop back ONLY to a real, non-send-flow origin (e.g. a P2P chat viewing a
    // past transfer). An empty/unknown previous route, or a send-flow screen
    // beneath, resets to the dashboard — never re-enters the amount screen.
    if (canPop && prevRoute.isNotEmpty && !beneathIsFlow) {
      Get.back();
    } else {
      Get.offAllNamed(AppRoutes.dashboard);
    }
  }

  Widget _buildBackButton() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 2.h, 12.w, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Smart, origin-aware back (see _handleReceiptBack). A circular filled
          // background gives a generous ~44px tap target instead of the bare
          // icon's tiny hit area.
          Material(
            color: const Color(0xFF1F1F1F),
            shape:
                const CircleBorder(side: BorderSide(color: Color(0xFF2D2D2D))),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _handleReceiptBack,
              child: Padding(
                padding: EdgeInsets.all(10.w),
                child: Icon(Icons.arrow_back, color: Colors.white, size: 22.sp),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30.w,
                height: 30.w,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1F1F),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF2D2D2D)),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.shield_outlined,
                    color: const Color(0xFF3B82F6),
                    size: 16.sp,
                  ),
                ),
              ),
              SizedBox(width: 7.w),
              Text(
                'Lazervault',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double amount, String currency, bool isScheduled) {
    final currencySymbol = _currencySymbol(currency);
    // Never assume success when a status is absent — an external transfer is
    // `pending`/`processing` until a webhook/reconciler confirms it.
    final status = transferDetails['status'] as String? ?? 'processing';

    DateTime? timestamp;
    if (transferDetails['timestamp'] != null) {
      timestamp = transferDetails['timestamp'] as DateTime?;
    } else if (transferDetails['createdAt'] != null) {
      timestamp = transferDetails['createdAt'] as DateTime?;
    }
    timestamp ??= DateTime.now();

    // Stage-aware visuals when a LIVE status is available (LazerBeam):
    // green check only when actually delivered; amber in transit; purple on
    // the refund path; red on failure.
    final live = _liveTransfer?.status;

    // Base visuals derived from the REAL persisted status — never assume
    // success. External bank transfers start `pending`/`processing` and only
    // turn green on a CONFIRMED success (webhook/reconciler). The `live` block
    // below refines this the moment a live status update arrives.
    final s = status.toLowerCase();
    const successStates = {'completed', 'success', 'successful', 'delivered'};
    const failedStates = {
      'failed',
      'cancelled',
      'canceled',
      'declined',
      'rejected'
    };
    const refundedStates = {'reversed', 'refunded'};
    const refundingStates = {'refunding', 'reversing', 'reversing_fee'};

    Color iconBg;
    IconData iconData;
    String titleText;
    if (isScheduled) {
      iconBg = const Color(0xFF8B5CF6);
      iconData = Icons.schedule_rounded;
      titleText = _isBatch ? 'Batch Transfer Scheduled' : 'Transfer Scheduled';
    } else if (successStates.contains(s)) {
      iconBg = const Color(0xFF10B981);
      iconData = Icons.check_rounded;
      titleText =
          _isBatch ? 'Batch Transfer Successful' : 'Transfer Successful';
    } else if (failedStates.contains(s) && _isSpendRefusal) {
      // A REFUSAL IS NOT A FAILURE, and this receipt said otherwise.
      //
      // A customer who chose to pay with crypto while their wallet already
      // covered the payment was shown a red cross and "Transfer Failed" —
      // above body text that correctly read "Nothing was converted and you
      // have not been charged." Two contradictory claims on one screen, and
      // the one in the biggest type was the wrong one.
      //
      // Nothing failed: the server declined to start, no hold was taken, no
      // coin was sold, no money moved. Amber and "not completed" say that
      // honestly; red and "Failed" send someone to support about a payment
      // that never began.
      iconBg = const Color(0xFFFB923C);
      iconData = Icons.info_outline_rounded;
      titleText =
          _isBatch ? 'Batch transfer not completed' : 'Transfer not completed';
    } else if (failedStates.contains(s)) {
      iconBg = const Color(0xFFEF4444);
      iconData = Icons.close_rounded;
      titleText = _isBatch ? 'Batch Transfer Failed' : 'Transfer Failed';
    } else if (refundedStates.contains(s)) {
      iconBg = const Color(0xFF8B5CF6);
      iconData = Icons.account_balance_wallet_rounded;
      titleText = 'Refunded';
    } else if (refundingStates.contains(s)) {
      iconBg = const Color(0xFF8B5CF6);
      iconData = Icons.replay_rounded;
      titleText = 'Refund in progress';
    } else {
      // pending / processing / awaiting_webhook / unknown → in progress.
      iconBg = const Color(0xFFFB923C);
      iconData = Icons.hourglass_top_rounded;
      titleText =
          _isBatch ? 'Batch Transfer Processing' : 'Transfer Processing';
    }

    // A partial batch (some recipients failed) shows amber; a fully failed
    // batch shows red. Refines the base for batch results.
    if (_isBatch && !isScheduled) {
      final failed = transferDetails['failedTransfers'] as int? ?? 0;
      final successful =
          transferDetails['successfulTransfers'] as int? ?? _recipientCount;
      if (successful == 0 && _recipientCount > 0) {
        iconBg = const Color(0xFFEF4444);
        iconData = Icons.close_rounded;
        titleText = 'Batch Transfer Failed';
      } else if (failed > 0) {
        iconBg = const Color(0xFFFB923C);
        iconData = Icons.priority_high_rounded;
        titleText = 'Partially Completed';
      }
    }
    String statusLine = _formatStatus(status);
    if (live != null) {
      statusLine = live.displayName;
      switch (live) {
        case MoveTransferStatus.completed:
          titleText = 'Transfer Successful';
          break;
        case MoveTransferStatus.failed:
          iconBg = const Color(0xFFEF4444);
          iconData = Icons.close_rounded;
          titleText = 'Transfer Failed';
          break;
        case MoveTransferStatus.refunding:
          iconBg = const Color(0xFF8B5CF6);
          iconData = Icons.replay_rounded;
          titleText = 'Refund in progress';
          break;
        case MoveTransferStatus.refunded:
          iconBg = const Color(0xFF8B5CF6);
          iconData = Icons.account_balance_wallet_rounded;
          titleText = 'Refunded';
          break;
        default:
          iconBg = const Color(0xFFFB923C);
          iconData = Icons.hourglass_top_rounded;
          titleText = 'Transfer in progress';
      }
    }

    return Column(
      children: [
        // Layered status badge: soft outer halo → tinted ring → solid core
        // with a subtle drop glow. Reads as a considered state marker rather
        // than a flat colored dot.
        Container(
          width: 78.w,
          height: 78.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: iconBg.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Container(
            width: 62.w,
            height: 62.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(iconBg, Colors.white, 0.22) ?? iconBg,
                    iconBg,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: iconBg.withValues(alpha: 0.40),
                    blurRadius: 18,
                    offset: Offset(0, 6.h),
                  ),
                ],
              ),
              child: Icon(
                iconData,
                color: Colors.white,
                size: 24.sp,
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          '$currencySymbol${amount.toStringAsFixed(2)}',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 28.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        // Fee + total right under the amount so it reflects in the REAL-TIME
        // flow (previously the fee only appeared in the details rows / history).
        // Hidden for batch (its own per-recipient math) and for free transfers.
        if (!_isBatch &&
            ((transferDetails['fee'] as num?)?.toDouble() ?? 0) > 0)
          Builder(builder: (_) {
            final fee = (transferDetails['fee'] as num?)!.toDouble();
            return Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                '+ $currencySymbol${fee.toStringAsFixed(2)} fee · '
                '$currencySymbol${(amount + fee).toStringAsFixed(2)} total',
                style: GoogleFonts.inter(
                  color: const Color(0xFF9CA3AF),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }),
        SizedBox(height: 6.h),
        Text(
          titleText,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 10.h),
        // Status and timestamp row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              statusLine,
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF8E8E93),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              '\u00b7',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: const Color(0xFF8E8E93),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              '${_formatDate(timestamp)} ${_formatTime(timestamp)}',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                color: const Color(0xFF8E8E93),
              ),
            ),
          ],
        ),
        _explanation(),
      ],
    );
  }

  Widget _buildTransactionDetails() {
    if (_isBatch) return _buildBatchDetails();
    final recipientName =
        transferDetails['recipientName'] as String? ?? 'Recipient';
    final recipientBank = transferDetails['recipientBankName'] as String?;
    final recipientBankCode = transferDetails['recipientBankCode'] as String?;
    final recipientAccount =
        transferDetails['recipientAccountMasked'] as String?;
    // Robust tx reference for the QR label + Reference row — the short flow
    // doesn't set 'reference', so fall back to the same id the QR encodes.
    final reference =
        (transferDetails['reference'] as String?)?.trim().isNotEmpty == true
            ? (transferDetails['reference'] as String).trim()
            : ((transferDetails['internalReference'] as String?) ??
                transferDetails['transferId']?.toString() ??
                transferDetails['transactionId']?.toString() ??
                '');
    final providerReference = transferDetails['providerReference'] as String?;
    final narration = transferDetails['narration'] as String?;
    final transferType = transferDetails['transferType'] as String?;
    final network = transferDetails['network'] as String?;
    final sourceAccountInfo = transferDetails['sourceAccountInfo'] as String?;
    final sourceAccountName = transferDetails['sourceAccountName'] as String?;
    // Structured source details (LazerBeam external->external). When BOTH are
    // present the receipt renders symmetric From/To sections with full
    // account details instead of the single merged 'From' row.
    final sourceBank = transferDetails['sourceBankName'] as String?;
    final sourceAccount = transferDetails['sourceAccountMasked'] as String?;
    final hasStructuredSource = (sourceBank != null && sourceBank.isNotEmpty) &&
        (sourceAccount != null && sourceAccount.isNotEmpty);
    final fee = (transferDetails['fee'] as num?)?.toDouble() ?? 0.0;
    final currency = transferDetails['currency'] as String? ?? 'NGN';
    final currencySymbol = _currencySymbol(currency);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 0),
            child: Text(
              'Details',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 14.h),
          if (hasStructuredSource) ...[
            // Symmetric From / To sections, full account details on BOTH legs.
            _buildSectionLabel('From'),
            if (sourceAccountName != null && sourceAccountName.isNotEmpty)
              _buildDetailRow('Name', sourceAccountName),
            _buildDetailRow('Bank', sourceBank),
            _buildDetailRow('Account', sourceAccount),
            _buildSectionLabel('To'),
            _buildDetailRow('Name', recipientName),
            if (recipientBank != null && recipientBank.isNotEmpty)
              _buildBankRow('Bank', recipientBank, bankCode: recipientBankCode),
            if (recipientAccount != null && recipientAccount.isNotEmpty)
              _buildDetailRow('Account', recipientAccount),
            _buildSectionLabel('Transaction'),
          ] else ...[
            _buildDetailRow('Recipient', recipientName),
            if (recipientBank != null && recipientBank.isNotEmpty)
              _buildBankRow('Bank', recipientBank, bankCode: recipientBankCode),
            if (recipientAccount != null && recipientAccount.isNotEmpty)
              _buildDetailRow('Account', recipientAccount),
            if (sourceAccountInfo != null && sourceAccountInfo.isNotEmpty)
              _buildDetailRow(
                'From',
                sourceAccountName != null && sourceAccountName.isNotEmpty
                    ? '$sourceAccountName ($sourceAccountInfo)'
                    : sourceAccountInfo,
              ),
          ],
          if (providerReference != null && providerReference.isNotEmpty)
            _buildDetailRow('Transaction Ref', providerReference),
          if (reference.isNotEmpty) _buildDetailRow('Reference', reference),
          if (narration != null && narration.isNotEmpty)
            _buildDetailRow('Description', narration),
          if (transferType != null && transferType.isNotEmpty)
            _buildDetailRow('Type', transferType),
          if (network != null && network.isNotEmpty)
            _buildDetailRow('Network', network),
          if (fee > 0)
            _buildDetailRow('Fee', '$currencySymbol${fee.toStringAsFixed(2)}'),
          _buildDetailRow('Currency', currency.toUpperCase()),
          // WHICH BALANCES PAID. Placed with the money rows rather than the
          // identifiers, because it is a statement about the amount.
          ..._fundingRows.map((e) => _buildDetailRow(e.key, e.value)),
          // Divider before QR
          Divider(
            color: const Color(0xFF2D2D2D),
            height: 1,
            indent: 16.w,
            endIndent: 16.w,
          ),
          SizedBox(height: 14.h),
          // QR Code at bottom of card
          if (_qrData != null)
            Center(
              child: RepaintBoundary(
                key: _qrKey,
                child: QrImageView(
                  data: _qrData!,
                  version: QrVersions.auto,
                  size: 80.w,
                  backgroundColor: Colors.transparent,
                  dataModuleStyle: const QrDataModuleStyle(
                    color: Colors.white,
                  ),
                  eyeStyle: const QrEyeStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          SizedBox(height: 6.h),
          if (reference.isNotEmpty)
            Center(
              child: Text(
                reference,
                style: GoogleFonts.robotoMono(
                  fontSize: 10.sp,
                  color: const Color(0xFF8E8E93),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          SizedBox(height: 14.h),
        ],
      ),
    );
  }

  /// Batch variant of the details card: a recipients summary (count, totals,
  /// reference) plus the QR — no single recipient/bank/account rows.
  Widget _buildBatchDetails() {
    final reference = transferDetails['batchId']?.toString() ??
        transferDetails['reference']?.toString() ??
        '';
    final fee = (transferDetails['fee'] as num?)?.toDouble() ??
        (transferDetails['totalFee'] as num?)?.toDouble() ??
        0.0;
    final currency = transferDetails['currency'] as String? ?? 'NGN';
    final currencySymbol = _currencySymbol(currency);
    final successful =
        transferDetails['successfulTransfers'] as int? ?? _recipientCount;
    final failed = transferDetails['failedTransfers'] as int? ?? 0;
    final sourceName = transferDetails['senderAccountName'] as String?;
    final sourceInfo = transferDetails['senderAccountInfo'] as String?;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 0),
            child: Text(
              'Details',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 14.h),
          _buildDetailRow('Recipients',
              '$_recipientCount ${_recipientCount == 1 ? 'transfer' : 'transfers'}'),
          if (failed > 0) ...[
            _buildDetailRow('Successful', '$successful'),
            _buildDetailRow('Failed', '$failed'),
          ],
          if (sourceName != null && sourceName.isNotEmpty)
            _buildDetailRow(
              'From',
              sourceInfo != null && sourceInfo.isNotEmpty
                  ? '$sourceName ($sourceInfo)'
                  : sourceName,
            ),
          _buildDetailRow('Fee',
              fee > 0 ? '$currencySymbol${fee.toStringAsFixed(2)}' : 'Free'),
          _buildDetailRow('Currency', currency.toUpperCase()),
          if (reference.isNotEmpty) _buildDetailRow('Batch Ref', reference),
          Divider(
            color: const Color(0xFF2D2D2D),
            height: 1,
            indent: 16.w,
            endIndent: 16.w,
          ),
          SizedBox(height: 14.h),
          if (_qrData != null)
            Center(
              child: RepaintBoundary(
                key: _qrKey,
                child: QrImageView(
                  data: _qrData!,
                  version: QrVersions.auto,
                  size: 80.w,
                  backgroundColor: Colors.transparent,
                  dataModuleStyle: const QrDataModuleStyle(color: Colors.white),
                  eyeStyle: const QrEyeStyle(color: Colors.white),
                ),
              ),
            ),
          SizedBox(height: 6.h),
          if (reference.isNotEmpty)
            Center(
              child: Text(
                reference,
                style: GoogleFonts.robotoMono(
                  fontSize: 10.sp,
                  color: const Color(0xFF8E8E93),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          SizedBox(height: 14.h),
        ],
      ),
    );
  }

  /// "View All Recipients (N)" CTA shown in the batch receipt body. Opens a
  /// sheet listing each recipient with their amount + status.
  Widget _buildAllRecipientsCTA() {
    // On a leg, the sibling list lives on the parent batch; _transfers is empty.
    final transfers = _isBatch ? _transfers : _parentBatchTransfers;
    if (transfers.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => _showRecipientsSheet(transfers),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Icon(Icons.receipt_long_rounded,
                color: const Color(0xFF3B82F6), size: 18.sp),
            SizedBox(width: 8.w),
            Text(
              _isBatch
                  ? 'View All Recipients'
                  : 'Other recipients in this batch',
              style: GoogleFonts.inter(
                color: const Color(0xFF3B82F6),
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 4.w),
            Text(
              '(${transfers.length})',
              style: GoogleFonts.inter(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.7),
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right,
                color: const Color(0xFF3B82F6), size: 20.sp),
          ],
        ),
      ),
    );
  }

  void _showRecipientsSheet(List<Map<String, dynamic>> transfers) {
    final currency = transferDetails['currency'] as String? ?? 'NGN';
    final symbol = _currencySymbol(currency);
    showAppGetBottomSheet(
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 12.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF3D3D3D),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
              child: Row(
                children: [
                  Text(
                    'Recipients',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${transfers.length}',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF8E8E93),
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
            // "All recipients" — the whole-batch receipt, the same view the
            // transaction history opens for a batch row. Only shown when this
            // receipt IS a leg: on the batch receipt itself the user is
            // already looking at it, and a row that navigates to the current
            // screen is just a confusing no-op.
            if (!_isBatch && _parentBatch != null)
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                child: InkWell(
                  onTap: _openBatchOverview,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                          color:
                              const Color(0xFF3B82F6).withValues(alpha: 0.28)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38.w,
                          height: 38.w,
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF3B82F6).withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.receipt_long_rounded,
                              color: const Color(0xFF3B82F6), size: 18.sp),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('All recipients',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  )),
                              SizedBox(height: 2.h),
                              Text('Full batch receipt',
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF8E8E93),
                                    fontSize: 12.sp,
                                  )),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right,
                            color: const Color(0xFF3B82F6), size: 20.sp),
                      ],
                    ),
                  ),
                ),
              ),
            Flexible(
              // Reactive: live status refreshes bump _itemsRev, so rows
              // update while this sheet (its own route) stays open.
              child: ValueListenableBuilder<int>(
                valueListenable: _itemsRev,
                builder: (context, _, __) {
                  // On a leg receipt the live list lives on the parent batch;
                  // _transfers is empty there.
                  final liveTransfers =
                      _isBatch ? _transfers : _parentBatchTransfers;
                  return ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                    itemCount: liveTransfers.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8.h),
                    itemBuilder: (context, i) {
                      final t = liveTransfers[i];
                      final name =
                          (t['recipientName'] ?? 'Recipient').toString();
                      final account = (t['recipientAccount'] ?? '').toString();
                      final amount = (t['amount'] as num?)?.toDouble() ?? 0.0;
                      final status = (t['status'] ?? 'completed').toString();
                      final ok = status.toLowerCase() == 'completed' ||
                          status.toLowerCase() == 'success';
                      final bad = const {
                        'failed',
                        'cancelled',
                        'canceled',
                        'declined',
                        'rejected',
                        'reversed',
                        'refunded'
                      }.contains(status.toLowerCase());
                      final last4 = account.length >= 4
                          ? account.substring(account.length - 4)
                          : account;
                      return InkWell(
                        // Each leg opens its OWN full receipt (live status,
                        // PDF/share) — same screen a SendFunds transfer gets.
                        onTap: () => _openItemReceipt(t),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161616),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38.w,
                                height: 38.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B82F6)
                                      .withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF3B82F6),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15.sp,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (last4.isNotEmpty)
                                      Text(
                                        '•••• $last4',
                                        style: GoogleFonts.inter(
                                          color: const Color(0xFF8E8E93),
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$symbol${amount.toStringAsFixed(2)}',
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    ok ? 'Completed' : _formatStatus(status),
                                    style: GoogleFonts.inter(
                                      color: ok
                                          ? const Color(0xFF10B981)
                                          : bad
                                              ? const Color(0xFFEF4444)
                                              : const Color(0xFFFB923C),
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: const Color(0xFF8E8E93),
                                size: 18.sp,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SizedBox(height: MediaQuery.of(Get.context!).padding.bottom + 8.h),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// Small uppercase section label inside the details card, used by the
  /// symmetric From / To / Transaction layout.
  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.inter(
          color: const Color(0xFF6B7280),
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  /// Brand casing at DISPLAY time only: the stored internal-transfer sentinel
  /// stays 'LazerVault' (comparisons + saved beneficiaries depend on it), but
  /// the user always reads "Lazervault" (CLAUDE.md §0 brand rule).
  // Display-only brand normalization: bank registries return the company's own
  // account as "LAZERVAULT LTD" variants — any name containing the brand
  // collapses to plain "Lazervault" (never mutate stored/enquiry values).
  String _brandCase(String v) {
    if (v.toUpperCase().contains('LAZERVAULT')) {
      // Preserve surrounding context only when the value is MORE than the
      // company name itself (e.g. "Transfer to LAZERVAULT LTD").
      final collapsed = v.replaceAll(
          RegExp(r'lazervault[\s\-]*(ltd|limited)?\.?', caseSensitive: false),
          'Lazervault');
      return collapsed.replaceAll('Lazervault', 'Lazervault');
    }
    return v.replaceAll('Lazervault', 'Lazervault');
  }

  Widget _buildDetailRow(String label, String rawValue) {
    final value = _brandCase(rawValue);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110.w,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                color: const Color(0xFF8E8E93),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Bank detail row with the recipient bank's logo alongside the name, so the
  /// receipt clearly shows WHICH bank received the money.
  Widget _buildBankRow(String label, String bankName, {String? bankCode}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 110.w,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                color: const Color(0xFF8E8E93),
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    _brandCase(bankName),
                    textAlign: TextAlign.right,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8.w),
                BankLogo(
                  bankName: bankName,
                  bankCode: bankCode,
                  size: 22,
                  borderRadius: 6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The server's own sentence to the customer, when there is one.
  ///
  /// WHY THIS EXISTS. A crypto-funded payment can end converted-but-unspent:
  /// the coin was sold, the naira is the customer's and sitting in their
  /// wallet, and the payment did not happen. "Failed" on its own is, to that
  /// customer, indistinguishable from "your money is gone" — so the sentence
  /// that says where it actually is belongs on the receipt, not only in the
  /// logs. Rendered for ANY transfer carrying a reason, because every one of
  /// them is a case where the bare status does not explain itself.
  ///
  /// Amber rather than red: on this path nothing was lost, and red would say
  /// the opposite of what the words say.
  Widget _explanation() {
    final reason = (transferDetails['failureReason'] as String?)?.trim() ?? '';
    if (reason.isEmpty) return const SizedBox.shrink();
    // A STATUS WORD IS NOT AN EXPLANATION, and this banner is for
    // explanations. Providers put their own terminal word in the reason field
    // — a successful transfer came back with "SUCCESS" — and rendering it
    // produced an amber warning card saying SUCCESS directly beneath a green
    // tick that already said "Transfer Successful · Completed". Three
    // statements of the same fact, one of them in the colour used for
    // something having gone wrong.
    //
    // Suppressed here rather than only at the source because the field is
    // written by several services and read by one screen: this is the place
    // the rule can be stated once.
    if (_isBareStatusWord(reason)) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: 14.h, left: 20.w, right: 20.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFB923C).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
              color: const Color(0xFFFB923C).withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded,
                size: 16.sp, color: const Color(0xFFFB923C)),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                reason,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFFFD9B3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Whether a "reason" is really just the transfer's status repeated.
  ///
  /// Single words only. A real explanation is a sentence — "We converted your
  /// crypto, but the purchase could not be completed; the converted amount is
  /// in your wallet" — and the shortest honest one still runs to several
  /// words, so a one-word value is a status code every time. Matching on a
  /// closed list of words instead would miss the next provider's spelling.
  static bool _isBareStatusWord(String reason) {
    final r = reason.trim();
    if (r.contains(' ')) return false;
    return const {
      'success',
      'successful',
      'completed',
      'complete',
      'failed',
      'failure',
      'pending',
      'processing',
      'cancelled',
      'canceled',
      'reversed',
      'ok',
      'done',
      'n/a',
      'none',
      'null',
      '-',
    }.contains(r.toLowerCase().replaceAll('_', ''));
  }

  /// PRIMARY / SECONDARY PAYMENT METHOD, for a transfer paid out of crypto.
  ///
  /// Empty for an ordinary wallet transfer, which is almost all of them:
  /// [PaymentMethodBreakdown.from] refuses to exist without a declared
  /// funding source, so there is no condition to write here.
  ///
  /// THE SAME ROWS GO TO THE PDF, through `transferDetails['extraRows']`
  /// (see `_fundingExtraRows`). The document a customer forwards has to say
  /// exactly what the screen said — it is the copy other people read, and two
  /// renderers of one split is how the two come to disagree.
  List<MapEntry<String, String>> get _fundingRows {
    final raw = transferDetails['metadata'];
    final md = raw is Map
        ? Map<String, dynamic>.from(raw)
        // The flow may have flattened the funding keys straight onto the
        // arguments map rather than nesting them, so read that shape too.
        : transferDetails;
    final b = PaymentMethodBreakdown.from(Map<String, dynamic>.from(md));
    if (b == null) return const [];
    final symbol =
        _currencySymbolFor((transferDetails['currency'] as String?) ?? 'NGN');
    return breakdownEntries(
      b,
      (minor) => '$symbol${(minor / 100).toStringAsFixed(2)}',
    );
  }

  /// Fold the funding rows into whatever the PDF was already going to print.
  ///
  /// Written back onto `transferDetails` because that whole map is what the
  /// PDF service receives — there is no separate argument for it, and the
  /// download and share paths both read the map rather than this widget.
  void _attachFundingRowsForPdf() {
    final rows = _fundingRows;
    if (rows.isEmpty) return;
    final existing = transferDetails['extraRows'];
    final merged = <MapEntry<String, String>>[
      if (existing is List<MapEntry<String, String>>) ...existing,
      ...rows,
    ];
    // De-duplicated by label: download, then share, then download again must
    // not print "Primary payment method" three times.
    final seen = <String>{};
    transferDetails['extraRows'] = [
      for (final e in merged)
        if (seen.add(e.key)) e,
    ];
  }

  static String _currencySymbolFor(String code) {
    switch (code.toUpperCase()) {
      case 'NGN':
        return '\u20a6';
      case 'GBP':
        return '\u00a3';
      case 'USD':
        return '\u0024';
      case 'EUR':
        return '\u20ac';
      default:
        return '';
    }
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
        return 'Completed';
      case 'pending':
      case 'processing':
        return 'Pending';
      case 'failed':
        return 'Failed';
      case 'scheduled':
        return 'Scheduled';
      case 'partial_success':
        return 'Partially Completed';
      case 'awaiting_webhook':
        return 'Processing';
      // PAY WITH CRYPTO. Without this the default branch renders the raw
      // token as "Awaiting Crypto Funding", which reads like a fault rather
      // than the ordinary wait it is.
      case 'awaiting_crypto_funding':
        return 'Converting crypto';
      case 'reversed':
        return 'Reversed';
      case 'refunded':
        return 'Refunded';
      default:
        // Raw backend tokens (e.g. schedule_executing) read as labels.
        return status
            .split('_')
            .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
            .join(' ');
    }
  }

  /// On-screen currency symbol. Renders the REAL glyph (₦, £, €, $, R, GH₵,
  /// KSh) so amounts read naturally; falls back to the ISO code + a trailing
  /// space when we have no glyph. The shared PDF (`TagPayPdfService`) applies
  /// its own ASCII-safe mapping, so a glyph here is safe.
  String _currencySymbol(String currency) {
    final code = currency.trim().toUpperCase();
    final sym = CurrencyUtils.getSymbol(code);
    return sym == code ? '$sym ' : sym;
  }

  // ── Redo REMOVED ──────────────────────────────────────────────────────────
  // The receipt used to carry a "Redo" CTA driven by `redoRoute`/`redoArgs`.
  // It did not work: the flow screens that build this receipt synthesize a
  // result with NO account ids, so `redoArgs` reduced to `{amount}` and the
  // wallet flow reopened on its "Select Accounts" step with both slots empty —
  // the user was asked to rebuild a transfer they had just made. It also used
  // `Get.offNamed`, which REPLACED the receipt, so Back could not return to it.
  //
  // Repeating a transfer now lives where the data to repeat it actually
  // exists: the transaction row, via `RepeatTransfer` (see
  // `transaction_history/utils/repeat_transfer.dart`), which reconstructs the
  // payee and pre-fills the send-funds form so only the PIN remains.
  //
  // `redoRoute`/`redoArgs` may still be present in payloads built by older
  // call sites; they are simply ignored here.

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 8.h),
      child: Row(
        children: [
          Expanded(
            child: _actionButton(
              icon: _isDownloading ? null : Icons.download_outlined,
              label: 'Download',
              isLoading: _isDownloading,
              onTap: _isDownloading ? () {} : _downloadReceipt,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _actionButton(
              icon: _isSharing ? null : Icons.share_outlined,
              label: 'Share',
              isLoading: _isSharing,
              onTap: _isSharing ? () {} : _shareReceipt,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    IconData? icon,
    required String label,
    required VoidCallback onTap,
    bool isLoading = false,
    bool isPrimary = false,
  }) {
    return Material(
      color: isPrimary
          ? const Color.fromARGB(255, 78, 3, 208)
          : const Color(0xFF1F1F1F),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                LazerVaultLoader.tiny()
              else if (icon != null)
                Icon(icon, color: Colors.white, size: 18.sp),
              if (!isLoading && icon != null) SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
