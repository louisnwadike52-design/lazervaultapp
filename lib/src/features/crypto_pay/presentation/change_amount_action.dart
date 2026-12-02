import 'package:flutter/material.dart';

/// What "Change amount" actually does on the surface that offered it.
///
/// The button exists because the exchange floor is a rule about the AMOUNT:
/// below it there is nothing small enough to sell, so RAISING the payment is
/// the move that makes paying with crypto work. Sending the customer to the
/// wallet instead quietly abandons the thing they chose.
///
/// Dropping them back on the form with the old figure still sitting there is
/// not enough — it looks like nothing happened, and they have to clear the
/// field by hand before they can act. So this selects the whole amount, which
/// makes the next keystroke replace it, and raises the keyboard when the
/// caller has a focus node to raise it with.
///
/// SHARED rather than repeated at each call site: seven surfaces need the same
/// three lines, and seven copies is how one of them ends up not selecting the
/// text (CLAUDE.md §4a-bis).
void focusAmountForEditing(
  TextEditingController controller, {
  FocusNode? focusNode,
}) {
  // Select-all, so one keystroke replaces the figure. An empty controller is
  // left alone: a zero-length selection is valid but pointless, and offsets
  // into an empty string are the shape that throws.
  if (controller.text.isNotEmpty) {
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }
  // The keyboard only where the surface owns the node. Requesting focus on a
  // node that is not attached to a field does nothing — harmless, but it also
  // means a caller must pass its real one for the keyboard to appear.
  focusNode?.requestFocus();
}
