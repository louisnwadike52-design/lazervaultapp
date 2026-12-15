import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/src/features/invoice/utils/invoice_receipt_fields.dart';

/// Pure classification logic for wallet transactions — extracted from
/// [TransactionHistoryRepositoryGrpc] so it can be unit-tested in isolation
/// (the repository itself needs gRPC/storage/account dependencies to construct).
///
/// The central problem these functions solve: accounts-service books MANY kinds
/// of charge as a hold + capture, and every captured row shares the SAME generic
/// ledger `category` of `hold_capture` (or `hold_capture_partial` /
/// `hold_capture_overage`). accounts-service also FORCES the capture reference to
/// `HOLD-CAP-…`, so the reference carries no domain signal. The only reliable
/// distinguisher is the capturing `service_name` (always stamped, required),
/// with the `description` as the secondary signal — and the ONLY signal for a
/// service that hosts more than one domain (exchange = currency-exchange vs
/// international-transfer; banking = refresh-fee vs withdrawal vs
/// deposit-reconciliation). Only `giftcards-service` legitimately maps to a
/// gift-card title; every other capture reading as "Gift Card Purchase" was a
/// bug.

/// Detects the true domain of a (possibly `hold_capture`) transaction.
///
/// Returns one of: 'crypto' | 'exchange' | 'transfer' | 'insurance' |
/// 'refresh_fee' | 'invoice' | 'rmb' | 'withdrawal' | 'giftcard' | ''.
/// Recovers the invoice UUID from a legacy fee ledger reference
/// (`IDEM-PW-unlock-<invoiceUUID>-<8hex>-FROM`) — the pre-reclassification
/// rows carry no metadata, but their idempotency key embeds the invoice id.
String? invoiceIdFromReference(String ref) => RegExp(
        r'^IDEM-PW-unlock-([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})-')
    .firstMatch(ref)
    ?.group(1);

/// Recovers the gift-card reference (`GC-<uuid>`) from a ledger row. Gift-card
/// captures carry no metadata, but their description is
/// `Gift card purchase - GC-<uuid>` — enough to open the actual card (with its
/// code/PIN and shareable receipt) instead of a generic transfer receipt.
String? giftCardRefFromText(String description, String reference) {
  final re = RegExp(
      r'\b(GC-[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\b');
  return re.firstMatch(description)?.group(1) ??
      re.firstMatch(reference)?.group(1);
}

