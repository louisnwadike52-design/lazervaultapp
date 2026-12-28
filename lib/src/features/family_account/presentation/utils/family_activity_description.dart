import '../../domain/entities/family_account_entities.dart';

/// Service-aware, user-friendly one-liner for a Family & Friends activity row.
///
/// Shared by the detail screen and the statement PDF so both read the same.
/// A utility spend is stored on the ledger as a raw hold description like
/// `Sent funds to Airtime purchase hold - 4992..f8c 07067334850` — technically
/// accurate but meaningless to a member. This turns it into "Bought ₦200
/// airtime for 07067334850" so a statement reads in plain language.
///
/// [amountText] is the already-formatted amount (with its currency symbol) so
/// the caller controls money formatting.
String familyActivityDescription(FamilyTransaction t, String amountText) {
  final desc = (t.description ?? '').trim();
  final merchant = (t.merchantName ?? '').trim();
  switch (t.type) {
    case FamilyTransactionType.spending:
      return _humanizeSpend(desc.isNotEmpty ? desc : merchant, amountText);
    case FamilyTransactionType.contribution:
      return desc.isNotEmpty ? desc : 'Contributed $amountText to the pool';
    case FamilyTransactionType.allocation:
      return desc.isNotEmpty ? desc : 'Allocated $amountText';
    case FamilyTransactionType.refund:
      return desc.isNotEmpty ? desc : 'Refund of $amountText';
    case FamilyTransactionType.removal:
      return desc.isNotEmpty ? desc : 'Returned to the pool on removal';
    case FamilyTransactionType.adjustment:
      return desc.isNotEmpty ? desc : 'Balance adjustment';
  }
}

String _humanizeSpend(String raw, String amount) {
  final low = raw.toLowerCase();
  final phone = _extractPhone(raw);
  final forPhone = phone != null ? ' for $phone' : '';
  // Order matters: check the more specific words first.
  if (low.contains('airtime')) return 'Bought $amount airtime$forPhone';
  if (low.contains('data')) return 'Bought $amount data$forPhone';
  if (low.contains('electric') || low.contains('meter') || low.contains('disco')) {
    return 'Paid $amount for electricity';
  }
  if (low.contains('cable') ||
      low.contains('dstv') ||
      low.contains('gotv') ||
      low.contains('startimes') ||
      low.contains('showmax')) {
    return 'Paid $amount for cable TV';
  }
  if (low.contains('internet')) return 'Paid $amount for internet';
  if (low.contains('water')) return 'Paid $amount for water';
  if (low.contains('exam') || low.contains('education') || low.contains('epin')) {
    return 'Bought $amount exam PINs';
  }
  if (low.contains('betting') || low.contains('bet ')) {
    return 'Funded betting with $amount';
  }
  if (low.contains('gift') || low.contains('voucher')) {
    return 'Bought $amount gift card';
  }
  // A genuine person-to-person spend keeps the recipient's name.
  final who = _stripSentTo(raw);
  if (who.isNotEmpty && !_looksLikeInternalRef(who)) {
    return 'Sent $amount to $who';
  }
  return 'Spent $amount';
}

String? _extractPhone(String s) =>
    RegExp(r'(0\d{10}|\d{11})').firstMatch(s)?.group(0);

String _stripSentTo(String s) {
  var v = s.trim();
  final low = v.toLowerCase();
  for (final p in ['sent funds to ', 'sent to ']) {
    if (low.startsWith(p)) {
      v = v.substring(p.length).trim();
      break;
    }
  }
  return v;
}

/// A leftover internal reference (uuid / "purchase hold - ...") is not a name.
bool _looksLikeInternalRef(String s) {
  final low = s.toLowerCase();
  return low.contains('purchase hold') ||
      low.contains(' hold -') ||
      RegExp(r'[0-9a-f]{8}-[0-9a-f]{4}').hasMatch(low);
}
