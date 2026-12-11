part of 'signup_bloc.dart';

sealed class SignUpEvent {}

final class SignUpEmailChanged extends SignUpEvent {
  SignUpEmailChanged(this.value);
  final String value;
}

final class SignUpPasswordChanged extends SignUpEvent {
  SignUpPasswordChanged(this.value);
  final String value;
}

final class SignUpConfirmChanged extends SignUpEvent {
  SignUpConfirmChanged(this.value);
  final String value;
}

final class SignUpSubmitted extends SignUpEvent {}
