import 'package:equatable/equatable.dart';

enum OtpStatus { initial, submitting, success, failure }

class OtpState extends Equatable {
  const OtpState({
    this.otp = '',
    this.status = OtpStatus.initial,
    this.errorMessage,
    this.resendCount = 0,
    this.onboardingComplete = false,
  });

  static const length = 6;

  final String otp;
  final OtpStatus status;
  final String? errorMessage;
  final int resendCount; // lets the UI react to every resend, even back to back
  final bool onboardingComplete;
  bool get isComplete => otp.length == length;
  bool get isSubmitting => status == OtpStatus.submitting;
  bool get hasError => status == OtpStatus.failure;

  OtpState copyWith({
    String? otp,
    OtpStatus? status,
    String? errorMessage, // reset to null unless passed
    int? resendCount,
    bool? onboardingComplete,
  }) {
    return OtpState(
      otp: otp ?? this.otp,
      status: status ?? this.status,
      errorMessage: errorMessage,
      resendCount: resendCount ?? this.resendCount,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  @override
  List<Object?> get props => [
    otp,
    status,
    errorMessage,
    resendCount,
    onboardingComplete,
  ];
}
