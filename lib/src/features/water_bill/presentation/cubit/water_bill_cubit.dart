import 'package:lazervault/src/features/crypto_pay/domain/crypto_funding_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lazervault/src/features/crypto_pay/domain/crypto_funding_info.dart';
import 'package:lazervault/src/features/crypto_pay/domain/fund_payment_with_crypto.dart';
import '../../domain/repositories/water_bill_repository.dart';
import 'water_bill_state.dart';

class WaterBillCubit extends Cubit<WaterBillState> {
  final WaterBillRepository repository;

  WaterBillCubit({required this.repository}) : super(WaterBillInitial());

  Future<void> getProviders({String? country}) async {
    if (isClosed) return;
    emit(WaterBillLoading());

    final result = await repository.getProviders(country: country);

    if (isClosed) return;
    result.fold(
      (failure) => emit(WaterBillError(message: failure.message)),
      (providers) => emit(ProvidersLoaded(providers: providers)),
    );
  }

  Future<void> syncProviders() async {
    if (isClosed) return;
    emit(ProvidersSyncing());

    final result = await repository.syncProviders();

    if (isClosed) return;
    result.fold(
      (failure) => emit(WaterBillError(message: failure.message)),
      (_) => emit(ProvidersSynced()),
    );
  }

  Future<void> validateCustomer({
    required String providerCode,
    required String customerNumber,
  }) async {
    if (isClosed) return;
    emit(CustomerValidating());

    final result = await repository.validateCustomer(
      providerCode: providerCode,
      customerNumber: customerNumber,
    );

    if (isClosed) return;
    result.fold(
      (failure) => emit(CustomerValidationFailed(message: failure.message)),
      (validationResult) => emit(CustomerValidated(
        validationResult: validationResult,
        providerCode: providerCode,
        customerNumber: customerNumber,
      )),
    );
  }

  Future<void> initiatePayment({
    required String providerCode,
    required String customerNumber,
    required double amount,
    required String currency,
    required String accountId,
    String? paymentGateway,
    String? transactionId,
    String? verificationToken,

    /// Pay with crypto: the asset to sell to fund this payment,
    /// lowercase. Null means the ordinary wallet-funded payment.
    String? fundingAsset,
  }) async {
    if (isClosed) return;
    emit(PaymentInitiating());

    final result = await repository.initiatePayment(
      providerCode: providerCode,
      customerNumber: customerNumber,
      amount: amount,
      currency: currency,
      accountId: accountId,
      paymentGateway: paymentGateway,
      transactionId: transactionId,
      verificationToken: verificationToken,
      fundingAsset: fundingAsset,
    );

    if (isClosed) return;
    await result.fold(
      (failure) async => emit(WaterBillError(message: failure.message)),
      (payment) async {
        // ===== PAY WITH CRYPTO — STEP 2 OF THE ORDER =====
        //
        // The payment is recorded and NOTHING has been converted. Asking for
        // the conversion is a separate call. It must also NOT fall through to
        // verifyPayment below: there is no provider payment to verify yet,
        // and polling one into existence is not something a parked intent can
        // do.
        final funding = CryptoFundingInfo.fromMetadata(payment.metadata);
        if (funding != null) {
          try {
            await fundPaymentWithCrypto(
              accountId: accountId,
              paymentReference: payment.transactionReference ?? '',
              // The SERVER's total — face plus platform fee.
              requiredMinor: funding.requiredMinor,
              asset: funding.asset,
              service: 'water',
            );
          } catch (e) {
            if (isClosed) return;
            // Not "you have not been charged": the conversion may have
            // started and we simply lost the reply.
            emit(WaterBillError(message: _fundingMessage(e)));
            return;
          }
          if (isClosed) return;
          emit(WaterAwaitingCryptoFunding(
              payment: payment, asset: funding.asset));
          return;
        }

        emit(PaymentInitiated(payment: payment));
        // Automatically start verifying the payment
        verifyPayment(paymentId: payment.id);
      },
    );
  }

  Future<void> verifyPayment({required String paymentId}) async {
    if (isClosed) return;

    // Store payment before emitting - state changes between emits
    final currentPayment = state is PaymentInitiated
        ? (state as PaymentInitiated).payment
        : state is PaymentProcessing
            ? (state as PaymentProcessing).payment
            : null;
    if (currentPayment == null) return;

    // Emit progressive states for better UX
    emit(PaymentProcessing(
      payment: currentPayment,
      progress: 0.1,
      currentStep: 'Validating customer number...',
    ));

    await Future.delayed(const Duration(milliseconds: 500));

    if (isClosed) return;
    emit(PaymentProcessing(
      payment: currentPayment,
      progress: 0.3,
      currentStep: 'Checking account balance...',
    ));

    await Future.delayed(const Duration(milliseconds: 500));

    if (isClosed) return;
    emit(PaymentProcessing(
      payment: currentPayment,
      progress: 0.5,
      currentStep: 'Processing with provider...',
    ));

    final result = await repository.verifyPayment(paymentId: paymentId);

    if (isClosed) return;
    result.fold(
      (failure) => emit(WaterBillError(message: failure.message)),
      (payment) async {
        // Show progress near completion
        if (isClosed) return;
        emit(PaymentProcessing(
          payment: payment,
          progress: 0.8,
          currentStep: 'Finalizing transaction...',
        ));

        await Future.delayed(const Duration(milliseconds: 500));

        if (isClosed) return;
        if (payment.isCompleted) {
          emit(PaymentSuccess(payment: payment));
        } else if (payment.isFailed) {
          emit(PaymentFailed(
            payment: payment,
            errorMessage: payment.errorMessage ?? 'Payment failed',
          ));
        } else if (payment.isProcessing) {
          emit(PaymentProcessing(
              payment: payment, progress: 0.6, currentStep: 'Processing...'));
        } else {
          emit(PaymentVerified(payment: payment));
        }
      },
    );
  }

  Future<void> getPaymentHistory({int? limit, int? offset}) async {
    if (isClosed) return;
    emit(PaymentHistoryLoading());

    final result = await repository.getPaymentHistory(
      limit: limit,
      offset: offset,
    );

    if (isClosed) return;
    result.fold(
      (failure) => emit(WaterBillError(message: failure.message)),
      (payments) => emit(PaymentHistoryLoaded(payments: payments)),
    );
  }

  Future<void> getPaymentReceipt({required String paymentId}) async {
    if (isClosed) return;
    emit(ReceiptLoading());

    final result = await repository.getPaymentReceipt(paymentId: paymentId);

    if (isClosed) return;
    result.fold(
      (failure) => emit(WaterBillError(message: failure.message)),
      (receipt) => emit(ReceiptLoaded(receipt: receipt)),
    );
  }

  void reset() {
    if (isClosed) return;
    emit(WaterBillInitial());
  }
}

/// THE SERVER'S OWN SENTENCE, when the server actually decided.
///
/// A refusal — the feature gate, an unsupported coin, an amount below the
/// conversion floor, a holding too small — means NOTHING was converted and
/// nothing charged, and the server already says why in words written for a
/// customer. Replacing that with "check your history" sent people to look for
/// a record that was never written, about money that never moved. Only a LOST
/// REPLY is genuinely ambiguous, and that is the one case the old sentence is
/// right for. See CryptoFundingFailure.
String _fundingMessage(Object error) =>
    CryptoFundingFailure.from(error).message;
