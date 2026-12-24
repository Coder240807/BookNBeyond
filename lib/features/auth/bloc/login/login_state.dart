part of 'login_bloc.dart';

enum LoginStatus { initial, loading, success, failure }

final class LoginState extends Equatable {
  const LoginState({
    this.email = '',
    this.password = '',
    this.obscure = true,
    this.status = LoginStatus.initial,
    this.emailError,
    this.formError,
  });

  final String email, password;
  final bool obscure;
  final LoginStatus status;
  final String? emailError, formError;

  bool get canSubmit =>
      AuthValidators.email(email) == null &&
      AuthValidators.password(password) == null &&
      status != LoginStatus.loading;

  LoginState copyWith({
    String? email,
    String? password,
    bool? obscure,
    LoginStatus? status,
    String? emailError,
    String? formError,
  }) => LoginState(
    email: email ?? this.email,
    password: password ?? this.password,
    obscure: obscure ?? this.obscure,
    status: status ?? this.status,
    emailError: emailError,
    formError: formError,
  );

  @override
  List<Object?> get props => [
    email,
    password,
    obscure,
    status,
    emailError,
    formError,
  ];
}
