import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lazervault/core/services/injection_container.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/src/features/crypto/presentation/view/send_crypto_receipt_screen.dart';
import 'package:lazervault/src/features/education/domain/entities/education_purchase_entity.dart';
import 'package:lazervault/src/features/education/domain/repositories/education_repository.dart';
import 'package:lazervault/src/features/electricity_bill/domain/repositories/electricity_bill_repository.dart';
import 'package:lazervault/src/features/epin/domain/repositories/epin_repository.dart';
import 'package:lazervault/src/features/transaction_history/presentation/screens/transaction_detail_screen.dart';

/// Routes all transaction taps to the unified receipt screen.
class TransactionReceiptRouter {
  TransactionReceiptRouter._();

  /// Opens the receipt for [transaction].
  ///
  /// [replace] swaps the CURRENT route for the receipt instead of stacking on
  /// top of it. Used by the notification deep-link loader, which must not
  /// remain under the receipt — otherwise Back would return the user to a
  /// spinner that immediately re-resolves and pushes the receipt again.
  static void navigateToReceipt(
    UnifiedTransaction transaction, {
    bool replace = false,
  }) {
    // Invoice platform fees are not transfers — tapping the history row opens
    // the invoice itself (creator perspective), where the real invoice
    // receipt/preview/share live. Falls through to the generic receipt when
    // the invoice id is unknown (very old rows with unrecoverable references).
    if (transaction.serviceType == TransactionServiceType.fee) {
      final invoiceId = transaction.metadata?['invoice_id']?.toString();
      if (invoiceId != null && invoiceId.isNotEmpty) {
        final args = {'invoiceId': invoiceId, 'isFromReceivedTab': false};
        if (replace) {
          Get.offNamed(AppRoutes.invoiceDetails, arguments: args);
        } else {
          Get.toNamed(AppRoutes.invoiceDetails, arguments: args);
        }
        return;
      }
    }
    // Gift cards: the generic receipt cannot show the redemption code/PIN and
    // shares a transfer-shaped PDF. Open the card itself, where the code, PIN
    // and the gift-card receipt (download + share) already live.
    if (transaction.serviceType == TransactionServiceType.giftCard) {
      final ref = transaction.metadata?['giftcard_ref']?.toString();
      if (ref != null && ref.isNotEmpty) {
        if (replace) {
          Get.offNamed(AppRoutes.giftCardFromReference, arguments: ref);
        } else {
          Get.toNamed(AppRoutes.giftCardFromReference, arguments: ref);
        }
        return;
      }
    }
    // Crypto SENDS open the dedicated send receipt — the SAME screen the crypto
    // history tab uses — which polls the withdrawal-status endpoint and renders
    // the full picture, including a Send-with-Auto-Buy's top-up breakdown and
    // live phase. Without this the identical send showed a plain generic
    // receipt here and the rich one from the crypto tab. Gated strictly on
    // op == 'send' so the relabelled "Top-up for send" BUY (op == 'buy') is
    // never misrouted here. Prefer the auto-buy intent id (resolves the top-up
    // story directly); otherwise the send reference. Falls through to the
    // generic receipt only when neither identifier is present (legacy rows).
    if (transaction.serviceType == TransactionServiceType.crypto &&
        transaction.metadata?['op']?.toString() == 'send') {
      final intentId =
          transaction.metadata?['send_autobuy_intent_id']?.toString() ?? '';
      final ref = transaction.transactionReference ?? '';
      if (intentId.isNotEmpty || ref.isNotEmpty) {
        final screen = intentId.isNotEmpty
            ? SendCryptoReceiptScreen.fromLookup(transactionId: intentId)
            : SendCryptoReceiptScreen.fromLookup(reference: ref);
        if (replace) {
          Get.off(() => screen, transition: Transition.rightToLeft);
        } else {
          Get.to(() => screen, transition: Transition.rightToLeft);
        }
        return;
      }
    }
    // Electricity payments open the dedicated electricity receipt — the SAME
    // widget the bill flow uses — so the meter-token card, units and the
    // "Token Pending" state show, instead of a generic receipt that at best
    // lists a flat "Token" row and never the pending/session detail. The
    // BillPaymentEntity is fetched by reference; on ANY failure we fall through
    // to the generic receipt, so this never leaves a row without a receipt.
    if (transaction.serviceType == TransactionServiceType.electricity) {
      final ref = (transaction.transactionReference ?? '').trim();
      final paymentId = ref.isNotEmpty ? ref : transaction.id;
      if (paymentId.isNotEmpty) {
        _openElectricityReceipt(paymentId, transaction, replace);
        return;
      }
    }
    // ePIN (recharge-card) purchases open the dedicated ePIN receipt. The card
    // PINs are owner-only and server-sealed — they are NEVER in history
    // metadata — so only that screen (which fetches and unseals them) can show
    // them; the generic receipt would show a code-less debit. Resolved by the
    // central reference ("EPIN-..."); on ANY failure we fall through to the
    // generic receipt, so a row is never left without one.
    if (transaction.serviceType == TransactionServiceType.epin) {
      final ref = (transaction.transactionReference ?? '').trim();
      final id = ref.isNotEmpty ? ref : transaction.id;
      if (id.isNotEmpty) {
        _openEPinReceipt(id, transaction, replace);
        return;
      }
    }
    // Education (WAEC/JAMB) PIN purchases open the dedicated education receipt —
    // the PINs live on the order, not the generic receipt. Resolved by the
    // central reference; same fetch-then-fallback as electricity/ePIN.
    if (transaction.serviceType == TransactionServiceType.education) {
      final ref = (transaction.transactionReference ?? '').trim();
      final id = ref.isNotEmpty ? ref : transaction.id;
      if (id.isNotEmpty) {
        _openEducationReceipt(id, transaction, replace);
        return;
      }
    }
    _openGenericReceipt(transaction, replace);
  }