String classifyDomain(String category, String description, String reference,
    [String serviceName = '']) {
  final svc = serviceName.toLowerCase();
  final s = '$category $description $reference'.toLowerCase();

  // Crypto REFUNDS (undeliverable buy auto-refund, send/swap reversals) are
  // fiat CREDITS from crypto-service — without this branch the generic
  // "credit ⇒ Crypto sell" heuristic mislabelled every refund as a sale.
  final looksCrypto = svc.contains('crypto') || s.contains('crypto');
  if (looksCrypto &&
      (s.contains('refund') ||
          s.contains('revers') ||
          s.contains('rollback'))) {
    return 'crypto_refund';
  }

  // Zero-amount crypto rows written EXPLICITLY into the unified history:
  // a crypto→crypto swap (category `crypto_convert`) and an outbound crypto
  // send (category `crypto_send`). Neither moves fiat, so the generic
  // credit⇒sell / debit⇒buy heuristic below mislabels them ("Crypto sell
  // +₦0.00" for a USDT→XRP swap). The category is authoritative.
  final cat = category.toLowerCase();
  if (cat.contains('crypto_convert')) return 'crypto_swap';
  if (cat.contains('crypto_send')) return 'crypto_send';

  // Escrow. The three legs are three different events and must not share a
  // title: funding is money LEAVING the buyer into the hold, release is money
  // ARRIVING for the seller, refund is money coming back. Without this they
  // all fell through to the generic tail and rendered as "Debit" / "Credit" —
  // which is how a seller ends up reading their own payout as an unexplained
  // credit, and a buyer reads a ₦200 hold as an anonymous debit.
  if (cat.contains('escrow_cancel_fee')) return 'escrow_cancel_fee';
  if (cat.contains('escrow_release')) return 'escrow_release';
  if (cat.contains('escrow_refund')) return 'escrow_refund';
  if (cat.contains('escrow')) return 'escrow_fund';

  // Invoice creation/unlock fee — a PLATFORM fee into the revenue ledger,
  // never a transfer. Must win before the core-payments⇒transfer branch:
  // legacy rows were stamped service_name=core-payments-service and category
  // service_fee, but their reference embeds the invoice UUID.
  if (cat == 'invoice_creation_fee' || cat == 'invoice_unlock_fee') {
    return 'invoice_fee';
  }
  if (cat == 'service_fee' &&
      (s.contains('invoice') || invoiceIdFromReference(reference) != null)) {
    return 'invoice_fee';
  }

  // AN INVOICE PAYMENT IS NOT A PLAIN TRANSFER.
  //
  // invoice-service settles through core-payments-service, so both legs reach
  // the ledger as `transfer_out` / `transfer_in` stamped
  // service_name=core-payments-service — which the branch below reads as
  // 'transfer'. Every invoice payment in prod therefore titled itself
  // "Transfer Sent" / "Transfer Received" under the transfers filter, with the
  // invoice number buried in the narration.
  //
  // Gated on the INVOICE NUMBER's own shape (INV-<unix>-<8 hex>), not on the
  // word "invoice": a user is free to type "invoice payment" as the narration
  // of an ordinary transfer, and that must stay a transfer. The shape is only
  // ever produced by generateInvoiceNumber() in invoice-service.
  //
  // Placed AFTER the fee branches above so a creation/unlock fee — whose
  // description also carries the number — stays a fee.
  if (InvoiceReceiptFields.numberFrom(
    null,
    description: description,
    reference: reference,
  ).isNotEmpty) {
    return 'invoice';
  }

  // AutoSave. financial-products-service is a MULTI-PRODUCT service — autosave,
  // insurance, crowdfund, uplift and the pool all write through it — so its
  // service_name says nothing about which product a row belongs to. The
  // service_name branch below used to answer "insurance" for the whole service,
  // which labelled every AutoSave credit "Insurance Refund" under a shield
  // icon; in prod that branch had a 100% miss rate, because every row
  // financial-products-service has written so far is an autosave one.
  //
  // The CATEGORY the service writes is authoritative and already correct
  // (autosave_executor.go writes auto_save / auto_save_reversal, and the fee
  // leg writes autosave_fee), so classify on that and keep it ahead of the
  // service_name fallback.
  if (cat == 'auto_save_reversal') return 'autosave_reversal';
  if (cat == 'autosave_fee') return 'autosave_fee';
  if (cat.startsWith('auto_save') || cat.startsWith('autosave')) {
    return 'autosave';
  }

  // Crowdfund, for the identical reason. The category accounts-service writes
  // is already correct and specific — production donations carry
  // category='crowdfund_contribution' — but nothing read it, so every one fell
  // through to the financial-products branch below and was labelled
  // "Insurance Payment" under a shield icon. AutoSave was lifted out of that
  // branch the same way; crowdfund was left behind in it.
  if (cat.startsWith('crowdfund') || cat.startsWith('crowd_fund')) {
    if (cat.contains('refund')) return 'crowdfund_refund';
    if (cat.contains('withdraw') || cat.contains('payout')) {
      return 'crowdfund_withdrawal';
    }
    if (cat.contains('fee')) return 'crowdfund_fee';
    return 'crowdfund';
  }

  // Group-fund contributions. group-accounts-service names the money in the
  // narration ("Contribution payment: <title>") but sent accounts-service no
  // category and no metadata, so every contribution fell past the category arms
  // below to `unknown` — the grey help-outline glyph — and, because the PDF
  // export is gated on a known service type, its receipt Share button produced
  // a flat screenshot instead of the branded document.
  //
  // Matched on the exact narration that service writes, or its service_name,
  // rather than a bare "contribution" — otherwise an ordinary transfer someone
  // described as "my contribution" would be swept in. Deliberately placed AFTER
  // the crowdfund arm: donations carry category='crowdfund_contribution' and
  // must stay crowdfund.
  //
  // The backend now also sends metadata.service='group_contribution' on new
  // rows, but this text match is what retroactively fixes every contribution
  // already written without it.
  if (s.contains('contribution payment') ||
      (svc.contains('group-accounts') && s.contains('contribution'))) {
    return 'group_contribution';
  }
  // The PAYOUT leg of the same product, which the arm above misses.
  //
  // group-accounts writes it as "Payout from: <contribution title>" — a
  // narration with no "contribution" in it — so a member who RECEIVED their
  // joint-funds payout saw it fall through to a plain transfer and reported
  // not finding it in their history at all. The payment leg was classified;
  // only the leg that pays the member out was not.
  //
  // Same reasoning as the text match above: new rows now carry
  // metadata.service, but this retroactively fixes every payout already
  // written without it.
  if (svc.contains('group-accounts') && s.contains('payout')) {
    return 'group_contribution';
  }
  // PIGGYVAULT. The money leaving a plan was invisible in this list.
  //
  // accounts-service books three categories for it — `lock_funds` (money in),
  // `lock_funds_autosave` (the plan's own recurring debit) and `unlock_funds`
  // (the payout, which is the single largest credit a plan ever makes). None
  // was classified here, so a withdrawal landed in the account and the user
  // could not find it in their history: the row fell through to the generic
  // fallback with no name, no icon and no service filter.
  //
  // `unlock_funds` is also the one row whose service_name is empty, so the
  // service_name rules below cannot reach it either. The CATEGORY is the only
  // thing that identifies it, which is why this sits above them.
  if (cat == 'unlock_funds' ||
      cat == 'lock_funds' ||
      cat == 'lock_funds_autosave') {
    return cat;
  }

  // Lazerfunds (uplift is its internal code name) writes through the same
  // multi-product service and sits in exactly the same trap.
  if (cat.startsWith('uplift')) {
    if (cat.contains('refund')) return 'uplift_refund';
    if (cat.contains('fee')) return 'uplift_fee';
    return 'uplift';
  }

  // EVENT TICKETS — the same trap again, and the fourth product to fall into
  // it. ticket_money.go / ticket_payout.go / ticket_web_order.go write
  // ticket_purchase, ticket_payout, ticket_refund, ticket_fee and
  // ticket_web_sale through financial-products-service, so every ticket row
  // reached the service_name branch below and was titled "Insurance Payment"
  // / "Insurance Refund" under a shield icon, while its own description still
  // read "Tickets: <event>". The category is authoritative and was already
  // correct; nothing read it.
  //
  // Ordered refund-before-payout because a refunded payout carries both words.
  if (cat.startsWith('ticket')) {
    if (cat.contains('refund')) return 'ticket_refund';
    if (cat.contains('fee')) return 'ticket_fee';
    if (cat.contains('payout')) return 'ticket_payout';
    return 'ticket_purchase';
  }

  // 1) service_name is authoritative for the shared hold_capture bucket.
  if (svc.contains('giftcard')) return 'giftcard';
  if (svc.contains('crypto')) return 'crypto';
  if (svc.contains('rmb')) return 'rmb';
  if (svc.contains('invoice')) return 'invoice';
  if (svc.contains('core-payments')) return 'transfer';
  if (svc.contains('financial-products') || svc.contains('insurance')) {
    return 'insurance';
  }
  if (svc.contains('exchange')) {
    // exchange-service captures BOTH currency exchanges and international
    // transfers ("International transfer…"); the description separates them.
    return s.contains('transfer') ? 'transfer' : 'exchange';
  }
  if (svc.contains('banking')) {
    if (s.contains('balance refresh') || s.contains('refresh fee')) {
      return 'refresh_fee';
    }
    if (s.contains('withdraw')) return 'withdrawal';
    // Deposit reconciliation captures carry no strong signal — fall through.
  }

  // 2) Fallback to description/reference text when service_name is absent or
  // unrecognised (older rows, or a service not yet mapped above).
  if (s.contains('balance refresh') || s.contains('refresh fee')) {
    return 'refresh_fee';
  }
  if (s.contains('crypto') || s.contains('crypto-')) return 'crypto';
  if (s.contains('gift') || RegExp(r'\bgc-').hasMatch(s)) return 'giftcard';
  if (s.contains('insurance') || RegExp(r'\bins-').hasMatch(s)) {
    return 'insurance';
  }
  if (s.contains('rmb')) return 'rmb';
  if (s.contains('invoice')) return 'invoice';
  if (s.contains('exchange')) return 'exchange';
  // External bank transfers capture a hold too (category 'hold_capture',
  // description "Transfer to {name}", metadata.reference "TRF-…").
  if (s.contains('transfer') || s.contains('trf-') || s.contains('c2c-')) {
    return 'transfer';
  }
  return '';
}

