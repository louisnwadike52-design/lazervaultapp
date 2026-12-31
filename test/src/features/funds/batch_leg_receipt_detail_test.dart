import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A BATCH LEG RECEIPT MUST READ LIKE A SINGLE SEND-FUNDS RECEIPT.
///
/// The batch SUBMIT result (BatchTransferResult) carries no narration, no
/// provider reference and no item id — so the post-submit drill-in showed a
/// thinner receipt than the same transfer sent on its own, which is what the
/// customer noticed. GetBatchItemReceipt needs the item UUID the submit result
/// lacks, but GetBatchReceipt(batchId) returns every item WITH its reference and
/// the rich fields, so the detail is fetched once and merged into the leg's own
/// receipt — keeping that receipt's live status and "all recipients" navigation
/// rather than re-routing to a detail-only screen. No proto change.
///
/// Pinned as source text: the invariant is the merge and its source, not a
/// runtime figure.
void main() {
  final src = File('lib/src/features/funds/presentation/view/send_funds/'
          'transfer_receipt_screen.dart')
      .readAsStringSync();
  String flat(String s) => s.replaceAll(RegExp(r'\s+'), '');
  bool has(String needle) => flat(src).contains(flat(needle));

  test('the rich leg detail is fetched from GetBatchReceipt by batchId', () {
    expect(has('getBatchReceipt(batchId)'), isTrue,
        reason: 'the submit result has no item UUID for GetBatchItemReceipt; '
            'GetBatchReceipt returns items keyed by reference');
    expect(has('Map<String, BatchReceiptItemEntity>? _legDetailByRef'), isTrue);
  });

  test('the leg receipt merges narration and provider reference', () {
    expect(has("if (providerRef.isNotEmpty) 'providerReference': providerRef"),
        isTrue,
        reason: 'the Transaction Ref row must populate on a batch leg');
    expect(has("if (narration.isNotEmpty) 'narration': narration"), isTrue,
        reason: 'the Description row must populate on a batch leg');
  });

  test('batch-level funding is NOT copied onto a single leg', () {
    // A batch is funded collectively; copying the whole batch breakdown onto
    // one leg would misreport the debit. The deliberate omission is documented
    // at the merge so a future edit does not "helpfully" add it back.
    expect(has('Funding is') && has('NOT copied down'), isTrue,
        reason: 'the omission of per-leg funding must be deliberate and '
            'documented, not an accident');
  });
}
