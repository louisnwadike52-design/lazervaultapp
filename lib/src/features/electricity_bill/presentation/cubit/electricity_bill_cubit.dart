import 'package:lazervault/src/features/crypto_pay/domain/crypto_funding_failure.dart';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lazervault/src/features/crypto_pay/domain/fund_payment_with_crypto.dart';
import '../../../../../core/cache/cache_config.dart';
import '../../../../../core/cache/swr_cache_manager.dart';
import '../../domain/entities/bill_payment_entity.dart';
import '../../domain/entities/provider_entity.dart';
import '../../domain/repositories/electricity_bill_repository.dart';
import '../../../../../core/utils/user_friendly_error.dart';
import '../../../../core/errors/failures.dart';
import 'electricity_bill_state.dart';

class ElectricityBillCubit extends Cubit<ElectricityBillState> {
  final ElectricityBillRepository repository;
  final SWRCacheManager? _cacheManager;

  ElectricityBillCubit({
    required this.repository,
    SWRCacheManager? cacheManager,
  })  : _cacheManager = cacheManager,
        super(ElectricityBillInitial());

  Future<void> getProviders({String? country}) async {
    if (isClosed) return;

    if (_cacheManager != null) {
      await _getProvidersWithCache(country: country);
    } else {
      await _getProvidersDirect(country: country);
    }
  }

  Future<void> _getProvidersWithCache({String? country}) async {
    final cacheKey = 'electricity_providers:${country ?? 'all'}';

    await for (final result
        in _cacheManager!.get<List<ElectricityProviderEntity>>(
      key: cacheKey,
      fetcher: () async {
        final result = await repository.getProviders(country: country);
        return result.fold(
          (failure) => throw Exception(failure.message),
          (providers) => providers,
        );
      },
      config: CacheConfig.electricityProviders,
      serializer: (providers) =>
          jsonEncode(providers.map((p) => p.toJson()).toList()),
      deserializer: (json) => (jsonDecode(json) as List)
          .map((j) =>
              ElectricityProviderEntity.fromJson(j as Map<String, dynamic>))
          .toList(),
    )) {
      if (isClosed) return;
      if (result.hasData) {
        emit(ProvidersLoaded(
          providers: result.data!,
          isStale: result.isStale,
        ));
      } else if (result.hasError) {
        emit(ElectricityBillError(
            message: getUserFriendlyErrorMessage(result.error),
            background: true));
      }
    }
  }

  Future<void> _getProvidersDirect({String? country}) async {
    emit(ElectricityBillLoading());

    final result = await repository.getProviders(country: country);

    if (isClosed) return;
    result.fold(
      (failure) => emit(
          ElectricityBillError(message: failure.message, background: true)),
      (providers) => emit(ProvidersLoaded(providers: providers)),
    );
  }

  Future<void> syncProviders() async {
    if (isClosed) return;
    emit(ProvidersSyncing());

    final result = await repository.syncProviders();

    if (isClosed) return;
    result.fold(
      (failure) => emit(
          ElectricityBillError(message: failure.message, background: true)),
      (_) => emit(ProvidersSynced()),
    );
  }

  Future<void> validateMeter({
    required String providerCode,
    required String meterNumber,
    required MeterType meterType,
  }) async {
    if (isClosed) return;
    emit(MeterValidating());

    final result = await repository.validateMeter(
      providerCode: providerCode,
      meterNumber: meterNumber,
      meterType: meterType,
    );

    if (isClosed) return;
    result.fold(
      // UNAVAILABLE means no provider could be reached, so nothing was decided
      // about this meter. Carrying that through is what lets the screen offer
      // "continue if you are sure" instead of claiming the number is wrong.
      (failure) => emit(MeterValidationFailed(
        message: failure.message,
        isUnavailable: _isUnavailable(failure),
      )),
      (validationResult) {
        // A response is not a confirmation. The backend answers a REJECTED
        // meter with a normal success envelope carrying is_valid=false, and
        // this emitted MeterValidated regardless — so every disco a user
        // picked came back looking confirmed. The smart path already made
        // this distinction; the manual path did not.
        //
        // Require a customer NAME as well: that is what the payer checks
        // before releasing money, and an electricity vend cannot be recalled
        // once the token is issued.
        final confirmed = validationResult.isValid &&
            validationResult.customerName.trim().isNotEmpty;
        if (!confirmed) {
          emit(MeterValidationFailed(
            message: 'We could not confirm this meter with the provider. '
                'Please check the meter number and provider.',
            // The provider ANSWERED and did not recognise it. That is a
            // verdict, not an outage, so the screen must not offer to
            // continue on the customer's own confirmation.
            isUnavailable: false,
          ));
          return;
        }
        // USE THE CLASS THE DISCO CONFIRMED, not the one the user guessed.
        //
        // The provider's verify names a meter only for its REAL class, so the
        // backend races both and returns the class that actually matched
        // (validationResult.meterType). Echoing the request's `meterType` here
        // is precisely how a PREPAID meter, looked up as postpaid from a saved
        // beneficiary or a default, sailed through to a confirm screen — and a
        // receipt — labelled "Postpaid", and was then charged postpaid and
        // returned no token. Trust the confirmed class; fall back to the request
        // only when the backend did not determine one.
        final confirmedType = validationResult.meterType;
        emit(MeterValidated(
          validationResult: validationResult,
          providerCode: providerCode,
          meterNumber: meterNumber,
          meterType: confirmedType,
        ));
      },
    );
  }