/// User-facing title for a [classifyDomain] domain. Returns null when the domain
/// has no special title and the caller should fall back to category logic.
String? titleForDomain(String domain, String typeLower) {
  final credit = typeLower == 'credit';
  switch (domain) {
    case 'crypto':
      // Wallet history only shows the fiat legs: a debit is a BUY, a credit a
      // SELL (swap/send never touch the fiat wallet).
      return credit ? 'Crypto sell' : 'Crypto buy';
    case 'crypto_refund':
      return 'Crypto refund';
    case 'crypto_swap':
      return 'Crypto swap';
    case 'crypto_send':
      return 'Crypto send';
    case 'exchange':
      return 'Currency Exchange';
    case 'insurance':
      // A wallet credit on the insurance domain is a premium refund/reversal,
      // not a payment.
      return credit ? 'Insurance Refund' : 'Insurance Payment';
    case 'ticket_purchase':
      // The buyer's leg. A credit here is the buyer's money coming back on a
      // cancelled order before any refund category was written.
      return credit ? 'Ticket Refund' : 'Event Ticket Purchase';
    case 'ticket_payout':
      // The organiser's leg: proceeds from tickets sold on their event.
      return credit ? 'Ticket Earnings' : 'Ticket Payout';
    case 'ticket_refund':
      return credit ? 'Ticket Refund' : 'Ticket Refund Sent';
    case 'ticket_fee':
      return credit ? 'Ticket Fee Refund' : 'Ticket Fee';
    case 'crowdfund':
      // Both legs of one donation: the donor's wallet is debited, the campaign
      // wallet credited. Name each from the account the row belongs to.
      return credit ? 'Crowdfund Received' : 'Crowdfund Donation';
    case 'crowdfund_refund':
      return credit ? 'Crowdfund Refund' : 'Crowdfund Refund Sent';
    case 'crowdfund_withdrawal':
      return credit ? 'Crowdfund Withdrawal' : 'Crowdfund Payout';
    case 'crowdfund_fee':
      return credit ? 'Crowdfund Fee Refund' : 'Crowdfund Fee';
    case 'unlock_funds':
      // Always a credit in practice — it is the payout — but named for the
      // direction the row actually carries rather than assuming.
      return credit ? 'Piggyvault Withdrawal' : 'Piggyvault Unlock';
    case 'lock_funds':
      return credit ? 'Piggyvault Refund' : 'Piggyvault Deposit';
    case 'lock_funds_autosave':
      // NAMED FOR PIGGYVAULT, not "AutoSave".
      //
      // Piggyvault's recurring debit and the AutoSave product are different
      // things that move money to different places — AutoSave to the savings
      // account, Piggyvault into a locked plan — and calling both "AutoSave"
      // in one list is how somebody concludes their AutoSave is taking money
      // they cannot see.
      return credit ? 'Piggyvault Auto-save Refund' : 'Piggyvault Auto-save';
    case 'uplift':
      return credit ? 'Lazerfunds Received' : 'Lazerfunds Commitment';
    case 'uplift_refund':
      return credit ? 'Lazerfunds Refund' : 'Lazerfunds Refund Sent';
    case 'uplift_fee':
      return credit ? 'Lazerfunds Fee Refund' : 'Lazerfunds Fee';
    case 'autosave':
      // Both legs of one save: the source account is debited, the savings
      // destination credited. Name them from the account the row belongs to.
      return credit ? 'Auto-Save Deposit' : 'Auto-Save Transfer';
    case 'autosave_reversal':
      return 'Auto-Save Reversal';
    case 'autosave_fee':
      return credit ? 'Auto-Save Fee Refund' : 'Auto-Save Fee';
    case 'refresh_fee':
      return credit ? 'Balance Refresh Fee Refund' : 'Balance Refresh Fee';
    case 'invoice_fee':
      return credit ? 'Invoice Fee Refund' : 'Invoice Creation Fee';
    case 'invoice':
      return credit ? 'Invoice Received' : 'Invoice Payment';
    case 'rmb':
      return credit ? 'RMB Transfer Received' : 'RMB Transfer';
    case 'transfer':
      return credit ? 'Transfer Received' : 'Transfer Sent';
    case 'withdrawal':
      return 'Account Withdrawal';
    case 'escrow_fund':
      // The credit side of a funding leg is the pool's, never a user's, so
      // the buyer's wording is the only one this can reach.
      return 'Escrow Funding';
    case 'escrow_release':
      // Written on the SELLER's account: this is the payout.
      return credit ? 'Escrow Released to You' : 'Escrow Released';
    case 'escrow_refund':
      return credit ? 'Escrow Refund' : 'Escrow Refund Sent';
    case 'escrow_cancel_fee':
      // Charged to the seller who cancelled. Named so it does not read as a
      // second, unexplained debit beside the buyer's refund.
      return 'Escrow Cancellation Fee';
    case 'giftcard':
      return credit ? 'Gift Card Refund' : 'Gift Card Purchase';
    default:
      return null;
  }
}

