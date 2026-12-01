import 'package:flutter/material.dart';
import 'package:lazervault/core/services/active_account_snapshot.dart';
import 'package:flutter/services.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lazervault/core/services/account_manager.dart';
import 'package:lazervault/core/shared_widgets/service_entrance_animation.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/services/locale_manager.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/utils/currency_utils.dart';
import 'package:uuid/uuid.dart';
import 'package:lazervault/src/features/funds/cubit/batch_transfer_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/batch_transfer_state.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_transfer_receipt_builder.dart';
import 'package:lazervault/src/core/services/analytics_service.dart';
import 'package:lazervault/src/features/account_cards_summary/domain/entities/account_summary_entity.dart';
import 'package:lazervault/src/features/transaction_pin/mixins/transaction_pin_mixin.dart';
import 'package:lazervault/src/features/transaction_pin/services/transaction_pin_service.dart';
import 'package:lazervault/src/features/funds/cubit/saved_batches_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/saved_batches_state.dart';
import 'package:lazervault/src/features/funds/domain/entities/batch_transfer_entity.dart';
import 'package:lazervault/src/features/funds/domain/entities/saved_batch_entity.dart';
import 'package:lazervault/src/features/funds/presentation/widgets/batch_transfer/batch_transfer_form.dart';
import 'package:lazervault/src/features/recipients/data/models/recipient_model.dart';
import 'package:lazervault/src/features/funds/presentation/send_funds_launcher.dart';
import 'package:lazervault/src/features/recipients/presentation/cubit/recipient_cubit.dart';
import 'package:lazervault/src/features/recipients/presentation/cubit/recipient_state.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_state.dart';
import 'package:lazervault/src/features/widgets/service_voice_button.dart';
import 'package:lazervault/src/features/funds/presentation/widgets/batch_transfer/batch_transfer_theme.dart';
import 'package:lazervault/src/features/microservice_chat/presentation/widgets/microservice_chat_icon.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import 'package:lazervault/core/navigation/back_or_home.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';

/// Landing screen for the Batch Transfer surface. Switches the previous
/// nested `Column → Expanded(SingleChildScrollView(Column))` layout —
/// where Recent History sat below the fold and could not be reached
/// without scrolling past the entire form — to a sectioned, bounded
/// layout that mirrors the electricity-bill home pattern: each section
/// is a card with deterministic height, sitting inside one outer scroll
/// view so saved batches + recent history are visible without scrolling.
class BatchTransferScreen extends StatefulWidget {
  const BatchTransferScreen({super.key});

  @override
  State<BatchTransferScreen> createState() => _BatchTransferScreenState();
}