  Future<void> smartValidateMeter({required String meterNumber}) async {
    if (isClosed) return;
    emit(SmartMeterValidating());

    final result = await repository.smartValidateMeter(
      meterNumber: meterNumber,
    );

    if (isClosed) return;
    result.fold(
      (failure) => emit(SmartMeterValidationFailed(
        message: failure.message,
        isUnavailable: _isUnavailable(failure),
      )),
      (smartResult) {
        if (smartResult.isValid) {
          emit(SmartMeterValidated(result: smartResult));
        } else {
          emit(SmartMeterValidationFailed(
            message: 'Meter not found. Try manual entry.',
          ));
        }
      },
    );
  }

  Future<void> initiatePayment({
    required String providerCode,
    required String meterNumber,
    required MeterType meterType,
    required double amount,
    required String currency,
    required String accountId,
    required String phoneNumber,
    String? paymentGateway,
    String? beneficiaryId,

    /// Pay with crypto: the asset to sell to fund this payment,
    /// lowercase. Null means the ordinary wallet-funded payment.
    String? fundingAsset,
  }) async {
    if (isClosed) return;
    emit(PaymentInitiating());

    final result = await repository.initiatePayment(
      providerCode: providerCode,
      meterNumber: meterNumber,
      meterType: meterType,
      amount: amount,
      currency: currency,
      accountId: accountId,
      phoneNumber: phoneNumber,
      paymentGateway: paymentGateway,
      beneficiaryId: beneficiaryId,
      fundingAsset: fundingAsset,
    );

    if (isClosed) return;
    result.fold(
      (failure) => emit(ElectricityBillError(message: failure.message)),
      (payment) {
        emit(PaymentInitiated(payment: payment));
        // The processing screen handles polling for verification via _startPolling
      },
    );
  }

  /// Initiate payment with verification token (for PIN-validated transactions)
  /// Payment completes synchronously on the backend - no polling needed.
  Future<void> initiatePaymentWithToken({
    required String providerCode,
    required String meterNumber,
    required MeterType meterType,
    required double amount,
    required String currency,
    required String accountId,
    required String phoneNumber,
    required String transactionId,
    required String verificationToken,
    String? paymentGateway,
    String? beneficiaryId,

    /// Pay with crypto: the asset to sell to fund this payment, lowercase.
    /// Null means the ordinary wallet-funded payment.
    String? fundingAsset,
  }) async {
    if (isClosed) return;
    emit(PaymentInitiating());

    final result = await repository.initiatePayment(
      providerCode: providerCode,
      meterNumber: meterNumber,
      meterType: meterType,
      amount: amount,
      currency: currency,
      accountId: accountId,
      phoneNumber: phoneNumber,
      paymentGateway: paymentGateway,
      beneficiaryId: beneficiaryId,
      transactionId: transactionId,
      verificationToken: verificationToken,
      fundingAsset: fundingAsset,
    );

    if (isClosed) return;

    final payment = result.fold(
      (failure) {
        emit(ElectricityBillError(message: failure.message));
        return null;
      },
      (payment) => payment,
    );

    if (payment == null) return;

    // ===== PAY WITH CRYPTO — STEP 2 OF THE ORDER =====
    //
    // The payment is recorded and NOTHING has been converted. The branches
    // below verify and then declare success; for a parked payment there is no
    // provider payment to verify yet, so this returns before reaching them.
    //
    // Keyed on what the CALLER asked for, not on the returned status: a
    // parked payment reads back as `pending`, which an ordinary payment can
    // also be, and the two must not be confused.
    final asset = fundingAsset?.trim().toLowerCase() ?? '';
    if (asset.isNotEmpty) {
      try {
        await fundPaymentWithCrypto(
          accountId: accountId,
          paymentReference: payment.referenceNumber,
          // THE SERVER'S TOTAL — it echoes face + platform fee in
          // total_amount precisely so the conversion covers the whole debit.
          // Converting `amount` alone lands short by the fee.
          requiredMinor: (payment.totalAmount * 100).round(),
          asset: asset,
          service: 'electricity',
        );
      } catch (e) {
        if (isClosed) return;
        // Not "you have not been charged": the conversion may have started
        // and we simply lost the reply.
        emit(ElectricityBillError(message: _fundingMessage(e)));
        return;
      }
      if (isClosed) return;
      emit(ElectricityAwaitingCryptoFunding(payment: payment, asset: asset));
      return;
    }

    if (payment.isCompleted) {
      // Sync mode: payment completed — fetch full receipt (includes token).
      emit(PaymentInitiated(payment: payment));
      final verifyResult =
          await repository.verifyPayment(paymentId: payment.id);
      if (isClosed) return;
      verifyResult.fold(
        (failure) {
          _cacheManager?.invalidatePattern('electricity_providers:');
          emit(PaymentSuccess(payment: payment));
        },
        (fullPayment) {
          _cacheManager?.invalidatePattern('electricity_providers:');
          emit(PaymentSuccess(payment: fullPayment));
        },
      );
    } else if (payment.isPending || payment.isProcessing) {
      // Async mode: backend accepted the payment but hasn't received the token yet.
      // Navigate to receipt screen immediately; it will poll until the token arrives.
      emit(AsyncPaymentPending(payment: payment));
    } else {
      emit(PaymentInitiated(payment: payment));
    }
  }

