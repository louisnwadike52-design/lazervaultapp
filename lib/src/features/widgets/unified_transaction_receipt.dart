import 'dart:io';
import 'package:lazervault/src/features/crypto_pay/domain/payment_method_breakdown.dart';
import 'package:lazervault/src/features/gift_cards/utils/gift_card_txn_details.dart';
import 'package:lazervault/src/features/gift_cards/domain/entities/gift_card_entity.dart';
import 'package:lazervault/src/features/gift_cards/domain/repositories/i_gift_card_repository.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';

import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/core/widgets/bank_logo.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:lazervault/src/features/crypto/utils/crypto_receipt_fields.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/src/features/crypto/presentation/widgets/crypto_asset_avatar.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_state.dart';
import 'package:lazervault/src/features/tag_pay/services/tag_pay_pdf_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:lazervault/core/utils/transfer_bank_display.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import 'package:lazervault/src/features/widgets/receipt_metadata_humanizer.dart';
import 'package:lazervault/src/features/escrow/utils/escrow_receipt_fields.dart';
import 'package:lazervault/src/features/ticketing/utils/ticket_receipt_fields.dart';
import 'package:lazervault/src/features/invoice/utils/invoice_receipt_fields.dart';
import 'package:lazervault/core/widgets/app_bottom_sheet.dart';
part 'unified_transaction_receipt_widgets.dart';

/// The business-flow service types that produce a receipt.
const Set<TransactionServiceType> kBusinessReceiptServiceTypes = {
  TransactionServiceType.sale,
  TransactionServiceType.expense,
  TransactionServiceType.payroll,
  TransactionServiceType.purchaseOrder,
  // Tax covers both the VAT and WHT record screens. Filed with a return, so
  // of all of these it is the one most likely to be asked for as a document
  // rather than looked at once.
  TransactionServiceType.tax,
};

/// Detail rows for a business receipt, carried into the saved document.
///
/// The business flows already write DISPLAY-READY labels into metadata
/// ("Payment method", "Quantity", "Customer"), which is what the on-screen
/// Details list renders. So unlike the bill rows — which map a dozen provider
/// spellings onto one label — these pass through, and the saved PDF shows
/// exactly what the screen showed.
///
/// Preferred keys first so the order is stable across sales, then anything
/// else the flow attached, so a field added later reaches the document
/// without another edit here.
///
/// Top-level and pure so it can be tested without building the screen: the
/// bug this fixes was a saved document quietly carrying less than the screen,
/// which is only catchable by asserting on the rows themselves.
List<MapEntry<String, String>> businessReceiptRows(UnifiedTransaction tx) {
  if (!kBusinessReceiptServiceTypes.contains(tx.serviceType)) return const [];
  final md = tx.metadata ?? const <String, dynamic>{};
  final rows = <MapEntry<String, String>>[];
  final seen = <String>{};

  void add(String label, String value) {
    final v = value.trim();
    if (v.isEmpty) return;
    rows.add(MapEntry(label, v));
    seen.add(label);
  }

  final description = tx.description?.trim() ?? '';
  if (description.isNotEmpty) add('Description', description);

  const preferred = [
    'Type',
    'Payment method',
    'Quantity',
    'Customer',
    'Supplier',
    'Vendor',
    'Employee',
    'Period',
    'Category',
    'Reference',
  ];
  for (final key in preferred) {
    final v = md[key];
    if (v != null) add(key, v.toString());
  }
  for (final e in md.entries) {
    if (seen.contains(e.key)) continue;
    add(e.key, e.value?.toString() ?? '');
  }
  return rows;
}

class UnifiedTransactionReceipt extends StatefulWidget {
  final UnifiedTransaction transaction;
  final bool fromHistory;

  /// When false the "Download" action is hidden (e.g. RMB shows Share + Repeat
  /// instead). Defaults true so every existing receipt is unchanged.
  final bool showDownload;

  /// When non-null a "Repeat transaction" action is shown; tapping it invokes
  /// this callback (used to re-open a send flow prefilled from this receipt).
  final VoidCallback? onRepeat;

  /// Label + accent colour for the repeat action (defaults suit any service).
  final String repeatLabel;
  final Color? repeatColor;

  /// When set, the receipt body becomes pull-to-refresh — used by receipts
  /// whose status can still change (crypto send/buy/swap/sell polling) so the
  /// user can force a status re-check with the familiar gesture.
  final Future<void> Function()? onRefresh;

  const UnifiedTransactionReceipt({
    super.key,
    required this.transaction,
    this.fromHistory = false,
    this.showDownload = true,
    this.onRepeat,
    // "Redo", not "Repeat transaction".
    //
    // The long label was truncated on the receipt's three-button action row
    // ("Download | Share | Repeat transact…"), and the shorter word is also the
    // clearer one: this re-opens Send Funds prefilled from the transfer, it does not
    // schedule a recurring one. "Repeat" reads like recurrence — which is what the
    // bill-reminder and plan-my-day sheets genuinely mean by it, so keeping the two
    // ideas under one word made both worse.
    this.repeatLabel = 'Send again',
    this.repeatColor,
    this.onRefresh,
  });

  @override
  State<UnifiedTransactionReceipt> createState() =>
      _UnifiedTransactionReceiptState();
}