  /// Fetch the ePIN order by reference (or id) and open its dedicated receipt
  /// with the unsealed PINs. Falls back to the generic receipt on any failure.
  static Future<void> _openEPinReceipt(
    String idOrRef,
    UnifiedTransaction fallback,
    bool replace,
  ) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    try {
      final order = await serviceLocator<EPinRepository>().getOrder(idOrRef);
      if (Get.isDialogOpen ?? false) Get.back();
      final args = {'order': order};
      if (replace) {
        Get.offNamed(AppRoutes.epinReceipt, arguments: args);
      } else {
        Get.toNamed(AppRoutes.epinReceipt, arguments: args);
      }
    } catch (_) {
      if (Get.isDialogOpen ?? false) Get.back();
      _openGenericReceipt(fallback, replace);
    }
  }

  /// Fetch the education purchase by reference (or id) and open its dedicated
  /// PIN-result receipt. Falls back to the generic receipt on any failure.
  static Future<void> _openEducationReceipt(
    String idOrRef,
    UnifiedTransaction fallback,
    bool replace,
  ) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    try {
      final result =
          await serviceLocator<EducationRepository>().getPurchaseById(idOrRef);
      if (Get.isDialogOpen ?? false) Get.back();
      result.fold(
        (_) => _openGenericReceipt(fallback, replace),
        (history) {
          final args = {
            'purchase': EducationPurchaseEntity.fromHistory(history),
          };
          if (replace) {
            Get.offNamed(AppRoutes.educationPinResult, arguments: args);
          } else {
            Get.toNamed(AppRoutes.educationPinResult, arguments: args);
          }
        },
      );
    } catch (_) {
      if (Get.isDialogOpen ?? false) Get.back();
      _openGenericReceipt(fallback, replace);
    }
  }

  /// Fetch the electricity payment by reference and open its dedicated receipt
  /// ({payment, fromHistory:true}, the same contract the bill feature's own
  /// history uses). Falls back to the generic receipt on any failure.
  static Future<void> _openElectricityReceipt(
    String paymentId,
    UnifiedTransaction fallback,
    bool replace,
  ) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    try {
      final result =
          await serviceLocator<ElectricityBillRepository>().getPaymentReceipt(
        paymentId: paymentId,
      );
      if (Get.isDialogOpen ?? false) Get.back();
      result.fold(
        (_) => _openGenericReceipt(fallback, replace),
        (payment) {
          final args = {'payment': payment, 'fromHistory': true};
          if (replace) {
            Get.offNamed(AppRoutes.electricityBillReceipt, arguments: args);
          } else {
            Get.toNamed(AppRoutes.electricityBillReceipt, arguments: args);
          }
        },
      );
    } catch (_) {
      if (Get.isDialogOpen ?? false) Get.back();
      _openGenericReceipt(fallback, replace);
    }
  }

  static void _openGenericReceipt(
      UnifiedTransaction transaction, bool replace) {
    if (replace) {
      Get.off(
        () => TransactionDetailScreen(transaction: transaction),
        transition: Transition.rightToLeft,
      );
      return;
    }
    Get.to(
      () => TransactionDetailScreen(transaction: transaction),
      transition: Transition.rightToLeft,
    );
  }
}
