part of 'signup_bloc.dart';

final class SignUpState extends Equatable {
  const SignUpState({
    this.email = '',
    this.password = '',
    this.confirm = '',
    this.loading = false,
    this.success = false,
    this.emailError,
    this.formError,
  });

  final String email, password, confirm;
  final bool loading, success;
  final String? emailError, formError;

  bool get canSubmit =>
      !loading &&
      AuthValidators.email(email) == null &&
      AuthValidators.password(password) == null &&
      confirm == password;

  SignUpState copyWith({
    String? email,
    String? password,
    String? confirm,
    bool? loading,
    bool success = false,
    String? Function()? emailError,
    String? Function()? formError,
  }) => SignUpState(
    email: email ?? this.email,
    password: password ?? this.password,
    confirm: confirm ?? this.confirm,
    loading: loading ?? this.loading,
    success: success,
    emailError: emailError != null ? emailError() : this.emailError,
    formError: formError != null ? formError() : this.formError,
  );

  @override
  List<Object?> get props => [
    email,
    password,
    confirm,
    loading,
    success,
    emailError,
    formError,
  ];
}