class _UnifiedTransactionReceiptState extends State<UnifiedTransactionReceipt>
    with SingleTickerProviderStateMixin {
  static const _bgColor = Color(0xFF0A0A0A);
  static const _cardColor = Color(0xFF1F1F1F);
  static const _borderColor = Color(0xFF2D2D2D);
  static const _labelColor = Color(0xFF8E8E93);

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final ScreenshotController _screenshotController = ScreenshotController();
  final ValueNotifier<bool> _isCapturing = ValueNotifier(false);
  bool _isDownloading = false;
  bool _isSharing = false;

  UnifiedTransaction get tx => widget.transaction;

  /// Logged-in user's display name — the BENEFICIARY on an inflow receipt
  /// (the entity's counterparty is the sender there). Passed to the PDF
  /// builder so a received transfer's document names the right parties.
  String? get _currentUserName {
    try {
      final auth = serviceLocator<AuthenticationCubit>().state;
      if (auth is AuthenticatedState) {
        final u = auth.profile.user;
        final name = '${u.firstName} ${u.lastName}'.trim();
        return name.isEmpty ? null : name;
      }
    } catch (_) {
      // Fall through — the PDF prints 'You' when the name is unavailable.
    }
    return null;
  }

  /// The gift card behind this transaction, once resolved.
  ///
  /// A gift-card payout/refund/purchase arrived here as a bare amount plus an
  /// opaque SELL-/GC- reference: every surface could say how much moved and
  /// nothing about WHICH card. Resolved on open rather than carried in the
  /// transaction because the ledger credit is written through
  /// accounts.CreditAccount, which takes a description and no metadata.
  ///
  /// Null while loading AND on failure — the rows are simply absent, so a
  /// slow or failed lookup degrades to the receipt we had before rather than
  /// blocking it or showing placeholders on a document people forward.
  GiftCardTxnDetails? _giftCard;

  Future<void> _resolveGiftCard() async {
    if (tx.serviceType != TransactionServiceType.giftCard) return;
    final ref = giftCardReferenceIn(tx.transactionReference) ??
        giftCardReferenceIn(tx.description);
    if (ref == null) return;
    try {
      final repo = serviceLocator<IGiftCardRepository>();
      GiftCardTxnDetails? found;
      if (isGiftCardSaleReference(ref)) {
        final sales = await repo.getMySales();
        final cards = await repo.getSellableCards();
        final catalogue =
            cards.fold<List<SellableCard>>((_) => const [], (c) => c);
        sales.fold((_) => null, (list) {
          for (final sale in list) {
            if (sale.reference == ref) {
              found = GiftCardTxnDetails.fromSale(sale, catalogue);
              break;
            }
          }
        });
      } else {
        final owned = await repo.getUserGiftCards();
        owned.fold((_) => null, (list) {
          for (final card in list) {
            if (card.reference == ref) {
              found = GiftCardTxnDetails.fromCard(card);
              break;
            }
          }
        });
      }
      if (mounted && found != null && !found!.isEmpty) {
        setState(() => _giftCard = found);
      }
    } catch (_) {
      // Non-fatal — see the field note.
    }
  }

  @override
  void initState() {
    super.initState();
    _resolveGiftCard();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _isCapturing.dispose();
    super.dispose();
  }

  String get _reference {
    // Treat an empty string the same as absent — a proto string field defaults
    // to '' (not null), so `??` alone would let an empty reference through and
    // feed empty data to the QR BarcodeWidget.
    final ref = tx.displayReference;
    if (ref != null && ref.isNotEmpty) return ref;
    return tx.id;
  }

  bool get _isScheduledTransfer {
    final scheduledStr = tx.metadata?['scheduledAt']?.toString();
    if (scheduledStr != null && scheduledStr.isNotEmpty) return true;
    return tx.status == UnifiedTransactionStatus.pending &&
        tx.metadata?['status']?.toString().toLowerCase() == 'scheduled';
  }

  DateTime? get _scheduledDate {
    final scheduledStr = tx.metadata?['scheduledAt']?.toString();
    if (scheduledStr != null && scheduledStr.isNotEmpty) {
      return DateTime.tryParse(scheduledStr)?.toLocal();
    }
    return null;
  }

  /// Symbol for an ARBITRARY currency code — the invoice's own currency on a
  /// cross-currency payment, which need not be the leg's currency.
  ///
  /// Separate from [_currencySymbol] deliberately: that getter answers with a
  /// naira sign for anything it does not recognise, which is a safe default
  /// for the headline of a row whose currency we already know, and a wrong
  /// one for a code arriving from a document. Here an unknown code prints
  /// itself.
  static String _symbolForCurrency(String code) {
    switch (code.toUpperCase()) {
      case 'NGN':
        return '\u20a6';
      case 'GBP':
        return '\u00a3';
      case 'EUR':
        return '\u20ac';
      case 'ZAR':
        return 'R';
      case 'USD':
        return '\$';
      case 'CAD':
        return 'C\$';
      case 'AUD':
        return 'A\$';
      default:
        return '${code.toUpperCase()} ';
    }
  }

  /// The principal of an external transfer, when the merge resolved one.
  ///
  /// Read from metadata rather than a field because UnifiedTransaction carries
  /// a single `amount` by design — the ledger figure. See
  /// external_transfer_merge.dart for why both halves have to survive.
  double? get _externalPrincipal => _metaDouble('external_principal');

  /// The fee the SENDER paid, derived in the merge as ledger − payment.
  double? get _externalFee => _metaDouble('external_fee');

  double? _metaDouble(String key) {
    final v = tx.metadata?[key];
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  /// Money, in this transaction's own currency.
  ///
  /// Deliberately the same formatting as the headline amount so a reader is
  /// not comparing "₦1,123.00" against "1123.0" two lines apart.
  String _fmtMoney(double v) =>
      '$_currencySymbol${NumberFormat('#,##0.00').format(v)}';

  String get _currencySymbol {
    switch (tx.currency.toUpperCase()) {
      case 'NGN':
        return '\u20a6';
      case 'GBP':
        return '\u00a3';
      case 'EUR':
        return '\u20ac';
      case 'ZAR':
        return 'R';
      case 'USD':
        return '\$';
      case 'CAD':
        return 'C\$';
      case 'AUD':
        return 'A\$';
      default:
        return '\u20a6';
    }
  }

  String get _formattedAmount {
    // NO +/- sign on the headline (user directive 2026-09-14): colour alone
    // carries direction — green for an inflow, white for an outflow (see
    // _amountColor). The sign read as noise next to the coloured figure.
    // Crypto-denominated receipts (e.g. a send of "5.000000 USDT") pass a
    // pre-formatted override so we don't force fiat 2-decimal formatting.
    final override = tx.amountDisplayOverride;
    if (override != null && override.isNotEmpty) return override;
    final amt = NumberFormat('#,##0.00').format(tx.amount);
    return '$_currencySymbol$amt';
  }

  Color get _amountColor {
    // Direction is carried by colour only: green inflow, white outflow —
    // matching the history list's convention, minus the signs.
    if (tx.flow == TransactionFlow.incoming) return const Color(0xFF34C759);
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: _isCapturing,
          builder: (context, capturing, _) {
            return Column(
              children: [
                if (!capturing) _buildBackButton(),
                Expanded(
                  child: Screenshot(
                    controller: _screenshotController,
                    child: Container(
                      color: _bgColor,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Builder(builder: (context) {
                          final scroll = SingleChildScrollView(
                            physics: widget.onRefresh != null
                                ? const AlwaysScrollableScrollPhysics(
                                    parent: BouncingScrollPhysics())
                                : const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              children: [
                                if (capturing) _buildBrandingHeader(),
                                SizedBox(height: 8.h),
                                _buildHeader(),
                                SizedBox(height: 16.h),
                                _buildDetailsCard(),
                                if (!capturing) _buildOpenEscrowDealButton(),
                                if (!capturing) _buildOpenInvoiceButton(),
                                SizedBox(height: 24.h),
                                if (capturing) _buildBrandingFooter(),
                              ],
                            ),
                          );
                          if (widget.onRefresh == null) return scroll;
                          return RefreshIndicator(
                            onRefresh: widget.onRefresh!,
                            color: const Color(0xFF8B5CF6),
                            backgroundColor: _cardColor,
                            child: scroll,
                          );
                        }),
                      ),
                    ),
                  ),
                ),
                if (!capturing) _buildActionButtons(),
              ],
            );
          },
        ),
      ),
    );
  }

  /// "Open the escrow deal" — only on an escrow leg, and never in the
  /// exported document.
  ///
  /// A buyer's wallet carries exactly ONE escrow movement: the funding debit.
  /// The release moves pool money to the seller, so there is nothing to write
  /// on the buyer's ledger and inventing a zero-amount row would be a fake
  /// transaction. The deal itself is where the release, the delivery and the
  /// outcome live, so the receipt points at it instead of pretending to hold
  /// a history it does not have.
  Widget _buildOpenEscrowDealButton() {
    final dealId = (tx.metadata?['escrow_deal_id'] ?? '').toString().trim();
    if (dealId.isEmpty || !EscrowReceiptFields.describes(tx.metadata)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(top: 14.h),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () =>
              Get.toNamed(AppRoutes.escrowDetail, arguments: dealId),
          icon: Icon(Icons.receipt_long_outlined, size: 17.sp),
          label: Text('Open the escrow deal',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF8B5CF6),
            side: const BorderSide(color: Color(0xFF8B5CF6)),
            padding: EdgeInsets.symmetric(vertical: 13.h),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r)),
          ),
        ),
      ),
    );
  }

  /// "View the invoice" — only on a leg that carries the invoice's id, and
  /// never in the exported document.
  ///
  /// The receipt names the invoice, its parties and its totals; the invoice
  /// itself holds the line items, the notes and the shareable PDF. Pointing at
  /// it is what completes "which invoice was this" without duplicating the
  /// whole document onto a ledger row.
  ///
  /// Hidden when the row predates the stamped payload: there is no lookup by
  /// invoice NUMBER, so a button built from one would be dead. Those receipts
  /// still name the invoice — they just cannot open it.
  Widget _buildOpenInvoiceButton() {
    final invoiceId = InvoiceReceiptFields.idFrom(tx.metadata);
    if (invoiceId.isEmpty) return const SizedBox.shrink();
    // A creation/unlock FEE already opens the invoice when its history row is
    // tapped (TransactionReceiptRouter), so it never reaches this screen with
    // an id; guarding on the projection keeps the button to real payments.
    if (!InvoiceReceiptFields.describes(tx.metadata,
        description: tx.description, reference: tx.displayReference)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(top: 14.h),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => Get.toNamed(
            AppRoutes.invoiceDetails,
            arguments: {
              'invoiceId': invoiceId,
              // The payer reached this through the invoice they were SENT, so
              // the details screen must open in the recipient perspective;
              // the creator's own leg is a credit and opens as the sender.
              'isFromReceivedTab': tx.flow != TransactionFlow.incoming,
            },
          ),
          icon: Icon(Icons.description_outlined, size: 17.sp),
          label: Text('View the invoice',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF8B5CF6),
            side: const BorderSide(color: Color(0xFF8B5CF6)),
            padding: EdgeInsets.symmetric(vertical: 13.h),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r)),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 2.h, 12.w, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              if (widget.fromHistory) {
                Get.back();
              } else {
                Get.offAllNamed(AppRoutes.dashboard);
              }
            },
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 22.sp),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          // Logo + "LazerVault" wordmark (matches the normal transfer-flow
          // receipt header — see transfer_receipt_screen.dart).
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 28.w,
                height: 28.w,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.shield_outlined,
                  color: const Color(0xFF3B82F6),
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 7.w),
              Text(
                'Lazervault',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: 'Inter',
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Hero icon for a transfer receipt, chosen from the terminal status so a
  // failed/refunded transfer never shows the success tick.
  IconData _transferStatusIcon(UnifiedTransactionStatus status) {
    switch (status) {
      case UnifiedTransactionStatus.failed:
      case UnifiedTransactionStatus.cancelled:
      case UnifiedTransactionStatus.expired:
        return Icons.close;
      case UnifiedTransactionStatus.refunded:
        return Icons.undo_rounded;
      case UnifiedTransactionStatus.pending:
      case UnifiedTransactionStatus.processing:
      case UnifiedTransactionStatus.scheduled:
        return Icons.schedule_rounded;
      case UnifiedTransactionStatus.completed:
        return Icons.check;
    }
  }

  Widget _buildBrandingHeader() {
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Text(
        'Lazervault',
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          fontFamily: 'Inter',
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildBrandingFooter() {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Text(
        'Generated ${DateFormat('d MMM yyyy, h:mm a').format(DateTime.now())}',
        style: TextStyle(
          fontSize: 11.sp,
          color: _labelColor,
          fontFamily: 'Inter',
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isTransfer = tx.serviceType == TransactionServiceType.transfer;
    // Crypto receipts carry the traded asset's ticker (+ optional logo URL).
    // Render the REAL per-asset avatar (logo, or an initials chip) so a USDT
    // receipt shows the Tether identity — never the generic Bitcoin service
    // icon shared by every crypto receipt.
    final assetSymbol = tx.assetSymbol?.trim() ?? '';

    return Column(
      children: [
        // Success icon for transfers, per-asset avatar for crypto, or the
        // generic service icon for everything else.
        if (isTransfer)
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              // Status-aware hero: green check (completed), red close (failed),
              // amber refund (refunded), else the status color. No longer a
              // hard-coded green tick for every transfer regardless of outcome.
              color: tx.status.color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _transferStatusIcon(tx.status),
              color: Colors.white,
              size: 26.sp,
            ),
          )
        else if (assetSymbol.isNotEmpty)
          CryptoAssetAvatar(
            symbol: assetSymbol,
            imageUrl: tx.assetImageUrl,
            size: 48,
          )
        else
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: tx.serviceType.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              tx.serviceType.icon,
              color: tx.serviceType.color,
              size: 26.sp,
            ),
          ),
        SizedBox(height: 10.h),
        // FittedBox: crypto swap heroes are wide ("1.7 USDT → 1.08 XRP") —
        // scale down instead of wrapping/overflowing.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _formattedAmount,
            maxLines: 1,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w700,
              color: _amountColor,
              fontFamily: 'Inter',
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          tx.title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            fontFamily: 'Inter',
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 10.h),
        // Status and timestamp row - no background color, plain text
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              tx.status.displayName,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                // Completed=green, failed=red, refunded=amber (from the shared
                // status enum) instead of flat grey, so the outcome reads at a glance.
                color: tx.status.color,
                fontFamily: 'Inter',
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              '\u00b7',
              style: TextStyle(fontSize: 14.sp, color: _labelColor),
            ),
            SizedBox(width: 8.w),
            Text(
              DateFormat('d MMM yyyy, h:mm a').format(tx.createdAt),
              style: TextStyle(
                fontSize: 12.sp,
                color: _labelColor,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailsCard() {
    // Destination institution. Resolved through the shared helper so this
    // receipt, the dashboard history, the recipient history and the
    // select-recipients sheet all name the same institution for the same
    // transaction — and so an INTERNAL transfer shows "LazerVault" instead of
    // omitting the row entirely, which used to leave the one field that says
    // where the money went blank.
    final bankDisplay = TransferBankDisplay.resolve(
      tx.metadata,
      isTransfer: tx.serviceType == TransactionServiceType.transfer,
    );
    final bankName = bankDisplay?.name;
    final bankCode = bankDisplay?.code;

    // Crypto swap/send rows carry their legs in metadata (`op` stamped by
    // crypto-service). Render them as first-class From/To rows and swap-aware
    // Category/Currency values instead of raw key dumps + a misleading fiat
    // "Currency: NGN" on a USDT→XRP conversion.
    final md = tx.metadata ?? const <String, dynamic>{};
    final cryptoOp = (md['op']?.toString() ?? '').toLowerCase();
    final isSwap = cryptoOp == 'convert';
    final isSend = cryptoOp == 'send';
    final swapFromCcy = (md['from_currency']?.toString() ?? '').toUpperCase();
    final swapToCcy = (md['to_currency']?.toString() ?? '').toUpperCase();
    final swapFromAmt = md['from_amount']?.toString() ?? '';
    final swapToAmt = md['to_amount']?.toString() ?? '';
    final sendCcy = (md['currency']?.toString() ?? '').toUpperCase();

    // A CRYPTO TRADE RENDERS ONE FIELD SET, WHEREVER IT IS OPENED FROM.
    //
    // The crypto page and this widget used to produce different documents for
    // the same purchase — the page showed Description/Reference/Type/Category/
    // Currency/You receive/Rate/Total/Payment method/Settlement/Custody, and
    // this showed the ledger's own narration plus Balance before/after,
    // Transaction ID, Asset, Paid with, Asset amount, Order reference, each
    // deriving its total from a different column. The PDF and the share image
    // inherited whichever one the user happened to arrive through.
    //
    // crypto-service now stamps the trade as DATA on the ledger row, and
    // CryptoReceiptFields projects it. Rows that predate the payload are not
    // matched and keep today's generic rendering — projecting an empty field
    // set over them would make old receipts worse, not better.
    final cryptoRows = CryptoReceiptFields.rows(
      tx.metadata,
      fiatSymbol: _currencySymbol,
      reference: tx.displayReference,
    );
    if (cryptoRows.isNotEmpty) {
      return _detailsCardFrom([
        for (final r in cryptoRows) _DetailEntry(r.key, r.value),
      ]);
    }

    // AN ESCROW LEG RENDERS THE DEAL, NOT A BARE DEBIT.
    //
    // Escrow rows used to carry one metadata key (business_reference), so both
    // parties got the same anonymous debit-shaped document for two different
    // events: the buyer's "money is being held" and the seller's "you have
    // been paid". escrow-service now stamps the deal on all three legs and
    // EscrowReceiptFields projects it, naming both parties, separating the
    // item price from the fee, saying who bore the fee, and stating what
    // actually happened to the money.
    //
    // Rows predating the payload are not matched and keep today's rendering.
    final escrowRows = EscrowReceiptFields.rows(
      tx.metadata,
      fiatSymbol: _currencySymbol,
      reference: tx.displayReference,
    );
    if (escrowRows.isNotEmpty) {
      return _detailsCardFrom([
        for (final r in escrowRows)
          _DetailEntry(r.key, r.value,
              copyable: r.key == 'Escrow reference' ||
                  r.key == 'Transaction reference'),
      ]);
    }

    // A TICKETING LEG RENDERS THE ORDER, NOT A BARE DEBIT.
    //
    // Same shape and the same reason as escrow above: these rows carried only
    // "Tickets: <event>" and an amount, so a buyer could not see how many
    // tickets, what the fee was or who bore it, and an organiser's payout could
    // not say which event it settled. financial-products stamps the purchase on
    // the buyer's legs and the event on the organiser's payout, and
    // TicketReceiptFields projects whichever one this row is.
    //
    // Rows predating the payload are not matched and keep today's rendering.
    final ticketRows = TicketReceiptFields.rows(
      tx.metadata,
      fiatSymbol: _currencySymbol,
      reference: tx.displayReference,
    );
    if (ticketRows.isNotEmpty) {
      return _detailsCardFrom([
        for (final r in ticketRows)
          _DetailEntry(r.key, r.value,
              copyable: r.key == 'Ticket reference' ||
                  r.key == 'Transaction reference'),
      ]);
    }

    // AN INVOICE PAYMENT RENDERS THE INVOICE, NOT A BARE TRANSFER.
    //
    // invoice-service settles through core-payments, so the ledger legs are
    // `transfer_out` / `transfer_in` and the only trace of the invoice used to
    // be the narration "Invoice payment: INV-…". The receipt opened straight
    // after paying DID show the number, the parties and the total — but the
    // app had assembled those rows from the pay response and never persisted
    // them, so the copy people keep (history, and the PDF generated from it)
    // could not name the document at all.
    //
    // invoice-service now stamps the invoice on both legs and
    // InvoiceReceiptFields projects it. Rows that predate the payload still
    // recover the invoice NUMBER from the narration, so even those say which
    // invoice was paid; anything the row cannot supply is omitted rather than
    // invented. The leftover-metadata loop below still runs, so a fresh
    // receipt's extra rows (its message) are appended.
    final invoiceRows = InvoiceReceiptFields.rows(
      tx.metadata,
      currency: tx.currency,
      isIncoming: tx.flow == TransactionFlow.incoming,
      symbolFor: _symbolForCurrency,
      amountPaid: tx.amount,
      description: tx.description,
      reference: tx.displayReference,
      counterpartyName: tx.counterpartyName,
      counterpartyAccount: tx.counterpartyAccount,
    );

    final genericRows = <_DetailEntry>[
      if (isSwap && swapFromAmt.isNotEmpty && swapFromCcy.isNotEmpty)
        _DetailEntry('From', '$swapFromAmt $swapFromCcy'),
      if (isSwap && swapToAmt.isNotEmpty && swapToCcy.isNotEmpty)
        _DetailEntry('To', '$swapToAmt $swapToCcy'),
      // Counterparty info (recipient/sender details)
      if (tx.counterpartyName != null &&
          tx.counterpartyName!.isNotEmpty &&
          !_isPlaceholderValue(tx.counterpartyName!))
        _DetailEntry(
          tx.flow == TransactionFlow.incoming ? 'From' : 'To',
          tx.counterpartyName!,
        ),
      if (tx.counterpartyAccount != null && tx.counterpartyAccount!.isNotEmpty)
        _DetailEntry(
            _counterpartyAccountLabel(tx.serviceType), tx.counterpartyAccount!),
      if (bankName != null && bankName.isNotEmpty)
        _DetailEntry('Bank', bankName,
            logoBankName: bankName, logoBankCode: bankCode),
      // EXTERNAL TRANSFER: WHAT WAS SENT, WHAT IT COST, WHAT LEFT.
      //
      // The headline figure for an external transfer is the LEDGER amount —
      // principal plus fee, the money that actually left the account. That is
      // right for the sender's balance, and wrong as the only number on a
      // receipt they hand to the payee: a 200 transfer with a 23 fee showed a
      // single "223", telling the recipient 223 arrived when 200 did.
      // (Measured on prod 2026-11-02: every external transfer stored as
      // principal + 23.)
      //
      // mergeExternalTransfers now carries both halves, so the breakdown is
      // stated rather than inferred. Rendered only when a fee actually exists
      // — a zero-fee transfer gets no extra rows.
      //
      // THE FEE ROW IS SUPPRESSED ON AN INCOMING COPY, for the same reason the
      // metadata fee keys are: a fee is the SENDER's cost, and showing it to
      // the beneficiary bills them for something they never paid.
      if (_externalPrincipal != null)
        _DetailEntry('Amount sent', _fmtMoney(_externalPrincipal!)),
      if (_externalFee != null && tx.flow != TransactionFlow.incoming)
        _DetailEntry('Fee', _fmtMoney(_externalFee!)),
      if (_externalPrincipal != null &&
          _externalFee != null &&
          tx.flow != TransactionFlow.incoming)
        _DetailEntry(
            'Total paid', _fmtMoney(_externalPrincipal! + _externalFee!)),
      // PRIMARY / SECONDARY PAYMENT METHOD, above the description.
      //
      // Placed with the money rows rather than among Type/Category, because
      // "which of my balances did this come out of" is a question about the
      // amount, and it is the question a crypto-funded payment's receipt
      // exists to answer.
      ..._fundingRows.map((e) => _DetailEntry(e.key, e.value)),
      if (tx.description != null && !_isPlaceholderValue(tx.description!))
        _DetailEntry('Description', _cleanDescription(tx.description!)),
      if (tx.displayReference != null)
        _DetailEntry('Reference', tx.displayReference!, copyable: true),
      // BALANCE BEFORE / AFTER IS NOT ON A RECEIPT.
      //
      // A receipt answers "did this payment happen, for how much, to whom" —
      // and it is the one artefact built to be handed to somebody else. Both
      // this screen and its PDF have Download and Share, and the running
      // wallet balance either side of the movement is not the counterparty's
      // business. Sharing proof of a GBP100 transfer should not also disclose
      // that the sender holds GBP59,602.
      //
      // The figures still exist and are still reachable: they belong on the
      // STATEMENT OF ACCOUNT, which is an account-holder document reached
      // from the dashboard / account details / settings, where a running
      // balance is the entire point and nobody is sharing it as proof of one
      // payment. See transaction_export_helper.dart, which keeps them.
      // WHICH gift card this was. Placed above the generic rows because it is
      // the detail that makes the transaction recognisable; Type/Category say
      // the same thing for every gift-card row.
      if (_giftCard != null)
        ..._giftCard!.rows.map(
          (r) =>
              _DetailEntry(r.key, r.value, copyable: r.key == 'Card reference'),
        ),
      // An unmapped service type reads as "Type: Unknown" — noise, not
      // information. Hide the row instead.
      if (tx.serviceType != TransactionServiceType.unknown)
        _DetailEntry('Type', tx.serviceType.displayName),
      _DetailEntry(
        'Category',
        isSwap
            ? 'Swap'
            : tx.flow == TransactionFlow.incoming
                ? 'Credit'
                : tx.flow == TransactionFlow.outgoing
                    ? 'Debit'
                    : 'Neutral',
      ),
      _DetailEntry(
        'Currency',
        isSwap && swapFromCcy.isNotEmpty && swapToCcy.isNotEmpty
            ? '$swapFromCcy → $swapToCcy'
            : isSend && sendCcy.isNotEmpty
                ? sendCcy
                : tx.currency.toUpperCase(),
      ),
      // SendFunds/transfer receipts NEVER print the raw transaction id (user
      // directive 2026-09-14): the Reference row is the customer-facing
      // identifier. Other services keep it — except when it merely duplicates
      // the Reference value (same string under two labels reads broken, as on
      // invoice receipts whose reference IS the transaction id).
      if (tx.serviceType != TransactionServiceType.transfer &&
          tx.id != tx.transactionReference)
        _DetailEntry('Transaction ID', tx.id, copyable: true),
      if (_isScheduledTransfer)
        _DetailEntry(
          'Scheduled For',
          _scheduledDate != null
              ? DateFormat('d MMM yyyy, h:mm a').format(_scheduledDate!)
              : 'Scheduled',
        ),
    ];

    // The invoice projection OWNS the card when it describes the row: these
    // are the same labels, in the same order, that the post-payment receipt
    // shows — one definition, so the two can no longer disagree.
    final rows = invoiceRows.isEmpty
        ? genericRows
        : <_DetailEntry>[
            for (final r in invoiceRows)
              _DetailEntry(r.key, r.value,
                  copyable: r.key.endsWith('No.') || r.key == 'Reference'),
          ];

    // Add metadata rows (skip internal/already-shown keys)
    const baseHiddenKeys = {
      'scheduledAt', 'status',
      'balance_before', 'balance_after',
      // Rendered above as designed Amount sent / Fee / Total paid rows.
      // Without this they also appear raw ("External principal  200.0").
      'external_principal', 'external_fee',
      'bank_name', 'destination_bank_name', 'recipient_bank_name',
      'bank_code', 'destination_bank_code',
      'recipient_name', 'counterparty_name',
      'recipient_account', 'counterparty_account',
      // Payer/sender identity is already shown once via the To/From
      // (counterpartyName) + Account rows; these metadata keys (QR flow) would
      // otherwise print duplicate "Payer name / Sender name / Payer username"
      // rows. sender_name/recipient_name stay in metadata for the PDF From/To
      // lines; this only stops the WIDGET re-printing them.
      'sender_name', 'payer_name', 'payer_username',
      // OPS plumbing — meaningful in the admin dashboard's transaction
      // details (where the raw metadata is shown), never to the user.
      // e.g. "source: stale_transfer_reconciler" on a reconciler-settled
      // transfer read as noise/alarming on a customer receipt.
      // Group-contribution plumbing. `service` is the classifier's hint and the
      // three ids are internal joins — all four would otherwise print as raw
      // snake_case rows of UUIDs on a receipt whose whole job is to be legible.
      // group_name and contribution_title are deliberately NOT hidden: they are
      // the answer to "what did I pay for, and to whom".
      'service', 'group_id', 'contribution_id', 'contribution_payment_id',
      'source', 'reconciliation_source', 'rollback_trigger',
      'changed_by', 'recovered_by', 'reconciled_at',
      'provider', 'provider_ref', 'provider_reference',
      // THE INTERNAL GATEWAY/AGGREGATOR we route a bill through (vtuagent,
      // vtuafrica, vtpass, flutterwave, reloadly, epins). The customer
      // transacted with the BILLER (AEDC, DStv, MTN), never with our routing
      // rail, so naming it on a receipt is both meaningless to them and wrong
      // the moment the rail changes. Stays in the admin dashboard's raw view.
      'final_provider', 'finalProvider', 'gateway', 'payment_gateway',
      'idempotency_key', 'client_intent_id', 'webhook_event_id',
      // PROVIDER IDs. A customer receipt must not name the rail: `flw_id` is
      // Flutterwave's own reference and means nothing to the user, and the
      // active provider can be Nomba (or change again), so printing one
      // provider's id makes the document wrong the moment the rail switches.
      // The user-facing identifier is the transaction reference already shown
      // above; provider ids stay in the admin dashboard's raw metadata view.
      'flw_id', 'flwref', 'flw_ref', 'nomba_id', 'nomba_ref',
      'tx_ref', 'session_id',
      // THE REFERENCE IS ALREADY A FIRST-CLASS ROW above. Carrying it in
      // metadata too printed it twice under the same label, one line apart
      // (reported from a transfer receipt: "Reference TRF-transfer_4987…"
      // rendered above AND below the Transaction ID). Same value, same label,
      // no added information — it just makes a receipt look unreliable.
      'reference', 'transaction_reference', 'txn_reference', 'trx_reference',
      'payment_reference', 'order_reference',
      // PARTY IDs. A customer receipt identifies people by name/tag; raw
      // user/account UUIDs are admin-dashboard material only. (The shared
      // humanizer also hides any *_id party key and any bare-UUID value —
      // this list is belt-and-braces for the common spellings.)
      'user_id', 'sender_id', 'recipient_id', 'receiver_id', 'payer_id',
      'payee_id', 'beneficiary_id', 'counterparty_id', 'initiator_id',
      'sender_user_id', 'recipient_user_id', 'receiver_user_id',
      'from_user_id', 'to_user_id', 'account_id', 'source_account_id',
      'destination_account_id', 'recipient_account_id', 'wallet_id',
      // FEE ACCOUNTING. gross / charged / discount are the platform's own
      // revenue split — a three-way breakdown of OUR margin, not something the
      // customer is party to. They are kept in metadata deliberately as an
      // audit trail (see the banking-service webhook comment: "so a
      // statement/receipt/audit never has to re-derive from mutable config"),
      // and belong in admin auditing. What the customer is owed on a receipt is
      // what they were actually charged, which is already the amount row.
      'platform_fee_gross_kobo',
      'platform_fee_charged_kobo',
      'platform_fee_discount_kobo',
      // THE PROVIDER'S OWN FEE. banking-service stamps `provider_fee_kobo` on
      // the incoming credit of a deposit (webhook_nomba.go:227). It is what the
      // PSP charged US to move the money: the customer is not party to it, and
      // on a RECEIVER's receipt it is money they never paid.
      //
      // It also rendered RAW. The humanizer only formats keys containing
      // "minor" (receipt_metadata_humanizer.dart), and this one says "kobo", so
      // it fell through to the generic branch and printed the integer:
      // "Provider fee kobo   5000".
      'provider_fee_kobo',
      'provider_fee_minor',
      'provider_fee_minor_actual',
      'provider_fee_minor_estimate',
      // Added with the Nomba deposit split — same reasoning as the keys above,
      // and it rendered raw for the same reason ("Provider fee expected kobo
      // 1000"), because the humanizer only formats keys containing "minor".
      'provider_fee_expected_kobo',
      // PROVIDER PLUMBING, NOT A CUSTOMER REFERENCE.
      //
      // `alias_ref` is Nomba's AliasAccountReference — the id it uses to
      // resolve which virtual account a credit landed on, carried so the
      // deposit reconciler can match. It is meaningless to the customer and
      // sat directly above the reference they SHOULD quote, inviting them to
      // read out the wrong one to support.
      'alias_ref',
      // SEND-WITH-AUTO-BUY linking keys. crypto-service stamps these on the
      // top-up buy and the send so the two ledger rows can be paired and the
      // buy relabelled "Top-up for send"; they are internal joins, never
      // customer-facing. A legacy crypto_send row without `op` takes the
      // generic metadata loop, where `funded_by_topup` would otherwise print
      // raw as "Funded by topup  true" (the humanizer only drops bare-UUID
      // values, so send_autobuy_intent_id is already suppressed, but funds_send
      // and funded_by_topup are not).
      'funds_send', 'funded_by_topup', 'send_autobuy_intent_id',
    };
    // Swap/send legs are already rendered as first-class rows above (From/To/
    // Currency + the To counterparty), so the raw metadata keys would repeat
    // them at full ledger precision ("To amount: 1.080000000000000000").
    final hiddenKeys = {
      ...baseHiddenKeys,
      // Keys the invoice projection already rendered as designed rows. Without
      // this every value appears twice — once as "Invoice No." and once as a
      // raw `invoice_number` row one line below it.
      if (invoiceRows.isNotEmpty) ...InvoiceReceiptFields.consumedKeys,
      // THE RECEIVER NEVER PAID THE FEE.
      //
      // A fee is the SENDER's cost. The export path already knows this
      // (`showFee = !copyType.isRecipient`, tag_pay_pdf_service.dart), but that
      // rule only ever applied to the generated PDF — the ON-SCREEN rows
      // rendered whatever fee metadata the backend attached, in both
      // directions. So an incoming transfer showed the sender's fee to the
      // person who received the money.
      //
      // Direction is the honest test here: `incoming` means this device's user
      // is the beneficiary.
      if (tx.flow == TransactionFlow.incoming) ...{
        'fee',
        'fee_minor',
        'total_fee_minor',
        'platform_fee_minor',
        'transfer_fee',
        'transfer_fee_minor',
        'stamp_duty_minor',
      },
      if (isSwap || isSend) ...{
        'op',
        'from_amount',
        'to_amount',
        'from_currency',
        'to_currency',
        'amount',
        'currency',
        'recipient',
        'recipient_type',
      },
    };
    // Labels already spoken for by the first-class rows above. Metadata is
    // supplementary: when it repeats a row we already render, the row wins.
    // This is defence-in-depth behind hiddenKeys — a provider can introduce a
    // new spelling of an existing field at any time, and a receipt that prints
    // the same label twice reads as a bug in the money, not in the layout.
    final usedLabels = rows.map((r) => r.label.toLowerCase()).toSet();
    if (tx.metadata != null) {
      for (final entry in tx.metadata!.entries) {
        if (hiddenKeys.contains(entry.key)) continue;
        // Never render provider placeholders ("Anonymous customer", "Unknown").
        if (_isPlaceholderValue(entry.value.toString())) continue;
        if (entry.value != null && entry.value.toString().isNotEmpty) {
          // Ledger plumbing (kobo / crypto minor units) is converted to human
          // naira values or hidden — raw *_minor rows never reach a receipt.
          final human = humanizeReceiptMetadataEntry(
            entry.key,
            entry.value.toString(),
            formatKey: _formatKey,
          );
          if (human == null) continue;
          if (!usedLabels.add(human.label.toLowerCase())) continue;
          rows.add(_DetailEntry(human.label, human.value));
        }
      }
    }

    return _detailsCardFrom(rows);
  }

  /// Renders the Details card for an already-decided row list.
  ///
  /// Extracted so the crypto projection and the generic path share one card
  /// — header, spacing, divider, QR and reference caption — rather than the
  /// crypto branch growing a second, slightly different card.
  Widget _detailsCardFrom(List<_DetailEntry> rows) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 0),
            child: Text(
              'Details',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Inter',
              ),
            ),
          ),
          SizedBox(height: 14.h),
          ...rows.map((r) => _buildDetailRow(r)),
          Divider(
            color: _borderColor,
            height: 1,
            indent: 16.w,
            endIndent: 16.w,
          ),
          SizedBox(height: 14.h),
          // Barcode — only when we actually have a reference. An empty `data`
          // makes BarcodeWidget throw a BarcodeException during paint; the
          // `errorBuilder` keeps that from ever surfacing (and from spamming
          // FlutterError during offscreen capture) by rendering a placeholder.
          if (_reference.isNotEmpty)
            Center(
              child: SizedBox(
                height: 80.w,
                width: 80.w,
                child: BarcodeWidget(
                  barcode: Barcode.qrCode(),
                  data: _reference,
                  drawText: false,
                  color: Colors.white,
                  backgroundColor: Colors.transparent,
                  errorBuilder: (context, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          SizedBox(height: 6.h),
          Center(
            child: Text(
              _sanitizeText(_reference),
              style: TextStyle(
                fontSize: 10.sp,
                color: _labelColor,
                fontFamily: 'RobotoMono',
                letterSpacing: 0.5,
              ),
            ),
          ),
          SizedBox(height: 14.h),
        ],
      ),
    );
  }

  Widget _buildDetailRow(_DetailEntry entry) {
    final sanitizedValue = _sanitizeText(entry.value);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110.w,
            child: Text(
              entry.label,
              style: TextStyle(
                fontSize: 13.sp,
                color: _labelColor,
                fontFamily: 'Inter',
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onLongPress: entry.copyable
                  ? () {
                      Clipboard.setData(ClipboardData(text: sanitizedValue));
                      _showSnackbar('Copied to clipboard');
                    }
                  : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (entry.logoBankName != null &&
                      entry.logoBankName!.isNotEmpty) ...[
                    BankLogo(
                      bankName: entry.logoBankName!,
                      bankCode: entry.logoBankCode,
                      size: 16,
                      borderRadius: 4,
                    ),
                    SizedBox(width: 6.w),
                  ],
                  Flexible(
                    child: Text(
                      sanitizedValue,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        fontFamily: 'Inter',
                      ),
                      textAlign: TextAlign.right,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Sanitize text to remove non-printable ASCII characters while preserving
  /// visible characters, Unicode, emojis, and proper formatting.
  String _sanitizeText(String input) {
    // Remove control characters (0x00-0x1F) except common whitespace (tab, newline, carriage return)
    // Also remove the Unicode special characters that might cause display issues
    return input.replaceAll(RegExp(r'[\x00-\x08\x0B-\x0C\x0E-\x1F\x7F]'), '');
  }

  /// Check if this transaction type supports PDF receipts. Crypto (buy/sell/
  /// swap/send/deposit) renders a dedicated crypto PDF (metadata-driven rows +
  /// sender/recipient addresses); transfers use the fund-transfer PDF.
  /// Bill purchases. Every one of these was missing, so Download/Share on an
  /// airtime, data, electricity, cable, internet, water, betting, e-PIN or
  /// exam-PIN receipt exported a flat PNG SCREENSHOT of this dark page —
  /// reported on an exam-PIN receipt, where the "document" was an image of
  /// the screen rather than a receipt anyone could file.
  ///
  /// They are real money movements with a reference, a provider and a
  /// counterparty (the phone number, meter, smartcard or candidate), which is
  /// exactly what the unified document prints. The service-specific identity
  /// rows ride along as extraRows via [_billRows], so the PDF carries the
  /// detail rather than a bare debit.
  static const Set<TransactionServiceType> _billServiceTypes = {
    TransactionServiceType.airtime,
    TransactionServiceType.data,
    TransactionServiceType.electricity,
    TransactionServiceType.water,
    TransactionServiceType.tvSubscription,
    TransactionServiceType.internet,
    TransactionServiceType.education,
    TransactionServiceType.betting,
    TransactionServiceType.epin,
  };

  bool get _supportsPdfReceipt =>
      _billServiceTypes.contains(tx.serviceType) ||
      // Business flows: a recorded sale, an expense, a pay run and a purchase
      // order are all documents someone files, and they were the last
      // receipts still exporting a flat image of this page instead of the
      // branded PDF. Their detail rows ride along as _businessRows, so the
      // saved document carries the same payload the screen shows rather than
      // an amount and a date.
      kBusinessReceiptServiceTypes.contains(tx.serviceType) ||
      tx.serviceType == TransactionServiceType.transfer ||
      tx.serviceType == TransactionServiceType.crypto ||
      // QR Pay + PayID receipts render the same Revolut-style unified
      // transfer PDF (generateUnifiedTransferReceipt is generic over the
      // entity + metadata payload); without this they fell back to the
      // plain image/text share.
      tx.serviceType == TransactionServiceType.qrPayment ||
      tx.serviceType == TransactionServiceType.idPay ||
      // AutoSave for the same reason: a save is a real money movement between
      // two of your accounts and deserves the same document, with its trigger
      // and fee rows carried through from the metadata. Omitting it left the
      // Download/Share buttons on an autosave receipt producing a flat image.
      // No copy-type prompt is needed — there is no counterparty and no fee
      // borne by one side, so _withReceiptOptions derives the copy from
      // direction as it does for every other non-fee-bearing type.
      tx.serviceType == TransactionServiceType.autosave ||
      // Escrow for the same reason: funding and release are real money
      // movements with a counterparty and a reference, and they were falling
      // back to the flat dark image because escrow had no enum constant to
      // list here at all.
      tx.serviceType == TransactionServiceType.escrow ||
      // Gift cards: a sale payout, refund or purchase is a real money
      // movement, and its receipt was falling back to a flat image — so
      // the card details resolved above never reached a saved or shared
      // document at all.
      tx.serviceType == TransactionServiceType.giftCard ||
      // Invoice payments: share/download used to export a flat image of
      // this page instead of the branded PDF. The invoice identity rows
      // (_invoiceRows) ride along as extraRows so the document carries
      // the proper invoice payload, not a bare transfer.
      tx.serviceType == TransactionServiceType.invoice ||
      // Lazerfunds: a milestone disbursement is investment money landing in a
      // business's wallet, and an escrow refund is it coming back. Both are
      // exactly the documents a business hands an accountant or an investor,
      // and both were exporting a flat image because the type wasn't listed
      // here. The gross / platform-fee / net rows ride along in metadata, so
      // the document shows what was deducted rather than only the net figure.
      tx.serviceType == TransactionServiceType.lazerfunds ||
      // Crowdfund: a donation leaving a donor's wallet, and the matching credit
      // landing in the campaign wallet, are both real money movements with a
      // named counterparty (the campaign) and a reference — and proof of a
      // donation is the whole point of the document. This was unreachable
      // before: every crowdfund row classified as `insurance`, so it never
      // presented as crowdfund here at all.
      tx.serviceType == TransactionServiceType.crowdfund ||
      // Deposits and withdrawals: money actually entering or leaving the
      // account, with a named counterparty and a bank reference. These are the
      // receipts people forward to prove a payment landed, and Share/Download
      // were handing them a flat screenshot instead of the document.
      //
      // Deposits were unreachable here until their classification was fixed —
      // banking-service has no AppServiceName mapping, so every deposit
      // resolved to `unknown` and could never match this list.
      tx.serviceType == TransactionServiceType.deposit ||
      // Group funds: paying your share of a contribution is a real money
      // movement with a named counterparty (the group) and a reference, and
      // proof of having paid is the entire reason a member opens this receipt.
      // Both were exporting a flat screenshot — contributions because they had
      // no enum constant at all and resolved to `unknown`. The group name and
      // payer identity ride along in metadata (written by group-accounts-
      // service), so the document names both parties instead of reading as an
      // anonymous debit.
      tx.serviceType == TransactionServiceType.groupContribution ||
      tx.serviceType == TransactionServiceType.groupFunds ||
      // Lazerpoints conversion: a rewards balance someone spent months
      // building turning into real money in their wallet. Without this entry it
      // falls out of the list exactly as every type above it once did, and
      // Share/Download export a flat screenshot of the one document that proves
      // the payout happened. The points spent, the rate and the balance left
      // ride along in metadata, so the PDF says what the conversion COST rather
      // than only what arrived.
      tx.serviceType == TransactionServiceType.lazerpoints ||
      // Cross-border RMB: of every type in this list it has the strongest claim
      // to a real document, and it was the only money movement missing from it.
      // A payout to a Chinese supplier is the thing a customer is asked to
      // EVIDENCE — the beneficiary, the ¥ amount received, the ₦/¥ rate, the
      // fee and the reference — and Share was exporting a flat screenshot of
      // that page instead. All of those rows are already assembled from the
      // backend in rmb_receipt_screen's metadata (nothing hardcoded, account
      // numbers masked), so they flow straight into the branded PDF.
      tx.serviceType == TransactionServiceType.rmb ||
      // Lazerspray: funding the spray wallet, and withdrawing back out of it,
      // are movements between the user's OWN main account and their spray
      // balance — real money, with a SPRAY-FUND / SPRAY-WD reference. Share
      // and Download were exporting a flat screenshot of this dark page, which
      // is the same gap every type above it once had.
      //
      // A withdrawal is the one people keep: it is the proof that party money
      // they put in came back out. The spray rows (_sprayRows) carry what the
      // movement actually was and which pots it drew from, so the document is
      // not a bare "Transfer Received".
      tx.serviceType == TransactionServiceType.sprayme ||
      tx.serviceType == TransactionServiceType.withdrawal;

  /// Invoice-payload rows for the PDF body — THE SAME PROJECTION the on-screen
  /// card renders, so a saved or shared document is never a poorer copy of the
  /// page it was exported from.
  ///
  /// This used to read seven hard-coded Title-Case keys that only ever existed
  /// in metadata the APP built in `invoice_payment_receipt_screen` and never
  /// persisted. Nothing in the ledger carried them, so exporting the receipt
  /// of an invoice payment from HISTORY — the common case, and the document
  /// people actually file — produced a bare transfer with no invoice on it.
  /// It was also gated on `serviceType == invoice`, which the money legs are
  /// not: accounts books them as a transfer (see InvoiceReceiptFields).
  List<MapEntry<String, String>> get _invoiceRows => InvoiceReceiptFields.rows(
        tx.metadata,
        currency: tx.currency,
        isIncoming: tx.flow == TransactionFlow.incoming,
        symbolFor: _symbolForCurrency,
        amountPaid: tx.amount,
        description: tx.description,
        reference: tx.displayReference,
        counterpartyName: tx.counterpartyName,
        counterpartyAccount: tx.counterpartyAccount,
      );

  /// Bill-payload rows for the PDF body, mirroring [_invoiceRows].
  ///
  /// Without these the exported document is an anonymous debit for an
  /// arbitrary amount — useless as proof that a specific exam PIN, meter top-up
  /// or data bundle was bought. The keys are read defensively in BOTH the
  /// snake_case the services write and the Title Case some already normalise
  /// to, because the metadata shape differs per bill type and a missing row is
  /// silently invisible.
  ///
  /// Only non-empty values are emitted, so a bill type that does not carry a
  /// given field simply omits the row rather than printing a blank one.
  /// Lazerspray identity rows for the PDF body.
  ///
  /// A spray movement is between the user's OWN main account and their spray
  /// balance, so the generic document would otherwise print "Transfer
  /// Received" with no indication of what happened — which is what the
  /// on-screen receipt showed before this.
  ///
  /// Two sources, in order. The backend now writes structured metadata
  /// (movement, and for a withdrawal the split between unspent top-up and
  /// earnings), and that is what a new transaction carries. Rows already in
  /// the ledger have `metadata = {}` — measured on prod — so the movement and
  /// the reference are recovered from the DESCRIPTION, which has always
  /// carried both. Without that fallback every existing receipt would still
  /// export a bare transfer.
  List<MapEntry<String, String>> get _sprayRows {
    if (tx.serviceType != TransactionServiceType.sprayme) return const [];
    final md = tx.metadata ?? {};
    final rows = <MapEntry<String, String>>[];

    String pick(List<String> keys) {
      for (final k in keys) {
        final v = (md[k] ?? '').toString().trim();
        if (v.isNotEmpty && v != 'null') return v;
      }
      return '';
    }

    final desc = (tx.description ?? '').trim();
    // "Lazerspray wallet withdrawal. Ref SPRAY-WD-<uuid>" — and the older
    // "SprayMe …" spelling, which is still in the ledger.
    final movement = pick(['spray_movement', 'movement']).isNotEmpty
        ? pick(['spray_movement', 'movement'])
        : desc.toLowerCase().contains('withdraw')
            ? 'Wallet withdrawal'
            : desc.toLowerCase().contains('top-up') ||
                    desc.toLowerCase().contains('top up')
                ? 'Wallet top-up'
                : desc.toLowerCase().contains('gift')
                    ? 'Gift'
                    : desc.toLowerCase().contains('spray')
                        ? 'Spray'
                        : '';
    if (movement.isNotEmpty) {
      rows.add(MapEntry('Movement', movement));
    }

    // The SPRAY-* reference is the handle support searches by. It is inside
    // the description today, so lift it out rather than making somebody read
    // a sentence to find it.
    var ref = pick(['spray_reference', 'reference']);
    if (ref.isEmpty) {
      final m = RegExp(r'\b(SPRAY-[A-Z]+-[0-9a-fA-F-]+)').firstMatch(desc);
      if (m != null) ref = m.group(1) ?? '';
    }
    if (ref.isNotEmpty) rows.add(MapEntry('Lazerspray reference', ref));

    // A withdrawal draws from two pots that are NOT interchangeable: money the
    // user topped up and never sprayed, and money they earned from others.
    // Saying which is the difference between a receipt and a number.
    final fromDeposit = pick(['withdrawn_from_deposit', 'from_deposit']);
    final fromEarnings = pick(['withdrawn_from_earnings', 'from_earnings']);
    if (fromDeposit.isNotEmpty) {
      rows.add(MapEntry('From unspent top-up', fromDeposit));
    }
    if (fromEarnings.isNotEmpty) {
      rows.add(MapEntry('From earnings', fromEarnings));
    }

    final session = pick(['session_code', 'session_id', 'spray_session']);
    if (session.isNotEmpty) rows.add(MapEntry('Session', session));

    return rows;
  }

  /// Detail rows for a business receipt, carried into the saved document.
  ///
  /// The business flows already write DISPLAY-READY labels into metadata
  /// ("Payment method", "Quantity", "Customer"), which is what the on-screen
  /// Details list renders. So unlike [_billRows] — which maps a dozen provider
  /// spellings onto one label — this passes them through, and the saved PDF
  /// shows exactly what the screen showed.
  ///
  /// Preferred keys first so the order is stable across sales, then anything
  /// else the flow attached, so a field added later reaches the document
  /// without another edit here.
  List<MapEntry<String, String>> get _businessRows => businessReceiptRows(tx);

  List<MapEntry<String, String>> get _billRows {
    if (!_billServiceTypes.contains(tx.serviceType)) return const [];
    final md = tx.metadata ?? {};
    // label -> the keys that may hold it, most specific first.
    const spec = <String, List<String>>{
      'Service': ['service_name', 'Service', 'bill_type', 'provider_name'],
      // Only the BILLER here, never the internal gateway: 'final_provider' is
      // the routing rail (vtuagent/vtpass/flutterwave…) and must not reach the
      // shared PDF.
      'Provider': ['provider', 'Provider'],
      'Recipient': ['phone_number', 'Recipient', 'customer_name', 'recipient'],
      'Account/Meter': [
        'meter_number',
        'smartcard_number',
        'customer_id',
        'billers_code',
        'Account'
      ],
      'Plan': ['plan_name', 'variation_name', 'Plan', 'data_plan', 'bouquet'],
      'Candidate': ['candidate_name', 'Candidate'],
      'Quantity': ['quantity', 'Quantity', 'units'],
      'Token': ['token', 'Token', 'purchased_code'],
      'PIN': ['pin', 'Pin'],
      'Serial': ['serial', 'Serial'],
      'Provider reference': [
        'provider_reference',
        'provider_ref',
        'Provider Reference'
      ],
    };
    final rows = <MapEntry<String, String>>[];
    for (final e in spec.entries) {
      for (final k in e.value) {
        final v = (md[k] ?? '').toString().trim();
        if (v.isNotEmpty && v.toLowerCase() != 'null') {
          rows.add(MapEntry(e.key, v));
          break;
        }
      }
    }
    return rows;
  }

  /// Escrow-payload rows for the PDF body, mirroring [_invoiceRows].
  ///
  /// Without these the exported document is an anonymous debit for an
  /// arbitrary amount — useless as proof that a specific deal was funded,
  /// released or refunded, which is the entire reason either party saves it.
  /// HOW THIS PAYMENT WAS FUNDED — for a payment paid out of crypto.
  ///
  /// Empty for every ordinary payment, which is almost all of them: the
  /// breakdown reads itself off the record and refuses to exist without a
  /// declared funding source, so there is no condition to write here.
  ///
  /// SHARED WITH THE PDF through [extraRows], like the bill and escrow rows
  /// above, so the document a customer forwards says exactly what the screen
  /// said. Two renderers of the same figures is how a shared receipt comes to
  /// disagree with the app it was taken from — and the PDF is the copy other
  /// people see.
  ///
  /// SUPPRESSED ON A RECIPIENT COPY. Which of the SENDER's balances paid is
  /// the sender's business; a beneficiary's copy stating that ₦3,000 of it
  /// came out of someone's USDT discloses the sender's holdings to the one
  /// person who should not learn them from a receipt. The same reasoning
  /// already hides the fee rows from an incoming copy.
  List<MapEntry<String, String>> get _fundingRows {
    if (tx.flow == TransactionFlow.incoming) return const [];
    final b = PaymentMethodBreakdown.from(tx.metadata);
    if (b == null) return const [];
    return breakdownEntries(b, (minor) => _fmtMoney(minor / 100));
  }

  List<MapEntry<String, String>> get _escrowRows => EscrowReceiptFields.rows(
        tx.metadata,
        fiatSymbol: _currencySymbol,
        reference: tx.displayReference,
      );

  /// Ticketing-payload rows for the PDF body, mirroring [_escrowRows].
  ///
  /// Without these the exported document is an anonymous debit for an arbitrary
  /// amount — useless as the proof of purchase a buyer saves, or as the record
  /// of what an event paid out, which is the entire reason either party keeps
  /// it.
  List<MapEntry<String, String>> get _ticketRows => TicketReceiptFields.rows(
        tx.metadata,
        fiatSymbol: _currencySymbol,
        reference: tx.displayReference,
      );

  /// Contribution-payload rows for the PDF body, mirroring _invoiceRows.
  /// group-accounts-service writes these onto the debit, so the exported
  /// document says which group and which contribution the money settled —
  /// without them the PDF reads as an anonymous debit for an arbitrary amount,
  /// which is useless as proof of payment. Empty for every other service type.
  List<MapEntry<String, String>> get _contributionRows {
    if (tx.serviceType != TransactionServiceType.groupContribution) {
      return const [];
    }
    final md = tx.metadata ?? {};
    const keys = <String, String>{
      'group_name': 'Group',
      'contribution_title': 'Contribution',
    };
    return [
      for (final e in keys.entries)
        if ((md[e.key] ?? '').toString().trim().isNotEmpty)
          MapEntry(e.value, md[e.key].toString()),
    ];
  }

  Widget _buildActionButtons() {
    final buttons = <Widget>[];
    if (widget.showDownload) {
      buttons.add(
        _actionButton(
          icon: _isDownloading ? null : Icons.download_outlined,
          label: 'Download',
          isLoading: _isDownloading,
          onTap: _isDownloading
              ? () {}
              : _supportsPdfReceipt
                  ? () => _withReceiptOptions('Download', _downloadPdfReceipt)
                  : _downloadReceipt,
        ),
      );
    }
    buttons.add(
      _actionButton(
        icon: _isSharing ? null : Icons.share_outlined,
        label: 'Share',
        isLoading: _isSharing,
        onTap: _isSharing
            ? () {}
            : _supportsPdfReceipt
                ? () => _withReceiptOptions('Share', _sharePdfReceipt)
                : _shareReceipt,
      ),
    );
    if (widget.onRepeat != null) {
      buttons.add(
        _actionButton(
          icon: Icons.refresh_rounded,
          label: widget.repeatLabel,
          accentColor: widget.repeatColor,
          onTap: widget.onRepeat!,
        ),
      );
    }

    // Interleave the buttons with spacers, each expanded to share the row.
    final children = <Widget>[];
    for (var i = 0; i < buttons.length; i++) {
      if (i > 0) children.add(SizedBox(width: 12.w));
      children.add(Expanded(child: buttons[i]));
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 8.h),
      child: Row(children: children),
    );
  }

  Widget _actionButton({
    IconData? icon,
    required String label,
    required VoidCallback onTap,
    bool isLoading = false,
    bool isSecondary = false,
    Color? accentColor,
  }) {
    return Material(
      color: accentColor ?? (isSecondary ? _borderColor : _cardColor),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: isSecondary ? 8.h : 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                LazerVaultLoader.tiny()
              else if (icon != null)
                Icon(
                  icon,
                  color: isSecondary ? _labelColor : Colors.white,
                  size: isSecondary ? 16.sp : 18.sp,
                ),
              if (!isLoading && icon != null) SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: isSecondary ? 12.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                  color: isSecondary ? _labelColor : Colors.white,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build the full receipt widget for offscreen capture (no clipping).
  Widget _buildCaptureWidget() {
    return Container(
      color: _bgColor,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildBrandingHeader(),
          SizedBox(height: 8.h),
          _buildHeader(),
          SizedBox(height: 16.h),
          _buildDetailsCard(),
          SizedBox(height: 16.h),
          _buildBrandingFooter(),
        ],
      ),
    );
  }

  Future<Uint8List?> _captureScreenshot() async {
    // Bound the offscreen measurement to the real screen width. Without this the
    // screenshot package measures with an UNBOUNDED max width, so non-wrapping
    // Text (e.g. a long failure reason) expands to its full single-line width and
    // the resulting `toImage` surface can balloon into a native OOM / hard crash.
    // A bounded width makes the offscreen tree wrap exactly like the on-screen one.
    final captureWidth = MediaQuery.of(context).size.width;
    try {
      final bytes = await _screenshotController.captureFromLongWidget(
        InheritedTheme.captureAll(
          context,
          MediaQuery(
            data: MediaQuery.of(context),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              home: Material(
                color: _bgColor,
                child: _buildCaptureWidget(),
              ),
            ),
          ),
        ),
        // 2.0 keeps a receipt crisp while using ~2.25x less surface memory than
        // 3.0 — extra headroom against the native OOM described above.
        pixelRatio: 2.0,
        constraints: BoxConstraints(maxWidth: captureWidth),
        delay: const Duration(milliseconds: 100),
        context: context,
      );
      return bytes;
    } catch (e) {
      // Fallback to viewport capture if offscreen fails. Guard it in its own
      // try/finally so a second failure can never leave `_isCapturing` stuck on
      // (which would wedge the UI) — worst case we return null and the caller
      // shows a "failed to capture" snackbar.
      _isCapturing.value = true;
      try {
        await Future.delayed(const Duration(milliseconds: 100));
        return await _screenshotController.capture(pixelRatio: 2.0);
      } catch (_) {
        return null;
      } finally {
        _isCapturing.value = false;
      }
    }
  }

  Future<void> _downloadReceipt() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      PermissionStatus status;
      if (Platform.isAndroid) {
        final deviceInfo = await DeviceInfoPlugin().androidInfo;
        if (deviceInfo.version.sdkInt >= 33) {
          status = PermissionStatus.granted;
        } else {
          status = await Permission.storage.request();
        }
      } else if (Platform.isIOS) {
        status = await Permission.photos.request();
      } else {
        status = PermissionStatus.granted;
      }

      if (status.isDenied || status.isPermanentlyDenied) {
        _showSnackbar('Storage permission is required', isError: true);
        return;
      }

      final imageBytes = await _captureScreenshot();
      if (imageBytes == null) {
        _showSnackbar('Failed to capture receipt', isError: true);
        return;
      }

      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getDownloadsDirectory();
      }

      if (directory == null) {
        _showSnackbar('Failed to access storage', isError: true);
        return;
      }

      final receiptsDir = Directory('${directory.path}/LazerVault/Receipts');
      if (!await receiptsDir.exists()) {
        await receiptsDir.create(recursive: true);
      }

      final safeRef = _reference.replaceAll(RegExp(r'[^\w\-]'), '_');
      final fileName =
          'Receipt_${safeRef}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${receiptsDir.path}/$fileName');
      await file.writeAsBytes(imageBytes);

      _showSnackbar('Receipt saved successfully');
    } catch (e) {
      _showSnackbar('Error saving receipt: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _shareReceipt() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      final imageBytes = await _captureScreenshot();
      if (imageBytes == null) {
        _showSnackbar('Failed to capture receipt', isError: true);
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final safeRef = _reference.replaceAll(RegExp(r'[^\w\-]'), '_');
      final fileName =
          'Receipt_${safeRef}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(imageBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Lazervault Receipt - $_reference',
          // share_plus on iPad REQUIRES a non-zero origin rect or it throws a
          // native PlatformException; derive it from this widget's render box.
          sharePositionOrigin: _shareOrigin(),
        ),
      );
    } catch (e) {
      _showSnackbar('Error sharing receipt: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  /// Download PDF receipt for transfers
  // Options chosen in the pre-share/download sheets. Defaults keep legacy
  // behavior when a sheet is dismissed mid-way.
  ReceiptCopyType _chosenCopy = ReceiptCopyType.sender;
  ReceiptFileFormat _chosenFormat = ReceiptFileFormat.pdf;

  /// Ask the user which COPY (sender/recipient — transfers with a fee only)
  /// and which FORMAT (PDF / PNG / JPG) before running [action].
  Future<void> _withReceiptOptions(
      String actionLabel, Future<void> Function() action) async {
    // Offer the sender/recipient copy choice on an OUTGOING transfer only.
    //
    // The earlier rule was "always, regardless of fee and of where the
    // receipt was opened from". The source part of that still holds — the
    // sheet shows no matter which screen you came from. What direction adds:
    // on money sent TO you there is no choice to make. You are the recipient;
    // a "sender's copy" of somebody else's payment is not yours to issue, and
    // it itemises a fee you did not pay. Asking is a question with one
    // correct answer, which is a worse experience than not asking.
    //
    // An OUTGOING transfer keeps the choice: a zero-fee transfer still has
    // two meaningfully different documents, and the sender genuinely may want
    // either — their own record, or the beneficiary's copy to hand over as
    // proof of payment.
    // ONLY ASK WHEN THE TWO COPIES ACTUALLY DIFFER.
    //
    // The sender's and the recipient's copy are the same document except for
    // one thing: the fee line, which is the sender's cost and must never
    // appear on the beneficiary's. A Lazervault-to-Lazervault transfer carries
    // no fee, so both copies render identically — and the sheet was asking the
    // user to choose between two things that are the same, before every share.
    final hasFee = (_externalFee ?? 0) > 0;
    final offerCopy = tx.serviceType == TransactionServiceType.transfer &&
        tx.flow != TransactionFlow.incoming &&
        hasFee;
    if (offerCopy) {
      final copy = await _showReceiptCopySheet();
      if (copy == null || !mounted) return;
      _chosenCopy = copy;
    } else {
      // With no copy to choose from, DIRECTION decides which copy this is.
      // Hardcoding `sender` stamped every incoming tagpay/transfer receipt
      // "SENDER'S COPY" and itemised a Fee/Total Paid that the RECEIVER never
      // paid — the fee is the sender's cost and must never appear on the
      // beneficiary's document.
      _chosenCopy = tx.flow == TransactionFlow.incoming
          ? ReceiptCopyType.recipient
          : ReceiptCopyType.sender;
    }
    // The format chooser is admin-gated and OFF by default
    // (receipt_format_sheet_visible). PDF and JPG carry identical information,
    // so the question has no wrong answer and most people do not want to be
    // asked it — with the flag off the share goes straight out as the default
    // format (_chosenFormat, PDF).
    if (FeatureFlags.receiptFormatSheetEnabled) {
      final format = await _showReceiptFormatSheet(actionLabel);
      if (format == null || !mounted) return;
      _chosenFormat = format;
    }
    await action();
  }

  Future<ReceiptCopyType?> _showReceiptCopySheet() {
    return showAppBottomSheet<ReceiptCopyType>(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Choose receipt copy',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700)),
              SizedBox(height: 4.h),
              Text(
                  "The sender's copy shows the fee; the recipient's copy shows only the amount received.",
                  style: TextStyle(
                      color: const Color(0xFF9CA3AF), fontSize: 12.sp)),
              SizedBox(height: 14.h),
              _receiptOptionTile(
                  ctx,
                  Icons.call_made_rounded,
                  const Color(0xFF3B82F6),
                  "Sender's copy",
                  'Amount + fee, your own record.',
                  () => Navigator.of(ctx).pop(ReceiptCopyType.sender)),
              SizedBox(height: 12.h),
              _receiptOptionTile(
                  ctx,
                  Icons.call_received_rounded,
                  const Color(0xFF10B981),
                  "Recipient's copy",
                  'Amount received only, for the other party.',
                  () => Navigator.of(ctx).pop(ReceiptCopyType.recipient)),
            ],
          ),
        ),
      ),
    );
  }

  Future<ReceiptFileFormat?> _showReceiptFormatSheet(String actionLabel) {
    return showAppBottomSheet<ReceiptFileFormat>(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Choose format',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700)),
              SizedBox(height: 14.h),
              _receiptOptionTile(
                  ctx,
                  Icons.picture_as_pdf_outlined,
                  const Color(0xFFEF4444),
                  '$actionLabel as PDF',
                  'Vector document, best for printing.',
                  () => Navigator.of(ctx).pop(ReceiptFileFormat.pdf)),
              SizedBox(height: 12.h),
              _receiptOptionTile(
                  ctx,
                  Icons.image_outlined,
                  const Color(0xFF3B82F6),
                  '$actionLabel as JPG',
                  'Compact image, easy to share in chats.',
                  () => Navigator.of(ctx).pop(ReceiptFileFormat.jpg)),
              SizedBox(height: 12.h),
              _receiptOptionTile(
                  ctx,
                  Icons.photo_outlined,
                  const Color(0xFF8B5CF6),
                  '$actionLabel as PNG',
                  'Lossless image with full quality.',
                  () => Navigator.of(ctx).pop(ReceiptFileFormat.png)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receiptOptionTile(BuildContext ctx, IconData icon, Color color,
      String label, String description, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          // NO HAIRLINE BORDER.
          //
          // This was a 1px 0xFF3A3A3A outline around a 0xFF2A2A2A fill on a
          // 0xFF1F1F1F sheet — three greys inside six points of each other,
          // so the border did not separate the row from anything. It just
          // drew a thin grey rectangle around every option and made a short
          // list look like a cramped table.
          //
          // The rows separate by SURFACE instead: a lighter fill against the
          // sheet, spaced apart. That is what the rest of the app does, and
          // it reads as a list of things you can tap rather than cells in a
          // grid.
          color: const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            // The icon gets its own tinted chip rather than floating loose
            // against the fill. It gives each row a focal point, and the
            // semantic colour (blue = sender, green = recipient) now carries
            // real weight instead of being a small coloured glyph.
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11.r),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: color, size: 20.sp),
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
                          color: const Color(0xFF9CA3AF), fontSize: 11.5.sp)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: const Color(0xFF9CA3AF), size: 20.sp),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadPdfReceipt() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      // Request storage permission on Android
      PermissionStatus status;
      if (Platform.isAndroid) {
        final deviceInfo = await DeviceInfoPlugin().androidInfo;
        if (deviceInfo.version.sdkInt >= 33) {
          status = PermissionStatus.granted;
        } else {
          status = await Permission.storage.request();
        }
      } else if (Platform.isIOS) {
        status = PermissionStatus.granted; // iOS uses app documents
      } else {
        status = PermissionStatus.granted;
      }

      if (status.isDenied || status.isPermanentlyDenied) {
        _showSnackbar('Storage permission is required', isError: true);
        return;
      }

      final filePath = tx.serviceType == TransactionServiceType.crypto
          ? await TagPayPdfService.downloadCryptoReceipt(
              transaction: tx,
              format: _chosenFormat,
              // Without this the crypto PDF's FROM block fell back to the
              // literal 'LazerVault Wallet' — the transfer branch below has
              // always passed it.
              currentUserName: _currentUserName)
          : await TagPayPdfService.downloadUnifiedTransferReceipt(
              transaction: tx,
              copyType: _chosenCopy,
              format: _chosenFormat,
              // The card the on-screen receipt resolved, so the SAVED document
              // names it too rather than being a strictly poorer copy.
              // The funding rows are APPENDED to whichever set applies,
              // including the gift-card branch — a gift card bought out of
              // crypto needs the split as much as a transfer does, and the
              // `??` meant that branch skipped every other row type.
              extraRows: (_giftCard?.rows ??
                      _invoiceRows +
                          _contributionRows +
                          _billRows +
                          _sprayRows +
                          _escrowRows +
                          _ticketRows +
                          _businessRows) +
                  _fundingRows,
              currentUserName: _currentUserName,
            );

      _showSnackbar('Receipt saved to $filePath');
    } catch (e) {
      _showSnackbar('Error saving PDF receipt: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  /// Share PDF receipt for transfers
  Future<void> _sharePdfReceipt() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      if (tx.serviceType == TransactionServiceType.crypto) {
        await TagPayPdfService.shareCryptoReceipt(
          transaction: tx,
          sharePositionOrigin: _shareOrigin(),
          format: _chosenFormat,
          currentUserName: _currentUserName,
        );
      } else {
        await TagPayPdfService.shareUnifiedTransferReceipt(
          transaction: tx,
          copyType: _chosenCopy,
          format: _chosenFormat,
          extraRows: (_giftCard?.rows ??
                  _invoiceRows +
                      _contributionRows +
                      _billRows +
                      _sprayRows +
                      _escrowRows +
                      _ticketRows +
                      _businessRows) +
              _fundingRows,
          currentUserName: _currentUserName,
          // Anchors the iPad share popover; omitted it anchored top-left.
          sharePositionOrigin: _shareOrigin(),
        );
      }
    } catch (e) {
      _showSnackbar('Error sharing PDF receipt: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  /// The rect the iOS/iPad share sheet should anchor to. share_plus throws a
  /// native PlatformException on iPad when this is zero-sized, so fall back to a
  /// safe 1x1 rect if the render box isn't available.
  Rect _shareOrigin() {
    try {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        return box.localToGlobal(Offset.zero) & box.size;
      }
    } catch (_) {/* fall through */}
    return const Rect.fromLTWH(0, 0, 1, 1);
  }

  void _showSnackbar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontSize: 13.sp)),
        backgroundColor:
            isError ? const Color(0xFFEF4444) : const Color(0xFF3B82F6),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  String _formatKey(String key) {
    // First replace underscores with spaces
    var result = key.replaceAll('_', ' ');
    // Then insert space before capital letters only if not already preceded by space
    // This prevents double-spacing for already formatted keys like "Source Account"
    final buffer = StringBuffer();
    for (int i = 0; i < result.length; i++) {
      final char = result[i];
      if (char.toUpperCase() == char && char.toLowerCase() != char) {
        // It's an uppercase letter
        if (i > 0 && result[i - 1] != ' ') {
          buffer.write(' ');
        }
      }
      buffer.write(char);
    }
    result = buffer.toString().trim();
    if (result.isEmpty) return key;
    // Capitalize first letter
    return result[0].toUpperCase() + result.substring(1);
  }
}

/// What the counterparty identifier should be CALLED for this service.
///
/// It was always "Account", which on a data or airtime receipt labels a phone
/// number as an account — the row read "Account  09035137654". The identifier a
/// bill is bought against differs by product, and the receipt is the artefact a
/// customer checks when something looks wrong, so it should name what it shows.
String _counterpartyAccountLabel(TransactionServiceType type) {
  switch (type) {
    // Bought against a phone line.
    case TransactionServiceType.data:
    case TransactionServiceType.airtime:
      return 'Phone number';
    // Bought against a meter.
    case TransactionServiceType.electricity:
      return 'Meter number';
    // Bought against a decoder.
    case TransactionServiceType.tvSubscription:
      return 'Smartcard number';
    // Billed against a customer/account number with the utility, which is what
    // "Account" already meant correctly for these.
    case TransactionServiceType.water:
    case TransactionServiceType.internet:
      return 'Customer number';
    case TransactionServiceType.betting:
      return 'Betting ID';
    default:
      return 'Account';
  }
}
