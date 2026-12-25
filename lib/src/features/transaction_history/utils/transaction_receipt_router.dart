import 'package:get/get.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/src/features/crypto/presentation/view/send_crypto_receipt_screen.dart';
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
