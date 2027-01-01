import 'package:equatable/equatable.dart';
import 'package:travel_app/features/vendorkyc/data/vendorkyc_model.dart';

enum VendorKycActionStatus { initial, loading, success, failure }

class VendorKycState extends Equatable {
  const VendorKycState({
    this.kycStatus = VendorKycActionStatus.initial,
    this.payoutLoadStatus = VendorKycActionStatus.initial,
    this.otpStatus = VendorKycActionStatus.initial,
    this.payoutSaveStatus = VendorKycActionStatus.initial,
    this.application,
    this.payoutStatus,
    this.payoutAccount,
    this.fieldErrors = const {},
    this.errorMessage,
    this.errorCode,
    this.successMessage,
    this.idempotencyKey,
    this.otpCooldownSeconds = 0,
  });

  final VendorKycActionStatus kycStatus;
  final VendorKycActionStatus payoutLoadStatus;
  final VendorKycActionStatus otpStatus;
  final VendorKycActionStatus payoutSaveStatus;

  final VendorApplication? application;
  final PayoutStatus? payoutStatus;
  final PayoutAccount? payoutAccount;

  final Map<String, String> fieldErrors;
  final String? errorMessage;
  final String? errorCode;
  final String? successMessage;

  final String? idempotencyKey;
  final int otpCooldownSeconds;

  bool get isSubmittingKyc => kycStatus == VendorKycActionStatus.loading;
  bool get isLoadingPayout => payoutLoadStatus == VendorKycActionStatus.loading;
  bool get isRequestingOtp => otpStatus == VendorKycActionStatus.loading;
  bool get isSavingPayout => payoutSaveStatus == VendorKycActionStatus.loading;
  bool get canRequestOtp => !isRequestingOtp && otpCooldownSeconds == 0;

  VendorKycState copyWith({
    VendorKycActionStatus? kycStatus,
    VendorKycActionStatus? payoutLoadStatus,
    VendorKycActionStatus? otpStatus,
    VendorKycActionStatus? payoutSaveStatus,
    VendorApplication? application,
    PayoutStatus? payoutStatus,
    PayoutAccount? payoutAccount,
    Map<String, String>? fieldErrors,
    String? errorMessage,
    String? errorCode,
    String? successMessage,
    String? idempotencyKey,
    int? otpCooldownSeconds,
    bool clearErrors = false,
    bool clearSuccess = false,
    bool clearIdempotencyKey = false,
  }) {
    return VendorKycState(
      kycStatus: kycStatus ?? this.kycStatus,
      payoutLoadStatus: payoutLoadStatus ?? this.payoutLoadStatus,
      otpStatus: otpStatus ?? this.otpStatus,
      payoutSaveStatus: payoutSaveStatus ?? this.payoutSaveStatus,
      application: application ?? this.application,
      payoutStatus: payoutStatus ?? this.payoutStatus,
      payoutAccount: payoutAccount ?? this.payoutAccount,
      fieldErrors: clearErrors ? const {} : (fieldErrors ?? this.fieldErrors),
      errorMessage: clearErrors ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearErrors ? null : (errorCode ?? this.errorCode),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
      idempotencyKey: clearIdempotencyKey
          ? null
          : (idempotencyKey ?? this.idempotencyKey),
      otpCooldownSeconds: otpCooldownSeconds ?? this.otpCooldownSeconds,
    );
  }

  @override
  List<Object?> get props => [
    kycStatus,
    payoutLoadStatus,
    otpStatus,
    payoutSaveStatus,
    application,
    payoutStatus,
    payoutAccount,
    fieldErrors,
    errorMessage,
    errorCode,
    successMessage,
    idempotencyKey,
    otpCooldownSeconds,
  ];
}