/// Recovers the rule name and trigger reason from an AutoSave ledger
/// description.
///
/// AutoSave stamps its ledger rows `AutoSave (reason): rule name` — e.g.
/// "AutoSave (manual_trigger): Save on wallet deposit". The accounts ledger
/// carries no autosave metadata of its own, so without this the global history
/// (and the PDF it exports) can only show that raw sentence. Returns nulls when
/// the description isn't in that shape, so a legacy or hand-written row simply
/// contributes nothing rather than a wrong guess.
({String? triggerReason, String? ruleName}) autoSaveDetailsFromDescription(
    String description) {
  final m =
      RegExp(r'^\s*AutoSave\s*\(([^)]*)\)\s*:\s*(.*)$', caseSensitive: false)
          .firstMatch(description);
  if (m == null) return (triggerReason: null, ruleName: null);
  final reason = (m.group(1) ?? '').trim();
  final name = (m.group(2) ?? '').trim();
  return (
    triggerReason: reason.isEmpty ? null : reason,
    ruleName: name.isEmpty ? null : name,
  );
}

/// Turns a raw trigger reason ("manual_trigger", "scheduled_worker") into the
/// words a receipt should show.
String autoSaveTriggerReasonLabel(String reason) {
  switch (reason.toLowerCase()) {
    case 'manual_trigger':
      return 'Manual save';
    case 'scheduled_worker':
      return 'Scheduled';
    case 'round_up':
      return 'Round-up';
    case 'on_deposit':
      return 'On deposit';
    case 'external_inflow':
      return 'Bank inflow';
    case 'scheduled_external':
      return 'Recurring bank debit';
    default:
      // Unknown reasons still read better de-snaked than raw.
      return reason
          .replaceAll('_', ' ')
          .replaceFirstMapped(RegExp(r'^\w'), (c) => c[0]!.toUpperCase());
  }
}

/// Maps a [classifyDomain] domain to its [TransactionServiceType]. Returns null
/// when the domain doesn't correspond to a concrete service type.
TransactionServiceType? serviceTypeForDomain(String domain) {
  switch (domain) {
    case 'crypto':
    case 'crypto_refund':
    case 'crypto_swap':
    case 'crypto_send':
      return TransactionServiceType.crypto;
    case 'exchange':
      return TransactionServiceType.exchange;
    case 'insurance':
      return TransactionServiceType.insurance;
    case 'ticket_purchase':
    case 'ticket_payout':
    case 'ticket_refund':
      // TransactionServiceType.eventTicket already existed with its own ticket
      // glyph; nothing in wallet history could reach it. This is what puts the
      // ticket icon on the row instead of the insurance shield.
      return TransactionServiceType.eventTicket;
    case 'ticket_fee':
      // Reuse the EXISTING fee enum value, as crowdfund_fee does below.
      return TransactionServiceType.fee;
    case 'crowdfund':
    case 'crowdfund_refund':
    case 'crowdfund_withdrawal':
      return TransactionServiceType.crowdfund;
    case 'crowdfund_fee':
      // Reuse the EXISTING fee enum value — see the note below.
      return TransactionServiceType.fee;
    case 'group_contribution':
      return TransactionServiceType.groupContribution;
    case 'unlock_funds':
    case 'lock_funds':
    case 'lock_funds_autosave':
      // lockFunds, NOT autosave — the two are separate products and the
      // filter has to be able to tell them apart.
      return TransactionServiceType.lockFunds;
    case 'uplift':
    case 'uplift_refund':
      return TransactionServiceType.lazerfunds;
    case 'uplift_fee':
      return TransactionServiceType.fee;
    case 'autosave':
    case 'autosave_reversal':
      return TransactionServiceType.autosave;
    case 'autosave_fee':
      // Reuse the EXISTING fee enum value — the history cache persists enum
      // indices, so inserting/reordering values corrupts cached rows.
      return TransactionServiceType.fee;
    case 'refresh_fee':
      return TransactionServiceType.fee;
    case 'invoice_fee':
      // Reuse the EXISTING fee enum value — the history cache persists enum
      // indices, so inserting/reordering values corrupts cached rows.
      return TransactionServiceType.fee;
    case 'invoice':
      return TransactionServiceType.invoice;
    case 'rmb':
      return TransactionServiceType.rmb;
    case 'transfer':
      return TransactionServiceType.transfer;
    case 'withdrawal':
      return TransactionServiceType.withdrawal;
    case 'giftcard':
      return TransactionServiceType.giftCard;
    // All three escrow legs are the same service to the filter chips and the
    // icon — only their titles differ.
    case 'escrow_fund':
    case 'escrow_release':
    case 'escrow_refund':
    case 'escrow_cancel_fee':
      return TransactionServiceType.escrow;
    default:
      return null;
  }
}