class _BatchTransferScreenState extends State<BatchTransferScreen>
    with TransactionPinMixin {
  @override
  ITransactionPinService get transactionPinService =>
      GetIt.I<ITransactionPinService>();

  final SavedBatchesCubit _savedBatchesCubit =
      serviceLocator<SavedBatchesCubit>();
  // Shared across the Beneficiaries section + the in-page form so saving a
  // recipient in the form refreshes the beneficiaries list automatically.
  final RecipientCubit _recipientCubit = serviceLocator<RecipientCubit>();

  // Live handle to whichever BatchTransferForm variant is mounted, so the
  // Beneficiaries strip can toggle people in/out of the batch and render
  // their membership ring. Long and short flow are mutually exclusive in the
  // tree, so one key serves both.
  final GlobalKey<BatchTransferFormState> _formKey =
      GlobalKey<BatchTransferFormState>();

  // ── Short-flow state ──────────────────────────────────────────────────────
  // Resolved in build() from Get.arguments (explicit) falling back to the
  // admin-toggled FeatureFlag, so every entry point honours the toggle.
  bool _shortFlow = false;
  bool _shortBusy = false;
  // Compact "send later" schedule (short flow only; the long flow schedules on
  // its dedicated Review screen).
  bool _isScheduled = false;
  DateTime? _scheduledDate;
  TimeOfDay? _scheduledTime;

  @override
  void initState() {
    super.initState();
    // Recent batch history.
    context
        .read<BatchTransferCubit>()
        .loadBatchTransferHistory(page: 1, pageSize: 5);
    // Saved batch drafts (kept on a separate cubit so the in-page form's
    // state machine is untouched).
    _savedBatchesCubit.load();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadBeneficiaries();
      final arguments = Get.arguments as Map<String, dynamic>?;
      // Telemetry: batch screen view (flow = short/long, resolved like build()).
      final isShort = (arguments?['shortFlow'] as bool?) ??
          (FeatureFlags.batchTransferShortFlow &&
              (arguments == null || arguments['split_type'] == null));
      AnalyticsService.instance
          .trackBatchTransferScreen(isShort ? 'short' : 'long');
      if (arguments != null && arguments['split_type'] != null) {
        _navigateToReviewForSplitBill(arguments);
      }
    });
  }

  void _loadBeneficiaries({bool forceRefresh = false}) {
    final authState = context.read<AuthenticationCubit>().state;
    if (authState is AuthenticatedState) {
      _recipientCubit.getRecipients(
        accessToken: authState.profile.session.accessToken,
        forceRefresh: forceRefresh,
      );
    }
  }

  @override
  void dispose() {
    _savedBatchesCubit.close();
    _recipientCubit.close();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    context
        .read<BatchTransferCubit>()
        .loadBatchTransferHistory(page: 1, pageSize: 5);
    _loadBeneficiaries(forceRefresh: true);
    await _savedBatchesCubit.refresh();
  }

  void _navigateToReviewForSplitBill(Map<String, dynamic> splitArgs) {
    final participants = splitArgs['participants'] as List<dynamic>? ?? [];
    final amounts = splitArgs['amounts'] as Map<String, int>? ?? {};
    final description = splitArgs['description'] as String? ?? 'Split Bill';
    final currency = splitArgs['currency'] as String? ?? 'NGN';
    final currencySymbol = splitArgs['currencySymbol'] as String? ?? '₦';

    final recipients = <BatchTransferRecipient>[];
    final recipientNames = <String, String>{};

    for (final participant in participants) {
      final recipientModel = participant as RecipientModel;
      final amountMinorUnits = amounts[recipientModel.id] ?? 0;
      // SendFunds parity: split-bill participants are LazerVault users —
      // explicit internal type, USER ID in to_account_id, display value in
      // the number field.
      final internalId = recipientModel.internalUserId ?? '';
      recipients.add(BatchTransferRecipient(
        toAccountNumber: recipientModel.accountNumber,
        toAccountId:
            internalId.isNotEmpty ? internalId : recipientModel.accountNumber,
        transferType: 'internal',
        amount: Int64(amountMinorUnits),
        reference: description,
      ));
      recipientNames[recipientModel.accountNumber] = recipientModel.name;
    }

    final accountManager = GetIt.I<AccountManager>();
    // activeAccountId already holds the SPENDING account id (family-safe).
    final fromAccountId =
        accountManager.activeAccountId ?? activeAccountSnapshot()?.id ?? '0';

    Get.offNamed(
      AppRoutes.batchTransferReview,
      arguments: {
        'recipients': recipients,
        'recipientNames': recipientNames,
        'fromAccountId': fromAccountId,
        'totalAmount': splitArgs['totalAmount'],
        'totalAmountMinorUnits': splitArgs['totalAmountMinorUnits'],
        'description': description,
        'split_type': splitArgs['split_type'],
        'currency': currency,
        'currencySymbol': currencySymbol,
        'myShare': splitArgs['myShare'],
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments as Map<String, dynamic>?;
    // Short flow when explicitly requested OR when the admin flag is on. Split
    // bills (split_type) always use the long review flow.
    _shortFlow = (arguments?['shortFlow'] as bool?) ??
        (FeatureFlags.batchTransferShortFlow &&
            (arguments == null || arguments['split_type'] == null));
    return BlocProvider<SavedBatchesCubit>.value(
      value: _savedBatchesCubit,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: btBackground,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: btBackground,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: ServiceEntranceAnimation(
                    child: _shortFlow
                        ? _buildShortBody(arguments)
                        : RefreshIndicator(
                            onRefresh: _onRefresh,
                            color: btBlue,
                            backgroundColor: btCard,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 6.h),
                                  _buildQuickInfoBar(),
                                  SizedBox(height: 14.h),
                                  _buildSavedBatchesSection(),
                                  SizedBox(height: 14.h),
                                  BlocProvider<RecipientCubit>.value(
                                    value: _recipientCubit,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Beneficiaries strip removed: saved
                                        // recipients live in the Add-Recipients
                                        // sheet's Saved tab — one surface, no
                                        // duplicate mental model.
                                        BatchTransferForm(
                                          key: _formKey,
                                          preSelectedRecipients: arguments?[
                                              'preSelectedRecipients'],
                                          isRepeatTransaction: arguments?[
                                                  'isRepeatTransaction'] ??
                                              false,
                                          batchReference:
                                              arguments?['batchReference'],
                                        ),
                                      ],
                                    ),
                                  ),
                                  _buildRecentHistory(),
                                  SizedBox(height: 24.h),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Short flow: compose → PIN → receipt ───────────────────────────────────
  // Lean body: just the compact schedule toggle + the recipient form (reused
  // verbatim, shortFlow:true). No saved-batches / beneficiary carousel /
  // history. The form's Proceed hands the built payload to [_runShortBatch].
  Widget _buildShortBody(Map<String, dynamic>? arguments) {
    return BlocProvider<RecipientCubit>.value(
      value: _recipientCubit,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8.h),
            _buildShortScheduleToggle(),
            SizedBox(height: 8.h),
            BatchTransferForm(
              key: _formKey,
              preSelectedRecipients: arguments?['preSelectedRecipients'],
              isRepeatTransaction: arguments?['isRepeatTransaction'] ?? false,
              batchReference: arguments?['batchReference'],
              shortFlow: true,
              proceedLabel: _isScheduled ? 'Schedule Batch' : 'Send to All',
              onShortSubmit: _runShortBatch,
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  DateTime? get _scheduledDateTime {
    if (!_isScheduled || _scheduledDate == null) return null;
    final time = _scheduledTime ?? const TimeOfDay(hour: 9, minute: 0);
    return DateTime(_scheduledDate!.year, _scheduledDate!.month,
        _scheduledDate!.day, time.hour, time.minute);
  }

  Future<void> _selectShortScheduleDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate:
          _scheduledDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().add(const Duration(hours: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date != null && mounted) {
      setState(() => _scheduledDate = date);
      final time = await showTimePicker(
        context: context,
        initialTime: _scheduledTime ?? const TimeOfDay(hour: 9, minute: 0),
      );
      if (time != null && mounted) setState(() => _scheduledTime = time);
    }
  }

  Widget _buildShortScheduleToggle() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: btCard,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
              color: _isScheduled ? btOrange.withValues(alpha: 0.4) : btBorder),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.schedule_outlined, color: btOrange, size: 20.sp),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    _isScheduled
                        ? 'Scheduled, runs at the chosen time'
                        : 'Send later',
                    style: GoogleFonts.inter(
                        color: btTextPrimary,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                Switch.adaptive(
                  value: _isScheduled,
                  activeThumbColor: btOrange,
                  onChanged: (v) {
                    setState(() => _isScheduled = v);
                    if (v && _scheduledDate == null) _selectShortScheduleDate();
                  },
                ),
              ],
            ),
            if (_isScheduled)
              GestureDetector(
                onTap: _selectShortScheduleDate,
                child: Padding(
                  padding: EdgeInsets.only(top: 10.h),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          color: btOrange, size: 16.sp),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          _scheduledDate != null
                              ? '${DateFormat('EEE, MMM dd, yyyy').format(_scheduledDate!)}${_scheduledTime != null ? ' • ${_scheduledTime!.format(context)}' : ''}'
                              : 'Tap to pick date & time',
                          style: GoogleFonts.inter(
                              color: btTextSecondary, fontSize: 13.sp),
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: btTextTertiary, size: 18.sp),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Compute total, validate, run PIN (conditional) + dispatch + receipt inline.
  Future<void> _runShortBatch(Map<String, dynamic> transferData) async {
    if (_shortBusy) return;
    final recipients =
        transferData['recipients'] as List<BatchTransferRecipient>? ?? [];
    if (recipients.isEmpty) return;
    final totalAmount = recipients.fold<double>(
        0.0, (sum, r) => sum + (r.amount.toDouble() / 100));
    if (totalAmount <= 0) return;

    final currency = transferData['currency'] as String? ?? 'NGN';
    final currencySymbol = transferData['currencySymbol'] as String? ?? '₦';
    final selectedAccount =
        transferData['selectedAccount'] as AccountSummaryEntity?;

    // Client-side balance pre-check.
    // A ZERO HERE HARD-BLOCKS A FUNDED TRANSFER.
    //
    // The old fallback read AccountManager.activeAccountDetails, which nothing
    // in the app ever writes — so whenever `selectedAccount` was absent this
    // resolved to 0.0 and every batch, however small, was refused with
    // "Insufficient balance. Available: ₦0.00". The snapshot reads the live
    // summaries instead; a null from it means genuinely unknown, and an
    // unknown balance must not be the reason a transfer is blocked — the
    // server holds the funds and is the authority.
    final available = selectedAccount?.availableBalance ??
        activeAccountSnapshot()?.balanceMajor;
    if (available != null && totalAmount > available) {
      Get.snackbar('Insufficient balance',
          'Available: $currencySymbol${available.toStringAsFixed(2)}',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    // Validate schedule if set.
    final scheduledDt = _scheduledDateTime;
    if (_isScheduled) {
      if (scheduledDt == null) {
        Get.snackbar('Pick a time', 'Select a date and time for the schedule.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }
      if (scheduledDt
          .isBefore(DateTime.now().add(const Duration(minutes: 5)))) {
        Get.snackbar('Invalid time',
            'Scheduled time must be at least 5 minutes in the future.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }
    }

    // Enrich the payload for the receipt (sender info), mirroring the long flow.
    if (selectedAccount != null) {
      transferData['senderAccountName'] = selectedAccount.displayName;
      transferData['senderAccountInfo'] =
          '•••• ${selectedAccount.accountNumberLast4}';
    }
    if (_isScheduled && scheduledDt != null) {
      transferData['scheduledAt'] = scheduledDt.toUtc().toIso8601String();
      transferData['isScheduled'] = true;
    }

    final transactionId = 'batch_transfer_${const Uuid().v4()}';
    _shortBusy = true;
    try {
      if (FeatureFlags.batchTransferPinIsRequired) {
        final ok = await validateTransactionPin(
          context: context,
          transactionId: transactionId,
          transactionType: 'batch_transfer',
          amount: totalAmount,
          currency: currency,
          title: 'Confirm Batch Transfer',
          message:
              'Send to ${recipients.length} recipient${recipients.length == 1 ? '' : 's'} • $currencySymbol${totalAmount.toStringAsFixed(2)}',
          showProcessingPhase: true,
          onPinValidated: (token) async {
            await _dispatchShortBatchAndAwait(
                transferData, transactionId, token, scheduledDt);
          },
        );
        if (!ok) return;
        _navShortReceipt();
      } else {
        await _dispatchShortBatchAndAwait(
            transferData, transactionId, '', scheduledDt);
        if (mounted) _navShortReceipt();
      }
    } catch (e) {
      Get.snackbar('Batch transfer failed',
          e.toString().replaceAll('Exception:', '').trim(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      _shortBusy = false;
    }
  }

  Map<String, dynamic>? _shortPendingReceipt;

  Future<void> _dispatchShortBatchAndAwait(
    Map<String, dynamic> transferData,
    String transactionId,
    String verificationToken,
    DateTime? scheduledDt,
  ) async {
    final cubit = context.read<BatchTransferCubit>();
    final recipients =
        transferData['recipients'] as List<BatchTransferRecipient>? ?? [];
    final fromAccountId = transferData['fromAccountId'] as String? ?? '';

    cubit.initiateBatchTransfer(
      fromAccountId: fromAccountId,
      recipients: recipients,
      transactionId: transactionId,
      verificationToken: verificationToken,
      scheduledAt: scheduledDt,
    );

    // Await a terminal state (mirror the long flow's 90s budget). All
    // resolved/async lifecycle states route to the receipt; only hard
    // failure / network error surface as an error.
    final terminal = await cubit.stream
        .firstWhere((s) =>
            s is BatchTransferSuccess ||
            s is BatchTransferPartialSuccess ||
            s is BatchTransferPendingAsync ||
            s is BatchTransferRefundPending ||
            s is BatchTransferPendingVerification ||
            s is BatchTransferAutoReleased ||
            s is BatchTransferManualReview ||
            s is BatchTransferFailure ||
            s is BatchTransferNetworkError)
        .timeout(const Duration(seconds: 90), onTimeout: () => cubit.state);

    final response = _responseOf(terminal);
    if (response == null) {
      if (terminal is BatchTransferNetworkError) {
        AnalyticsService.instance
            .trackBatchTransferOutcome(outcome: 'network_error', flow: 'short');
        throw Exception(terminal.message);
      }
      AnalyticsService.instance
          .trackBatchTransferOutcome(outcome: 'failed', flow: 'short');
      if (terminal is BatchTransferFailure) throw Exception(terminal.message);
      throw Exception(
          'Batch transfer is taking longer than expected. Check your history before retrying.');
    }
    // Telemetry: client-observed batch outcome (normalize the server status).
    final st = response.status.toLowerCase();
    final outcome = st.contains('partial')
        ? 'partial'
        : (st == 'completed'
            ? 'completed'
            : (st == 'failed' ? 'failed' : 'processing'));
    AnalyticsService.instance
        .trackBatchTransferOutcome(outcome: outcome, flow: 'short');
    AnalyticsService.instance.trackBatchTransferSettled(status: outcome);
    _shortPendingReceipt = buildBatchReceiptData(
      response,
      transferData,
      isScheduled: _isScheduled,
      scheduledAt: transferData['scheduledAt'] as String?,
    );
  }

  BatchTransferEntity? _responseOf(BatchTransferState s) {
    if (s is BatchTransferSuccess) return s.response;
    if (s is BatchTransferPartialSuccess) return s.response;
    if (s is BatchTransferPendingAsync) return s.response;
    if (s is BatchTransferRefundPending) return s.response;
    if (s is BatchTransferPendingVerification) return s.response;
    if (s is BatchTransferAutoReleased) return s.response;
    if (s is BatchTransferManualReview) return s.response;
    return null;
  }

  void _navShortReceipt() {
    if (_shortPendingReceipt != null) {
      offAllKeepingHome(AppRoutes.transferProof,
          arguments: _shortPendingReceipt);
    }
  }

  // ── Beneficiaries section ────────────────────────────────────────────────
  String? get _accessToken {
    final s = context.read<AuthenticationCubit>().state;
    return s is AuthenticatedState ? s.profile.session.accessToken : null;
  }

  // ignore: unused_element
  Widget _buildBeneficiariesSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: btCard,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: btBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.people_alt_outlined, color: btBlue, size: 18.sp),
                SizedBox(width: 8.w),
                Text('Beneficiaries',
                    style: GoogleFonts.inter(
                        color: btTextPrimary,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700)),
                const Spacer(),
                GestureDetector(
                  onTap: _openAddBeneficiarySheet,
                  child: Row(
                    children: [
                      Icon(Icons.add_circle_outline,
                          color: btBlue, size: 16.sp),
                      SizedBox(width: 4.w),
                      Text('Add',
                          style: GoogleFonts.inter(
                              color: btBlue,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            BlocBuilder<RecipientCubit, RecipientState>(
              builder: (context, state) {
                if (state is RecipientLoading) {
                  return SizedBox(
                    height: 92.h,
                    child: Center(
                      child: LazerVaultLoader(size: 22),
                    ),
                  );
                }
                final recipients = state is RecipientLoaded
                    ? state.recipients
                    : const <RecipientModel>[];
                if (recipients.isEmpty) {
                  return _buildBeneficiariesEmpty();
                }
                return SizedBox(
                  height: 96.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recipients.length,
                    separatorBuilder: (_, __) => SizedBox(width: 12.w),
                    itemBuilder: (context, i) =>
                        _buildBeneficiaryChip(recipients[i]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _buildBeneficiariesEmpty() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 14.w),
      decoration: BoxDecoration(
        color: btCardElevated,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(Icons.bookmark_border_rounded,
              color: btTextTertiary, size: 26.sp),
          SizedBox(height: 8.h),
          Text('No beneficiaries yet',
              style: GoogleFonts.inter(
                  color: btTextSecondary,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600)),
          SizedBox(height: 4.h),
          Text(
            'Save recipients to reuse them. Toggle "Save to beneficiaries" when adding, or tap Add.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(color: btTextTertiary, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildBeneficiaryChip(RecipientModel r) {
    final isInternal =
        r.type == 'internal' || r.bankName.toLowerCase() == 'lazervault';
    final label = (r.alias != null && r.alias!.isNotEmpty) ? r.alias! : r.name;
    final initial = label.isNotEmpty ? label[0].toUpperCase() : '?';
    final inBatch = _formKey.currentState?.containsRecipient(r) ?? false;
    return GestureDetector(
      // Tap = toggle straight into/out of the batch (the ring + check show
      // membership, and the Add-Recipients sheet mirrors it). Long-press
      // keeps the manage options (send once / rename / delete).
      onTap: () {
        final form = _formKey.currentState;
        if (form == null) return;
        setState(() {
          if (inBatch) {
            form.removeSavedRecipient(r);
          } else {
            form.addSavedRecipient(r);
          }
        });
      },
      onLongPress: () => _showBeneficiaryOptions(r),
      child: SizedBox(
        width: 72.w,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    color: (isInternal ? btBlue : btOrange)
                        .withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: inBatch
                            ? btGreen
                            : (isInternal ? btBlue : btOrange)
                                .withValues(alpha: 0.4),
                        width: inBatch ? 2 : 1),
                  ),
                  alignment: Alignment.center,
                  child: Text(initial,
                      style: GoogleFonts.inter(
                          color: isInternal ? btBlueLight : btOrange,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700)),
                ),
                if (inBatch)
                  Positioned(
                    right: -2.w,
                    bottom: -2.w,
                    child: Container(
                      width: 20.w,
                      height: 20.w,
                      decoration: const BoxDecoration(
                          color: btGreen, shape: BoxShape.circle),
                      child:
                          Icon(Icons.check, color: Colors.white, size: 13.sp),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 6.h),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    color: btTextPrimary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element
  void _showBeneficiaryOptions(RecipientModel r) {
    final isInternal =
        r.type == 'internal' || r.bankName.toLowerCase() == 'lazervault';
    final subtitle = isInternal
        ? 'Lazervault • ${r.name}'
        : '${r.displayBankName} •••• ${r.accountNumber.length >= 4 ? r.accountNumber.substring(r.accountNumber.length - 4) : r.accountNumber}';
    showAppGetBottomSheet(
      Container(
        decoration: BoxDecoration(
          color: btCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.only(top: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: btBorderLight,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22.r,
                      backgroundColor: (isInternal ? btBlue : btOrange)
                          .withValues(alpha: 0.15),
                      child: Text(
                        (r.alias?.isNotEmpty == true ? r.alias! : r.name)
                            .substring(0, 1)
                            .toUpperCase(),
                        style: GoogleFonts.inter(
                            color: isInternal ? btBlueLight : btOrange,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.alias?.isNotEmpty == true ? r.alias! : r.name,
                              style: GoogleFonts.inter(
                                  color: btTextPrimary,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700)),
                          Text(subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                  color: btTextSecondary, fontSize: 12.sp)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _optionTile(
                  (_formKey.currentState?.containsRecipient(r) ?? false)
                      ? Icons.person_remove_alt_1_outlined
                      : Icons.person_add_alt_1_outlined,
                  (_formKey.currentState?.containsRecipient(r) ?? false)
                      ? 'Remove from this batch'
                      : 'Add to this batch',
                  btGreen, () {
                Get.back();
                final form = _formKey.currentState;
                if (form == null) return;
                setState(() {
                  if (form.containsRecipient(r)) {
                    form.removeSavedRecipient(r);
                  } else {
                    form.addSavedRecipient(r);
                  }
                });
              }),
              _optionTile(Icons.send_rounded, 'Send money', btBlue, () {
                Get.back();
                _repeatToSendFunds(r);
              }),
              _optionTile(
                  Icons.drive_file_rename_outline, 'Rename', btTextPrimary, () {
                Get.back();
                _renameBeneficiary(r);
              }),
              _optionTile(Icons.delete_outline_rounded, 'Delete', btRed, () {
                Get.back();
                _deleteBeneficiary(r);
              }),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionTile(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color, size: 22.sp),
      title: Text(label,
          style: GoogleFonts.inter(
              color: color == btRed ? btRed : btTextPrimary,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600)),
    );
  }

  void _repeatToSendFunds(RecipientModel r) {
    // Pre-load this beneficiary into the single send-funds flow, honoring the
    // user's transfer-style choice (classic short vs standard long).
    SendFundsLauncher.open(recipient: r, autoContinue: true);
  }

  void _renameBeneficiary(RecipientModel r) {
    final controller = TextEditingController(text: r.alias ?? '');
    showAppGetBottomSheet(
      Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(Get.context!).viewInsets.bottom),
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: btCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rename beneficiary',
                  style: GoogleFonts.inter(
                      color: btTextPrimary,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700)),
              SizedBox(height: 6.h),
              Text('Give ${r.name} a nickname',
                  style: GoogleFonts.inter(
                      color: btTextSecondary, fontSize: 12.sp)),
              SizedBox(height: 14.h),
              TextField(
                controller: controller,
                autofocus: true,
                style: GoogleFonts.inter(color: btTextPrimary, fontSize: 14.sp),
                decoration: InputDecoration(
                  hintText: 'e.g. Mum, Supplier A',
                  hintStyle: GoogleFonts.inter(color: btTextTertiary),
                  filled: true,
                  fillColor: btCardElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final token = _accessToken;
                    if (token != null) {
                      _recipientCubit.updateAlias(
                        recipientId: r.id,
                        alias: controller.text.trim(),
                        accessToken: token,
                      );
                    }
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: btBlue,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                  ),
                  child: Text('Save',
                      style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _deleteBeneficiary(RecipientModel r) {
    Get.dialog(
      AlertDialog(
        backgroundColor: btCard,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: Text('Delete beneficiary?',
            style: GoogleFonts.inter(
                color: btTextPrimary, fontWeight: FontWeight.w700)),
        content: Text(
            'Remove ${r.alias?.isNotEmpty == true ? r.alias! : r.name} from your saved beneficiaries? This cannot be undone.',
            style: GoogleFonts.inter(color: btTextSecondary, fontSize: 13.sp)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel',
                style: GoogleFonts.inter(color: btTextSecondary)),
          ),
          TextButton(
            onPressed: () {
              final token = _accessToken;
              if (token != null) {
                _recipientCubit.deleteRecipient(
                    recipientId: r.id, accessToken: token);
              }
              Get.back();
            },
            child: Text('Delete',
                style: GoogleFonts.inter(
                    color: btRed, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  void _openAddBeneficiarySheet() {
    showAppBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider<RecipientCubit>.value(
        value: _recipientCubit,
        child: MultiSelectRecipientBottomSheet(
          alreadySelectedIds: const [],
          // Sheet persists the new recipient(s) via its own save toggle; we
          // just refresh the list so they appear immediately.
          onRecipientsSelected: (_) => _loadBeneficiaries(forceRefresh: true),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Get.back();
              } else {
                Get.offAllNamed(AppRoutes.dashboard);
              }
            },
            child: Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: btCardElevated,
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 18.sp),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Batch Transfer',
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700)),
                SizedBox(height: 2.h),
                Text('Send to multiple recipients at once',
                    style: GoogleFonts.inter(
                        color: btTextSecondary,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          ServiceVoiceButton(serviceName: 'transfers', iconColor: Colors.white),
          SizedBox(width: 8.w),
          MicroserviceChatIcon(
            serviceName: 'Batch Transfer',
            sourceContext: 'transfers',
            // Declare the screen's own context. Without it the agent only
            // loads its batch toolset when the message happens to trip a
            // comma/keyword heuristic, because the Go proxy this chat routes
            // through does not classify intent. "Pay my team" from the batch
            // screen would otherwise get single-transfer tools.
            seedEntities: const {'_mentioned_batch': true},
          ),
        ],
      ),
    );
  }

  Widget _buildQuickInfoBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: btCard,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            _buildInfoItem(
                icon: Icons.people_outline,
                label: 'Max Recipients',
                value: '20',
                color: btBlue),
            Container(width: 1, height: 36.h, color: btBorder),
            _buildInfoItem(
                icon: Icons.bolt_outlined,
                label: 'Fee',
                value: 'Free',
                color: btGreen),
            Container(width: 1, height: 36.h, color: btBorder),
            _buildInfoItem(
                icon: Icons.schedule_outlined,
                label: 'Schedule',
                value: 'Yes',
                color: btOrange),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(height: 6.h),
          Text(value,
              style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700)),
          SizedBox(height: 2.h),
          Text(label,
              style: GoogleFonts.inter(
                  color: btTextSecondary,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }

  /// Saved batches strip — fixed-height horizontal scroller with a
  /// "View all" link. Always visible (header + CTA) even when empty so
  /// users discover the feature; replaced by an inline empty hint when
  /// there are no drafts.
  Widget _buildSavedBatchesSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
        decoration: BoxDecoration(
          color: btCard,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bookmark_rounded, color: btBlue, size: 18.sp),
                SizedBox(width: 6.w),
                Text('Saved Batches',
                    style: GoogleFonts.inter(
                        color: btTextPrimary,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                GestureDetector(
                  onTap: () async {
                    await Get.toNamed(AppRoutes.savedBatches);
                    if (mounted) _savedBatchesCubit.refresh();
                  },
                  child: Text('View all',
                      style: GoogleFonts.inter(
                          color: btBlue,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            BlocBuilder<SavedBatchesCubit, SavedBatchesState>(
              builder: (context, state) {
                if (state is SavedBatchesLoading ||
                    state is SavedBatchesInitial) {
                  // Inline list-row loader — `.small()` (20px) matches
                  // the "Saved batches" row scale. `.large()` made the
                  // ribbon dominate the section.
                  return const Center(child: LazerVaultLoader.small());
                }
                if (state is SavedBatchesError) {
                  return _emptySavedBatches(
                      'Could not load saved batches. Pull to refresh.');
                }
                final batches = state is SavedBatchesLoaded
                    ? state.batches
                    : const <SavedBatchEntity>[];
                if (batches.isEmpty) {
                  return _emptySavedBatches(
                      'Save a batch on the review screen so you can re-send to the same recipients with one tap.');
                }
                final compact = batches.take(8).toList();
                return SizedBox(
                  height: 96.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: compact.length,
                    separatorBuilder: (_, __) => SizedBox(width: 10.w),
                    itemBuilder: (ctx, i) => _buildSavedBatchChip(compact[i]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptySavedBatches(String message) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Text(message,
          style: GoogleFonts.inter(color: btTextSecondary, fontSize: 11.sp)),
    );
  }

  Widget _buildSavedBatchChip(SavedBatchEntity batch) {
    final symbol = CurrencyUtils.getSymbol(batch.currency);
    return GestureDetector(
      onTap: () async {
        await Get.toNamed(AppRoutes.savedBatchDetail,
            arguments: {'savedBatchId': batch.id});
        if (mounted) _savedBatchesCubit.refresh();
      },
      child: Container(
        width: 180.w,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: btBackground,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: btBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              batch.name.isEmpty ? 'Untitled batch' : batch.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                  color: btTextPrimary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Text('$symbol${batch.totalAmount.toStringAsFixed(2)}',
                style: GoogleFonts.inter(
                    color: btBlue,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700)),
            SizedBox(height: 4.h),
            Text(
                '${batch.itemCount} recipient${batch.itemCount == 1 ? '' : 's'}',
                style:
                    GoogleFonts.inter(color: btTextSecondary, fontSize: 10.sp)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentHistory() {
    return BlocBuilder<BatchTransferCubit, BatchTransferState>(
      builder: (context, state) {
        if (state is BatchTransferHistoryLoaded && state.batches.isNotEmpty) {
          final activeCurrency = GetIt.I<LocaleManager>().currentCurrency;
          final filtered = state.batches
              .where((b) =>
                  b.currency.toUpperCase() == activeCurrency.toUpperCase())
              .toList();
          if (filtered.isEmpty) return const SizedBox.shrink();
          final recentBatches = filtered.take(3).toList();
          return Padding(
            padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Transfers',
                        style: GoogleFonts.inter(
                            color: btTextPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600)),
                    GestureDetector(
                      onTap: () async {
                        await Get.toNamed(AppRoutes.batchTransferHistory);
                        if (mounted) {
                          context
                              .read<BatchTransferCubit>()
                              .loadBatchTransferHistory(page: 1, pageSize: 5);
                        }
                      },
                      child: Text('View All',
                          style: GoogleFonts.inter(
                              color: btBlue,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                ...recentBatches.map((batch) => _buildRecentBatchTile(batch)),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildRecentBatchTile(BatchTransferHistoryEntity batch) {
    final statusColor = batchStatusColor(batch.status);
    final currencySymbol = CurrencyUtils.getSymbol(batch.currency);
    final dateStr = DateFormat('MMM dd, yyyy • HH:mm').format(batch.createdAt);

    return GestureDetector(
      onTap: () async {
        await Get.toNamed(AppRoutes.batchTransferDetail,
            arguments: {'batchId': batch.batchId});
        if (mounted) {
          context
              .read<BatchTransferCubit>()
              .loadBatchTransferHistory(page: 1, pageSize: 5);
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: btCard,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Icons.send_rounded, color: statusColor, size: 18.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$currencySymbol${batch.totalAmount.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                          color: btTextPrimary,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 2.h),
                  Text(
                      '${batch.totalRecipients} recipient${batch.totalRecipients == 1 ? '' : 's'} • $dateStr',
                      style: GoogleFonts.inter(
                          color: btTextTertiary, fontSize: 11.sp)),
                ],
              ),
            ),
            buildBatchStatusBadge(batch.status),
          ],
        ),
      ),
    );
  }
}
