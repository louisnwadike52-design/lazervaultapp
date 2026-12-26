import 'package:equatable/equatable.dart';
import 'education_history_entity.dart';
import 'education_pin_entity.dart';

class EducationPurchaseEntity extends Equatable {
  final String id;
  final String userId;
  final String accountId;
  final String billType;
  final String providerId;
  final String reference;
  final double amount;
  final String status;
  final String customerNumber;
  final String metadata;
  final String createdAt;
  final double newBalance;
  final List<EducationPinEntity> pins;
  final String message;

  const EducationPurchaseEntity({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.billType,
    required this.providerId,
    required this.reference,
    required this.amount,
    required this.status,
    required this.customerNumber,
    required this.metadata,
    required this.createdAt,
    required this.newBalance,
    required this.pins,
    required this.message,
  });

  /// Build a purchase from a history row — used when re-opening the PIN receipt
  /// from the central transaction-history tab, which only yields history rows.
  /// The fields the history endpoint does not carry (userId / accountId /
  /// newBalance / metadata) are left empty; the receipt renders the PINs,
  /// amount, status, provider and reference, which history does carry.
  factory EducationPurchaseEntity.fromHistory(EducationHistoryEntity h) {
    return EducationPurchaseEntity(
      id: h.id,
      userId: '',
      accountId: '',
      billType: h.providerName,
      providerId: h.providerId,
      reference: h.reference,
      amount: h.amount,
      status: h.status,
      customerNumber: h.phoneNumber,
      metadata: '',
      createdAt: h.createdAt,
      newBalance: 0,
      pins: h.pins,
      message: '',
    );
  }

  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  // Async backend returns 'processing'/'awaiting_webhook' for an in-flight
  // purchase whose PINs haven't been generated yet — treat these as pending so
  // the result screen renders a pending state (and reconciles) instead of the
  // misleading "Purchase Successful! / 0 PINs generated".
  //
  // 'manual_review' is the same shape from the customer's side: the provider
  // took the money but we have no PIN to show yet (e.g. epins returned success
  // with no parseable PIN — the backend parks it for a human to deliver the PIN
  // or refund). Render it as pending, NOT as a "successful" purchase with zero
  // PINs or a hard failure.
  bool get isPending =>
      status == 'pending' ||
      status == 'processing' ||
      status == 'awaiting_webhook' ||
      status == 'manual_review';

  @override
  List<Object?> get props => [
        id,
        userId,
        accountId,
        billType,
        providerId,
        reference,
        amount,
        status,
        customerNumber,
        metadata,
        createdAt,
        newBalance,
        pins,
        message
      ];
}