/// Generate a user-friendly transaction title.
String generateTransactionTitle(
    String category, String type, String description, String reference,
    [String serviceName = '']) {
  final categoryLower = category.toLowerCase();
  final typeLower = type.toLowerCase();

  // MONEY WE GAVE THE CUSTOMER, named as such.
  //
  // Resolved FIRST because both categories are unambiguous and because
  // neither was handled at all: they fell through every branch below to the
  // closing `else`, so a grant appeared in history as a bare "Credit" —
  // indistinguishable from an error, and the reason the operator asked
  // "why can't I find that in his transaction history?".
  //
  // accounts-service stores the credit `type` verbatim as the CATEGORY
  // (accounts_credit_debit.go: `Category: txType`), so these are the exact
  // strings the two grant paths send:
  //   onboarding_grant  — accounts-service grant_disbursement.go, on KYC tier-up
  //   tester_allocation — admin-gateway prelaunch_funds_disburse.go, on the tick
  //
  // Both are restricted spend-on-platform money, so the label says bonus
  // rather than deposit: calling it a deposit implies the customer put it
  // there and can take it out, which is the opposite of true.
  if (categoryLower.contains('onboarding_grant')) {
    return 'Welcome Bonus';
  }
  if (categoryLower.contains('tester_allocation')) {
    return 'Tester Allocation';
  }

  // Gift-card SALE (selling a card for cash — a credit) is a distinct flow
  // keyed by its own category. Resolve it before the 'giftcard' domain below,
  // which can't tell a sale from a purchase-refund and would call it a refund.
  if (categoryLower.contains('gift_card_sell') ||
      categoryLower.contains('sell_payout')) {
    return 'Gift Card Sale';
  }

  // Resolve the true domain FIRST. The shared `hold_capture` bucket is keyed
  // apart by service_name (see [classifyDomain]); any capture that isn't
  // giftcards previously fell through to the generic hold_capture→
  // "Gift Card Purchase" rule below.
  // A NAMED BETTING OPERATOR BEATS THE DOMAIN, for the same reason it does in
  // inferServiceTypeFromCategory: a wallet funded by bank transfer to the
  // operator's collection account carries category 'transfer', so the domain
  // resolves below and returns before the betting branch is ever reached. The
  // counterparty name in the description is the only evidence of purpose.
  if (mentionsBettingOperator(_textOf(description, category))) {
    return typeLower == 'credit' ? 'Betting Refund' : 'Betting Wallet Funding';
  }

  final domain = classifyDomain(category, description, reference, serviceName);
  final domainTitle = titleForDomain(domain, typeLower);
  if (domainTitle != null) return domainTitle;

  if (looksLikeEPinRef(reference) ||
      categoryLower.contains('epin') ||
      _textOf(description, category).contains('recharge card')) {
    return typeLower == 'credit'
        ? 'Recharge Card Refund'
        : 'Recharge Card Purchase';
  } else if (looksLikeBettingRef(reference) ||
      categoryLower.contains('betting') ||
      _textOf(description, category).contains('betting') ||
      mentionsBettingOperator(_textOf(description, category))) {
    return typeLower == 'credit' ? 'Betting Refund' : 'Betting Wallet Funding';
  } else if (categoryLower.contains('airtime')) {
    return typeLower == 'credit' ? 'Airtime Top-up' : 'Airtime Purchase';
  } else if (categoryLower.contains('transfer') ||
      classifyDomain(category, description, reference) == 'transfer') {
    return typeLower == 'credit' ? 'Transfer Received' : 'Transfer Sent';
  } else if (categoryLower.contains('hold_capture')) {
    // Reached only when the shared hold_capture bucket couldn't be resolved to
    // a domain above (unmapped/older row with no service_name and a bland
    // description, e.g. a deposit reconciliation). Giftcards are titled via the
    // 'giftcard' domain — DON'T assume giftcard here; use a neutral label.
    return typeLower == 'credit' ? 'Refund' : 'Payment';
  } else if (categoryLower.contains('gift')) {
    return typeLower == 'credit' ? 'Gift Card Refund' : 'Gift Card Purchase';
  } else if (categoryLower.contains('electricity')) {
    return 'Electricity Bill Payment';
  } else if (categoryLower.contains('deposit')) {
    return 'Account Deposit';
  } else if (categoryLower.contains('withdrawal')) {
    return 'Account Withdrawal';
  } else if (categoryLower.contains('invoice')) {
    return typeLower == 'credit' ? 'Invoice Received' : 'Invoice Payment';
  } else if (categoryLower.contains('crypto')) {
    return typeLower == 'credit' ? 'Crypto Sale' : 'Crypto Purchase';
  } else if (categoryLower.contains('stock')) {
    return typeLower == 'credit' ? 'Stock Sale' : 'Stock Purchase';
  } else if (categoryLower.contains('insurance')) {
    return 'Insurance Payment';
  } else if (categoryLower.contains('tag')) {
    return typeLower == 'credit' ? 'Tag Payment Received' : 'Tag Payment Sent';
  } else if (categoryLower.contains('barcode')) {
    return 'Barcode Payment';
  } else if (categoryLower.contains('crowdfund') ||
      categoryLower.contains('donation')) {
    return 'Donation';
  } else if (categoryLower.contains('autosave') ||
      categoryLower.contains('auto_save')) {
    return 'AutoSave Deposit';
  } else if (categoryLower.contains('water')) {
    return 'Water Bill Payment';
  } else if (categoryLower.contains('tv') ||
      categoryLower.contains('subscription')) {
    return 'TV Subscription';
  } else {
    return typeLower == 'credit' ? 'Credit' : 'Debit';
  }
}

