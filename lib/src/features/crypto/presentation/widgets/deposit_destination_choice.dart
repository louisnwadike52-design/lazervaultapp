import 'package:equatable/equatable.dart';

/// Where a routed deposit's naira should be sent, as chosen by the customer.
///
/// Two shapes and never a mixture, mirroring the server's CHECK constraint:
/// a Mono-LINKED account (an opaque id banking-service resolves, user-scoped,
/// at payout) or a TYPED account number (bank code + number + the name a name
/// enquiry resolved). Half a destination is how an automated payout acquires a
/// missing account number and fails at the provider after the crypto has
/// already been sold.
class DepositDestinationChoice extends Equatable {
  const DepositDestinationChoice.linked({
    required String this.linkedAccountId,
    required this.accountName,
    required this.displayBank,
    required this.displayNumber,
  })  : bankCode = null,
        accountNumber = null;

  const DepositDestinationChoice.typed({
    required String this.bankCode,
    required String this.accountNumber,
    required this.accountName,
    required this.displayBank,
    required this.displayNumber,
  }) : linkedAccountId = null;

  /// Set for a linked account; null for a typed one.
  final String? linkedAccountId;

  /// Set for a typed account; null for a linked one.
  final String? bankCode;
  final String? accountNumber;

  /// The resolved holder name. Required for both: for a typed account it is
  /// the only evidence a name enquiry was ever done, and the server refuses
  /// without it.
  final String accountName;

  /// For the screen to render. Never sent to the server.
  final String displayBank;
  final String displayNumber;

  bool get isLinked => linkedAccountId != null;

  @override
  List<Object?> get props => [
        linkedAccountId,
        bankCode,
        accountNumber,
        accountName,
        displayBank,
        displayNumber,
      ];
}

/// Masks all but the last four digits for display.
///
/// Applied at DISPLAY time, never to the stored value: the server needs the
/// full number to pay out, and `LinkedBankAccount.accountNumber` is documented
/// "Masked: ****1234" while actually holding the full ten digits — so the only
/// safe assumption is that nothing upstream has masked anything.
String maskAccountNumber(String raw) {
  final digits = raw.trim();
  if (digits.length <= 4) return digits;
  return '••••${digits.substring(digits.length - 4)}';
}