  Future<void> verifyPayment({required String paymentId}) async {
    if (isClosed) return;

    // Capture payment from current state — covers both sync and async modes
    BillPaymentEntity? currentPayment;
    final currentState = state;
    if (currentState is PaymentInitiated) {
      currentPayment = currentState.payment;
    } else if (currentState is PaymentProcessing) {
      currentPayment = currentState.payment;
    } else if (currentState is PaymentVerified) {
      currentPayment = currentState.payment;
    } else if (currentState is AsyncPaymentPending) {
      currentPayment = currentState.payment;
    }

    if (currentPayment == null) return;

    // Emit progressive states for better UX
    emit(PaymentProcessing(
      payment: currentPayment,
      progress: 0.1,
      currentStep: 'Validating meter number...',
    ));

    await Future.delayed(const Duration(milliseconds: 500));

    // C10: Fixed inverted isClosed logic - emit only when NOT closed
    if (!isClosed) {
      emit(PaymentProcessing(
        payment: currentPayment,
        progress: 0.3,
        currentStep: 'Checking account balance...',
      ));
    }

    await Future.delayed(const Duration(milliseconds: 500));

    if (!isClosed) {
      emit(PaymentProcessing(
        payment: currentPayment,
        progress: 0.5,
        currentStep: 'Processing with provider...',
      ));
    }

    final result = await repository.verifyPayment(paymentId: paymentId);

    if (isClosed) return;

    result.fold(
      // Left side: Failure
      (failure) {
        if (!isClosed) {
          emit(ElectricityBillError(message: failure.message));
        }
      },
      // Right side: Success
      (payment) {
        if (isClosed) return;

        // Show progress near completion
        emit(PaymentProcessing(
          payment: payment,
          progress: 0.8,
          currentStep: 'Finalizing transaction...',
        ));

        if (payment.isCompleted) {
          // Invalidate provider cache after successful payment
          _cacheManager?.invalidatePattern('electricity_providers:');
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
      (failure) => emit(
          ElectricityBillError(message: failure.message, background: true)),
      (payments) => emit(PaymentHistoryLoaded(payments: payments)),
    );
  }

  Future<void> getPaymentReceipt({required String paymentId}) async {
    if (isClosed) return;
    emit(ReceiptLoading());

    final result = await repository.getPaymentReceipt(paymentId: paymentId);

    if (isClosed) return;
    result.fold(
      // background: the only callers are the receipt screen's pull-to-refresh
      // and its websocket balance hook, both of which report failure
      // themselves. Marked loud, this error travels to the STILL-MOUNTED
      // listener on the home screen behind it and lands there as a red
      // "Network error" seconds after the user walked back from the receipt.
      (failure) => emit(
        ElectricityBillError(message: failure.message, background: true),
      ),
      (receipt) => emit(ReceiptLoaded(receipt: receipt)),
    );
  }

  void reset() {
    if (isClosed) return;
    emit(ElectricityBillInitial());
  }

  /// Whether a failure means we could not REACH any provider, as opposed to a
  /// provider telling us the meter is not theirs.
  ///
  /// The backend returns gRPC UNAVAILABLE for the first case only. Network and
  /// deadline failures count too: in all of them nothing was decided about the
  /// meter, so the customer may proceed on their own confirmation rather than
  /// being told their number is wrong.
  bool _isUnavailable(Failure failure) {
    if (failure is! ServerFailure) return false;
    // statusCode is declared dynamic and may be an int, so normalise through
    // toString rather than calling a String method on it.
    final code = failure.statusCode?.toString().toUpperCase() ?? '';
    return code == 'UNAVAILABLE' ||
        code == 'DEADLINE_EXCEEDED' ||
        code == 'UNKNOWN';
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