/// Infer service type from category when service_name is empty (or unmapped).
TransactionServiceType inferServiceTypeFromCategory(
    String category, String type, String description, String reference,
    [String serviceName = '']) {
  final cat = category.toLowerCase();
  // GRANTS FIRST, for the same reason generateTransactionTitle resolves them
  // first: both categories are unambiguous, and neither matched any branch
  // below — so they fell through to `unknown` and rendered the grey
  // help-outline glyph next to a correctly-titled row. The exact strings come
  // from accounts-service (`onboarding_grant`) and admin-gateway
  // (`tester_allocation`), which store the credit type verbatim as the
  // category.
  if (cat.contains('onboarding_grant') || cat.contains('tester_allocation')) {
    return TransactionServiceType.grant;
  }
  // A NAMED BETTING OPERATOR BEATS THE DOMAIN, and has to.
  //
  // Funding a betting wallet by bank transfer to the operator's collection
  // account — what happens whenever the betting provider is unavailable —
  // arrives with category 'transfer', so classifyDomain below resolves it to
  // the transfer domain and returns immediately, never reaching the betting
  // branch further down. The counterparty name in the description is the only
  // evidence of what the money was for, so it must be read before the domain
  // decides.
  //
  // Narrow on purpose: an explicitly named operator only. Everything else
  // keeps the existing order.
  if (mentionsBettingOperator(_textOf(description, category))) {
    return TransactionServiceType.betting;
  }

  // Disambiguate the shared 'hold_capture' bucket by content FIRST (via
  // service_name + description) so a crypto/FX/insurance/invoice/RMB/fee/
  // transfer capture isn't misclassified as a giftcard.
  final domain = classifyDomain(category, description, reference, serviceName);
  final domainType = serviceTypeForDomain(domain);
  if (domainType != null) return domainType;

  // A real gift-card CATEGORY (not the shared hold_capture bucket, which is
  // handled by the 'giftcard' domain above) still maps to giftCard.
  if (cat.contains('gift_card') || cat.contains('giftcard')) {
    return TransactionServiceType.giftCard;
  } else if (looksLikeEPinRef(reference) ||
      cat.contains('epin') ||
      _textOf(description, category).contains('recharge card')) {
    return TransactionServiceType.epin;
  } else if (looksLikeBettingRef(reference) ||
      cat.contains('betting') ||
      _textOf(description, category).contains('betting') ||
      mentionsBettingOperator(_textOf(description, category))) {
    return TransactionServiceType.betting;
  } else if (cat.contains('airtime')) {
    return TransactionServiceType.airtime;
  } else if (cat.contains('electricity')) {
    return TransactionServiceType.electricity;
  } else if (cat.contains('deposit') ||
      (type == 'credit' && cat.contains('fund'))) {
    return TransactionServiceType.deposit;
  } else if (cat.contains('withdrawal')) {
    return TransactionServiceType.withdrawal;
  } else if (cat.contains('tag')) {
    return TransactionServiceType.tagPay;
  } else if (cat.contains('invoice')) {
    return TransactionServiceType.invoice;
  } else if (cat.contains('crypto')) {
    return TransactionServiceType.crypto;
  } else if (cat.contains('insurance')) {
    return TransactionServiceType.insurance;
  }

  // Families that had no arm at all and therefore fell to `unknown`, which
  // renders the grey help-outline glyph. On a transaction list that reads as
  // "we don't know what this was" for perfectly ordinary payments — split
  // bills, data bundles, QR payments, payroll runs.
  //
  // Ordered so overlapping names cannot shadow: split_bill before any generic
  // bill handling, and gift cards are already resolved above so `card` here
  // cannot steal them.
  //
  final text = _textOf(description, category);
  // Escrow FIRST: its descriptions ("Escrow funding: iPhone 17", "Escrow
  // release") carry words like funding and release that later arms would
  // otherwise claim. It now has its own enum constant, so held funds are no
  // longer either a grey unknown glyph or — worse — labelled a completed
  // transfer.
  if (cat.contains('escrow') || text.contains('escrow')) {
    return TransactionServiceType.escrow;
  }
  if (cat.contains('split') || text.contains('split bill')) {
    return TransactionServiceType.splitBill;
  } else if (cat.contains('batch')) {
    return TransactionServiceType.batchTransfer;
  } else if (cat.contains('qr')) {
    return TransactionServiceType.qrPayment;
  } else if (cat.contains('id_pay') ||
      cat.contains('idpay') ||
      text.contains('payid')) {
    return TransactionServiceType.idPay;
  } else if (cat.contains('contactless') || cat.contains('tap_to_pay')) {
    return TransactionServiceType.contactlessPay;
  } else if (cat.contains('payroll') || text.contains('pay run')) {
    return TransactionServiceType.payroll;
  } else if (cat.contains('autosave') || cat.contains('auto_save')) {
    return TransactionServiceType.autosave;
  } else if (cat.contains('lock') || cat.contains('piggy')) {
    return TransactionServiceType.lockFunds;
  } else if (cat.contains('contribution') ||
      text.contains('contribution payment')) {
    return TransactionServiceType.groupContribution;
  } else if (cat.contains('group')) {
    return TransactionServiceType.groupFunds;
  } else if (cat.contains('crowdfund') || cat.contains('donation')) {
    return TransactionServiceType.crowdfund;
  } else if (cat.contains('stock')) {
    return TransactionServiceType.stocks;
  } else if (cat.contains('data') || text.contains('data bundle')) {
    return TransactionServiceType.data;
  } else if (cat.contains('cable') ||
      cat.contains('tv') ||
      text.contains('dstv') ||
      text.contains('gotv') ||
      text.contains('startimes')) {
    return TransactionServiceType.tvSubscription;
  } else if (cat.contains('internet')) {
    return TransactionServiceType.internet;
  } else if (cat.contains('water')) {
    return TransactionServiceType.water;
  } else if (cat.contains('education') || cat.contains('school')) {
    return TransactionServiceType.education;
  } else if (cat.contains('expense')) {
    return TransactionServiceType.expense;
  } else if (cat.contains('sale')) {
    return TransactionServiceType.sale;
  } else if (cat.contains('tax')) {
    return TransactionServiceType.tax;
  }

  // Generic money-movement shapes, LAST so a domain above always wins. These
  // are the ledger's own vocabulary rather than a product, so a specific
  // service name would be wrong — but a refund glyph still beats "unknown".
  if (cat.contains('refund')) {
    return TransactionServiceType.refund;
  } else if (cat.contains('reversal') || cat.contains('reversed')) {
    return TransactionServiceType.reversal;
  } else if (cat.contains('fee') || cat.contains('charge')) {
    return TransactionServiceType.fee;
  }

  return TransactionServiceType.unknown;
}

