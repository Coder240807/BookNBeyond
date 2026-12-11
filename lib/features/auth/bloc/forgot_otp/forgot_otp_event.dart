import 'package:equatable/equatable.dart';

sealed class ForgotOtpEvent extends Equatable {
  const ForgotOtpEvent();

  @override
  List<Object?> get props => [];
}

final class ForgotOtpChanged extends ForgotOtpEvent {
  const ForgotOtpChanged(this.otp);
  final String otp;

  @override
  List<Object?> get props => [otp];
}

final class ForgotOtpSubmitted extends ForgotOtpEvent {
  const ForgotOtpSubmitted();
}

final class ForgotOtpResendPressed extends ForgotOtpEvent {
  const ForgotOtpResendPressed();
}
