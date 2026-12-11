part of 'login_bloc.dart';

enum LoginStatus { initial, loading, success, failure }

final class LoginState extends Equatable {
  const LoginState({
    this.email = '',
    this.password = '',
    this.obscure = true,
    this.remember = false,
    this.status = LoginStatus.initial,
    this.emailError,
    this.passwordError,
    this.formError,
  });

  final String email, password;
  final bool obscure, remember;
  final LoginStatus status;
  final String? emailError, passwordError, formError;

  bool get canSubmit =>
      AuthValidators.email(email) == null &&
      AuthValidators.password(password) == null &&
      status != LoginStatus.loading;

  LoginState copyWith({
    String? email,
    String? password,
    bool? obscure,
    bool? remember,
    LoginStatus? status,
    String? emailError,
    String? passwordError,
    String? formError,
  }) => LoginState(
    email: email ?? this.email,
    password: password ?? this.password,
    obscure: obscure ?? this.obscure,
    remember: remember ?? this.remember,
    status: status ?? this.status,
    emailError: emailError,
    passwordError: passwordError,
    formError: formError,
  );

  @override
  List<Object?> get props => [
    email,
    password,
    obscure,
    remember,
    status,
    emailError,
    passwordError,
    formError,
  ];
}