String _textOf(String description, String category) =>
    '${description.toLowerCase()} ${category.toLowerCase()}';

/// ePIN references are minted as `EPIN-...` (holds as `HOLD-EPIN-...`,
/// reversals as `REV-EPIN-...`), so the prefix is authoritative.
bool looksLikeEPinRef(String reference) {
  final r = reference.toLowerCase();
  return r.startsWith('epin') ||
      r.startsWith('hold-epin') ||
      r.contains('-epin-') ||
      r.contains('epin');
}

/// Betting operators we fund wallets for.
///
/// Kept beside looksLikeBettingRef because the two answer the same question
/// from different evidence, and only together do they cover what users do.
///
/// A funding that goes through the betting flow mints a `BET-...` reference
/// and the reference rule catches it. But the same wallet can be funded by a
/// plain bank transfer to the operator's collection account — which is what
/// happens whenever the betting provider is unavailable — and that row is an
/// ordinary `TRF-transfer_...` whose only trace of its purpose is the
/// counterparty name sitting in the description:
///
///   "Transfer to SPORTY BET"   TRF-transfer_76af3b53-...   Type: Transfer
///
/// Read as a transfer it was titled "Transfer", filed away from the other
/// betting rows, and offered a "Send again" button that would re-send money
/// to a betting account with none of the checks the betting flow performs.
const _bettingOperators = <String>{
  'sportybet',
  'bet9ja',
  '1xbet',
  'betking',
  'betway',
  'nairabet',
  'msport',
  'merrybet',
};

/// True when [text] names a betting operator.
///
/// Spaces and punctuation are stripped first, because the name arrives however
/// the rail spelled it — "SPORTY BET", "Sporty-Bet" and "SPORTYBET" are one
/// operator. Matched as a substring of the squashed text so "Transfer to
/// SPORTY BET" is caught, and the names are specific enough ("sportybet", not
/// "bet") that an unrelated payee is not swept up.
bool mentionsBettingOperator(String? text) {
  if (text == null || text.isEmpty) return false;
  final squashed = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  if (squashed.isEmpty) return false;
  for (final op in _bettingOperators) {
    if (squashed.contains(op)) return true;
  }
  return false;
}

/// Betting-wallet funding references are minted as `BET-...`.
bool looksLikeBettingRef(String reference) {
  final r = reference.toLowerCase();
  return r.startsWith('bet-') ||
      r.startsWith('hold-bet-') ||
      r.contains('-bet-');
}

/// True when a reference looks like it belongs to any utility-payments bill —
/// used to trigger disambiguation even if service_name wasn't stamped.
bool looksLikeUtilityRef(String reference) {
  return looksLikeEPinRef(reference) || looksLikeBettingRef(reference);
}

