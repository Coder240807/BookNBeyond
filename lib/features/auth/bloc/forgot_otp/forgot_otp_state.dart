import 'package:equatable/equatable.dart';

enum ForgotOtpStatus { initial, submitting, success, failure }

class ForgotOtpState extends Equatable {
  const ForgotOtpState({
    this.otp = '',
    this.status = ForgotOtpStatus.initial,
    this.errorMessage,
    this.resendCount = 0,
    this.resetToken,
  });

  static const length = 6;

  final String otp;
  final ForgotOtpStatus status;
  final String? errorMessage;
  final int resendCount;
  final String? resetToken;

  bool get isComplete => otp.length == length;
  bool get isSubmitting => status == ForgotOtpStatus.submitting;
  bool get hasError => status == ForgotOtpStatus.failure;

  ForgotOtpState copyWith({
    String? otp,
    ForgotOtpStatus? status,
    String? errorMessage,
    int? resendCount,
    String? resetToken,
  }) {
    return ForgotOtpState(
      otp: otp ?? this.otp,
      status: status ?? this.status,
      errorMessage: errorMessage,
      resendCount: resendCount ?? this.resendCount,
      resetToken: resetToken ?? this.resetToken,
    );
  }

  @override
  List<Object?> get props => [
    otp,
    status,
    errorMessage,
    resendCount,
    resetToken,
  ];
}
