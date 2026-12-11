import 'package:equatable/equatable.dart';

sealed class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object?> get props => [];
}

final class OtpChanged extends OtpEvent {
  const OtpChanged(this.otp);
  final String otp;

  @override
  List<Object?> get props => [otp];
}

final class OtpSubmitted extends OtpEvent {
  const OtpSubmitted();
}

final class OtpResendPressed extends OtpEvent {
  const OtpResendPressed();
}