/// The utility-payments family (airtime/data/electricity/water/tv/internet/
/// education/epin/betting) shares ONE backend service name, so mapping by
/// service name alone collapses them all onto the first match (electricity).
/// Refine to the specific bill type using the reference prefix (authoritative)
/// then the description/category text. Only acts on utility/unknown inputs and
/// only when it finds a positive signal, so it never mislabels other services.
TransactionServiceType refineUtilityServiceType(
  TransactionServiceType current,
  String reference,
  String description,
  String category,
) {
  const utility = {
    TransactionServiceType.electricity,
    TransactionServiceType.airtime,
    TransactionServiceType.data,
    TransactionServiceType.water,
    TransactionServiceType.tvSubscription,
    TransactionServiceType.internet,
    TransactionServiceType.education,
    TransactionServiceType.betting,
    TransactionServiceType.epin,
    TransactionServiceType.unknown,
  };
  if (!utility.contains(current)) return current;

  final text = _textOf(description, category);
  bool has(String kw) => text.contains(kw);

  // THE REFERENCE PREFIX IS THE ONLY AUTHORITATIVE SIGNAL, so read it first.
  //
  // utility-payments stamps every bill with generateReference("<TYPE>"), and
  // that token says exactly which product it was. The text arms below are
  // guesses by comparison, and they were guessing wrong: a data purchase
  // carries the description "Data purchase - mtn-data 09035137654", which
  // contains none of "data bundle", "data plan" or "mobile data". It fell
  // through every arm to `return current` — and `current` is electricity,
  // because the whole family shares one backend service name and collapses
  // onto the first match. So the receipt for a ₦260 data bundle showed a
  // lightning bolt and the word "Electricity".
  final byPrefix = _utilityTypeFromReference(reference);
  if (byPrefix != null) return byPrefix;

  // SECOND authoritative arm: the description's LEADING WORD.
  //
  // Not every bill reference carries the product token. A capture writes
  // `HOLD-CAP-<uuid>` — measured on prod, 43 of them — which strips to a UUID
  // and names nothing. Those rows fell through every text arm to
  // `return current`, and `current` is electricity because it is first in the
  // family set, so a ₦380 data bundle showed a green lightning bolt.
  //
  // utility-payments always writes the product first: "Data 07033609489",
  // "Airtime <id> 07012406678", "Data purchase hold - mtn-data …". The leading
  // word is therefore as reliable as the reference token and far more reliable
  // than searching anywhere in the string for "data", which would also match
  // an account name or a reference.
  final byLeadingWord = _utilityTypeFromLeadingWord(description);
  if (byLeadingWord != null) return byLeadingWord;

  if (looksLikeEPinRef(reference) || has('recharge card') || has('epin')) {
    return TransactionServiceType.epin;
  }
  if (looksLikeBettingRef(reference) || has('betting')) {
    return TransactionServiceType.betting;
  }
  if (has('airtime')) return TransactionServiceType.airtime;
  if (has('data bundle') || has('data plan') || has('mobile data')) {
    return TransactionServiceType.data;
  }
  if (has('electricity') || has('meter') || has('prepaid') || has('postpaid')) {
    return TransactionServiceType.electricity;
  }
  if (has('water')) return TransactionServiceType.water;
  if (has('cable') ||
      has('dstv') ||
      has('gotv') ||
      has('startimes') ||
      has('tv subscription')) {
    return TransactionServiceType.tvSubscription;
  }
  if (has('internet') || has('broadband')) {
    return TransactionServiceType.internet;
  }
  if (has('education') || has('waec') || has('jamb')) {
    return TransactionServiceType.education;
  }
  return current;
}

/// The bill type named by the FIRST word of a utility-payments description.
///
/// Every description this service writes starts with the product
/// ("Data 07033609489", "Airtime … 07012406678", "Intl data hold - GH …"),
/// so the leading word identifies it without the loose substring matching
/// that misread these rows for months. Returns null for anything unrecognised
/// so the remaining arms still get their turn.
TransactionServiceType? _utilityTypeFromLeadingWord(String description) {
  final t = description.trim().toLowerCase();
  if (t.isEmpty) return null;
  // "intl data …" and "international data …" lead with a qualifier.
  final lead = t.startsWith('intl ') || t.startsWith('international ')
      ? t.split(RegExp(r'\s+')).skip(1).take(1).join()
      : t.split(RegExp(r'\s+')).first;
  switch (lead.replaceAll(RegExp(r'[^a-z]'), '')) {
    case 'data':
      return TransactionServiceType.data;
    case 'airtime':
      return TransactionServiceType.airtime;
    case 'electricity':
    case 'power':
      return TransactionServiceType.electricity;
    case 'water':
      return TransactionServiceType.water;
    case 'cable':
    case 'tv':
    case 'dstv':
    case 'gotv':
    case 'startimes':
      return TransactionServiceType.tvSubscription;
    case 'internet':
    case 'broadband':
      return TransactionServiceType.internet;
    case 'education':
    case 'waec':
    case 'jamb':
    case 'neco':
      return TransactionServiceType.education;
    case 'betting':
      return TransactionServiceType.betting;
    case 'epin':
    case 'recharge':
      return TransactionServiceType.epin;
  }
  return null;
}

/// The bill type encoded in a utility-payments reference, or null.
///
/// Every bill reference is `generateReference("<TYPE>")` → `TYPE-<ts>-<rand>`,
/// so the leading token names the product exactly. Ledger rows wrap it —
/// `HOLD-DATA-…` on the fund hold, `REFUND-DATA-…` on the return — so those
/// wrappers are stripped before reading the token.
///
/// Returns null rather than a guess when the token is not one we issue, so the
/// text-based arms still get their turn and a non-bill reference is untouched.
TransactionServiceType? _utilityTypeFromReference(String reference) {
  var ref = reference.trim().toUpperCase();
  if (ref.isEmpty) return null;

  // Strip ledger wrappers, repeatedly: a refunded hold can carry both.
  for (var stripped = true; stripped;) {
    stripped = false;
    for (final w in const [
      'HOLD-',
      'REFUND-',
      'REV-',
      'REVERSAL-',
      'CAPTURE-'
    ]) {
      if (ref.startsWith(w)) {
        ref = ref.substring(w.length);
        stripped = true;
      }
    }
  }

  final token = ref.split('-').first;
  switch (token) {
    // Longest/most specific first is not needed here because this is an exact
    // token match, not a prefix scan — IDATA cannot be mistaken for DATA.
    case 'DATA':
      return TransactionServiceType.data;
    case 'IDATA':
      return TransactionServiceType.data; // international data
    case 'AIR':
      return TransactionServiceType.airtime;
    case 'INTA':
      return TransactionServiceType.airtime; // international airtime
    case 'ELEC':
      return TransactionServiceType.electricity;
    case 'CATV':
      return TransactionServiceType.tvSubscription;
    case 'WTR':
      return TransactionServiceType.water;
    case 'NET':
      return TransactionServiceType.internet;
    case 'EDU':
      return TransactionServiceType.education;
    case 'EPIN':
      return TransactionServiceType.epin;
    case 'BET':
      return TransactionServiceType.betting;
    default:
      return null;
  }
}
