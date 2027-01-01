import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart';
import 'package:travel_app/features/vendorkyc/cubit/vendor_kyc_state.dart';
import 'package:travel_app/features/vendorkyc/data/vendorkyc_model.dart';
import 'package:travel_app/features/vendorkyc/data/vendorkyc_repository.dart';
import 'package:travel_app/features/vendorkyc/validators/validator.dart';
import 'package:uuid/uuid.dart';

class VendorKycCubit extends Cubit<VendorKycState> {
  VendorKycCubit({VendorKycRepository? repository, Uuid? uuid})
    : _repository = repository ?? VendorKycRepository(),
      _uuid = uuid ?? const Uuid(),
      super(const VendorKycState());

  final VendorKycRepository _repository;
  final Uuid _uuid;
  Timer? _otpTimer;

  static const int _otpCooldownDuration = 30;

  Future<void> submitApplication({
    required String documentPath,
    int? documentSizeBytes,
    required String gstIN,
    required String addressLine,
    required String city,
    String? postalCode,
    String? documentFileName,
  }) async {
    final validation = VendorKycValidators.validateApplication(
      documentPath: documentPath,
      documentSizeBytes: documentSizeBytes,
      gstIN: gstIN,
      addressLine: addressLine,
      city: city,
      postalCode: postalCode,
    );

    if (!validation.isValid) {
      emit(
        state.copyWith(
          kycStatus: VendorKycActionStatus.failure,
          fieldErrors: validation.errors,
          errorMessage: 'Please fix the highlighted fields.',
          clearSuccess: true,
        ),
      );
      return;
    }

    final attemptKey = state.idempotencyKey ?? _uuid.v4();

    emit(
      state.copyWith(
        kycStatus: VendorKycActionStatus.loading,
        idempotencyKey: attemptKey,
        clearErrors: true,
        clearSuccess: true,
      ),
    );

    try {
      final application = await _repository.submitApplication(
        VendorApplicationRequest(
          documentPath: documentPath,
          documentFileName: documentFileName,
          gstIN: gstIN,
          addressLine: addressLine,
          city: city,
          postalCode: postalCode,
          idempotencyKey: attemptKey,
        ),
      );

      emit(
        state.copyWith(
          kycStatus: VendorKycActionStatus.success,
          application: application,
          successMessage: 'Vendor application submitted.',
          clearErrors: true,
          clearIdempotencyKey: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          kycStatus: VendorKycActionStatus.failure,
          errorMessage: e.message,
          errorCode: e.code,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          kycStatus: VendorKycActionStatus.failure,
          errorMessage: 'Something went wrong while submitting KYC.',
        ),
      );
    }
  }

  Future<void> loadPayoutStatus() async {
    emit(
      state.copyWith(
        payoutLoadStatus: VendorKycActionStatus.loading,
        clearErrors: true,
      ),
    );

    try {
      final status = await _repository.getPayoutStatus();
      emit(
        state.copyWith(
          payoutLoadStatus: VendorKycActionStatus.success,
          payoutStatus: status,
          payoutAccount: status.payoutAccount,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          payoutLoadStatus: VendorKycActionStatus.failure,
          errorMessage: e.message,
          errorCode: e.code,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          payoutLoadStatus: VendorKycActionStatus.failure,
          errorMessage: 'Could not load payout status.',
        ),
      );
    }
  }

  Future<void> requestPayoutOtp({String? method}) async {
    if (!state.canRequestOtp) return;

    emit(
      state.copyWith(
        otpStatus: VendorKycActionStatus.loading,
        clearErrors: true,
        clearSuccess: true,
      ),
    );

    try {
      await _repository.requestPayoutOtp(method: method);
      emit(
        state.copyWith(
          otpStatus: VendorKycActionStatus.success,
          successMessage: 'OTP sent to your registered email.',
          otpCooldownSeconds: _otpCooldownDuration,
        ),
      );
      _startOtpCooldown();
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          otpStatus: VendorKycActionStatus.failure,
          errorMessage: e.message,
          errorCode: e.code,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          otpStatus: VendorKycActionStatus.failure,
          errorMessage: 'Failed to send OTP. Please try again.',
        ),
      );
    }
  }

  Future<void> savePayoutAccount({
    required String method,
    required String accountHolderName,
    required String otp,
    String? upiId,
    String? ifscCode,
    String? accountNumber,
  }) async {
    final validation = VendorKycValidators.validatePayoutAccount(
      method: method,
      accountHolderName: accountHolderName,
      otp: otp,
      upiId: upiId,
      ifscCode: ifscCode,
      accountNumber: accountNumber,
    );

    if (!validation.isValid) {
      emit(
        state.copyWith(
          payoutSaveStatus: VendorKycActionStatus.failure,
          fieldErrors: validation.errors,
          errorMessage: 'Please fix the highlighted fields.',
          clearSuccess: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        payoutSaveStatus: VendorKycActionStatus.loading,
        clearErrors: true,
        clearSuccess: true,
      ),
    );

    final normalizedMethod = method.trim().toUpperCase();
    final request = normalizedMethod == 'UPI'
        ? PayoutAccountRequest.upi(
            accountHolderName: accountHolderName,
            otp: otp,
            upiId: upiId ?? '',
          )
        : PayoutAccountRequest.bankAccount(
            accountHolderName: accountHolderName,
            otp: otp,
            ifscCode: ifscCode ?? '',
            accountNumber: accountNumber ?? '',
          );

    try {
      final account = await _repository.savePayoutAccount(request);
      emit(
        state.copyWith(
          payoutSaveStatus: VendorKycActionStatus.success,
          payoutAccount: account,
          successMessage: 'Payout account saved.',
          clearErrors: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          payoutSaveStatus: VendorKycActionStatus.failure,
          errorMessage: e.message,
          errorCode: e.code,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          payoutSaveStatus: VendorKycActionStatus.failure,
          errorMessage: 'Could not save payout account.',
        ),
      );
    }
  }

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    final updated = Map<String, String>.from(state.fieldErrors)..remove(field);
    emit(state.copyWith(fieldErrors: updated));
  }

  void resetIdempotencyKey() {
    emit(state.copyWith(clearIdempotencyKey: true));
  }

  void _startOtpCooldown() {
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = state.otpCooldownSeconds - 1;
      if (remaining <= 0) {
        timer.cancel();
        emit(state.copyWith(otpCooldownSeconds: 0));
      } else {
        emit(state.copyWith(otpCooldownSeconds: remaining));
      }
    });
  }

  @override
  Future<void> close() {
    _otpTimer?.cancel();
    return super.close();
  }
}
