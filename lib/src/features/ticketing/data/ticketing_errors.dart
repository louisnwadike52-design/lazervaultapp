import 'package:grpc/grpc.dart';

/// The server's refusal codes, turned into something the holder of the phone
/// can act on.
///
/// EACH CODE KEEPS ITS OWN SENTENCE, and whether it is RETRYABLE is part of the
/// answer. "Sold out" and "sales are still open" fail identically on a retry,
/// so a screen that offers "Try again" on them is inviting the customer to tap
/// until they give up. Same split the transfer surface makes between a refusal
/// and a failure.
///
/// The codes come from ticketErrorToStatus in financial-products-service. A
/// code with no case here still produces a usable sentence through the fallback
/// — but it loses the retryable distinction, which is why the guard test pins
/// the two lists against each other.
class TicketRefusal {
  const TicketRefusal(this.message, {this.isRetryable = false});
  final String message;
  final bool isRetryable;
}

const Map<String, TicketRefusal> ticketRefusals = {
  'EVENT_NOT_FOUND': TicketRefusal(
    'That event could not be found.',
  ),
  'SOLD_OUT': TicketRefusal(
    'This event is sold out.',
  ),
  'NOT_ON_SALE': TicketRefusal(
    'This event is not on sale right now.',
  ),
  'OVER_PER_BUYER_LIMIT': TicketRefusal(
    'That is more tickets than one person can hold for this event. '
    'Try a smaller number.',
  ),
  'INSUFFICIENT_BALANCE': TicketRefusal(
    // The buyer's chosen account is short. NOT retryable: tapping again with
    // the same balance fails identically — the fix is to add money or pick a
    // different account, which the sentence names. Before this code existed the
    // short wallet arrived as Internal and read as "our servers are having a
    // problem", offering a retry that could never work.
    'You do not have enough in your selected account to buy these tickets. '
    'Top up or switch to another account, then try again.',
  ),
  'OWN_EVENT': TicketRefusal(
    // The organiser's own money would leave their wallet, enter the pool, and
    // come back to them minus a commission. Non-retryable: nothing about
    // tapping again changes whose event it is.
    'This is your own event, so there is nothing to buy. Open it from My '
    'events to see its sales.',
  ),
  'NOT_A_DRAFT': TicketRefusal(
    'This event is already on sale, so it cannot be changed here.',
  ),
  'SALES_STILL_OPEN': TicketRefusal(
    'You can withdraw once sales close.',
  ),
  'PAYOUTS_DISABLED': TicketRefusal(
    'Withdrawals are paused right now. Your earnings are safe and still owed '
    'to you.',
  ),
  'NOTHING_TO_WITHDRAW': TicketRefusal(
    'There is nothing to withdraw on this event yet.',
  ),
  'EVENT_CANCELLED': TicketRefusal(
    'This event was cancelled. Its buyers are being refunded.',
  ),
  'TICKET_ALREADY_USED': TicketRefusal(
    'This ticket has already been used.',
  ),
  'TICKET_NOT_FOUND': TicketRefusal(
    'That code is not a ticket for this event.',
  ),
  'ORDER_REFUNDED': TicketRefusal(
    // At a door: the code is real, the money went back. Naming the refund is
    // the difference between "the scanner is broken" and a conversation the
    // steward can actually have.
    'This order was refunded, so this ticket is no longer valid.',
  ),

  // ── Buyer-initiated refunds ────────────────────────────────────────────
  'ORDER_NOT_FOUND': TicketRefusal(
    // Also what a caller gets for somebody else's order — deliberately
    // indistinguishable, so the response confirms nothing about ids they
    // guessed.
    'That order could not be found.',
  ),
  'REFUNDS_DISABLED': TicketRefusal(
    'Refund requests are not available for this event. Contact the organiser.',
  ),
  'REFUND_WINDOW_PASSED': TicketRefusal(
    'It is too late to refund this ticket.',
  ),
  'ALREADY_REFUNDED': TicketRefusal(
    'This order was already refunded.',
  ),
  'TICKET_ALREADY_ADMITTED': TicketRefusal(
    // Somebody went in on this order. Refunding it now would be giving back
    // money for an event they attended.
    'A ticket on this order has already been used, so it cannot be refunded.',
  ),

  // ── Transfers ──────────────────────────────────────────────────────────
  'TRANSFERS_DISABLED': TicketRefusal(
    'Giving tickets away is not available right now.',
  ),
  'TRANSFER_TO_SELF': TicketRefusal(
    'That ticket is already yours.',
  ),
  'NOT_TRANSFERABLE': TicketRefusal(
    // Used, refunded, or the event has been and gone. Non-retryable: none of
    // those change by tapping again.
    'That ticket can no longer be given away.',
  ),
};

/// What to show for [error], and whether to offer a retry.
TicketRefusal ticketError(Object error) {
  final raw = error is GrpcError ? (error.message ?? '') : error.toString();
  final known = ticketRefusals[raw];
  if (known != null) return known;

  if (error is GrpcError) {
    switch (error.code) {
      case StatusCode.unavailable:
      case StatusCode.deadlineExceeded:
        // A TRANSPORT FAILURE ON A PURCHASE IS THE AMBIGUOUS CASE: the request
        // may have been carried out and the answer lost. The copy must not
        // claim nothing happened, and the retry is SAFE because the buy carries
        // a stable idempotency key — the server returns the original order
        // rather than charging again.
        return const TicketRefusal(
          'Could not reach Lazervault. If you were buying, check My tickets '
          'before trying again — a purchase that went through will be '
          'there.',
          isRetryable: true,
        );
      case StatusCode.unauthenticated:
        return const TicketRefusal(
          'Your session has expired. Please sign in again.',
        );
      case StatusCode.invalidArgument:
      case StatusCode.failedPrecondition:
        // The service writes these for the organiser ("raise the price", "the
        // title is too long"), so the sentence is the useful part. Not
        // retryable: the input has to change first.
        //
        // SHOW THE SENTENCE; only swallow a bare CODE. This used to test
        // `!msg.contains('_')`, which threw away any real sentence that merely
        // mentioned a field — "event_at is required", "sales_close_at …" — and
        // the organiser saw "Something went wrong" instead of the reason their
        // event would not save. A refusal we cannot read aloud is worse than
        // the raw reason, because it offers a retry that cannot work. Now only
        // an UPPER_SNAKE token with no spaces (an unmapped status code) falls
        // through; anything with a space is prose and is shown.
        final msg = (error.message ?? '').trim();
        if (msg.isNotEmpty && !_looksLikeCode(msg)) {
          return TicketRefusal(_strip(msg));
        }
        break;
      default:
        break;
    }
  }
  return const TicketRefusal(
    'Something went wrong. Please try again.',
    isRetryable: true,
  );
}

/// True only for a bare status CODE — an UPPER_SNAKE token like EVENT_NOT_FOUND
/// that was not found in [ticketRefusals]. Those are the only strings that must
/// NOT be shown raw; everything with a space is a sentence written for the
/// reader. Keeping this precise is what stopped "event_at is required" being
/// mistaken for a code and hidden behind "Something went wrong".
bool _looksLikeCode(String m) {
  if (m.contains(' ')) return false;
  return RegExp(r'^[A-Z][A-Z0-9_]*$').hasMatch(m);
}

/// Drops the service's own `tickets: ` prefix, which is a log convention and
/// not something to read aloud to a customer.
String _strip(String m) {
  const prefix = 'tickets: ';
  final out = m.startsWith(prefix) ? m.substring(prefix.length) : m;
  if (out.isEmpty) return out;
  return out[0].toUpperCase() + out.substring(1);
}
