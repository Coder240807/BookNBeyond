part of 'reset_password_bloc.dart';

sealed class ResetPasswordEvent extends Equatable {
  const ResetPasswordEvent();

  @override
  List<Object?> get props => [];
}

final class ResetPasswordChanged extends ResetPasswordEvent {
  const ResetPasswordChanged(this.value);
  final String value;

  @override
  List<Object?> get props => [value];
}

final class ResetConfirmChanged extends ResetPasswordEvent {
  const ResetConfirmChanged(this.value);
  final String value;

  @override
  List<Object?> get props => [value];
}

final class ResetPasswordSubmitted extends ResetPasswordEvent {
  const ResetPasswordSubmitted();
}
