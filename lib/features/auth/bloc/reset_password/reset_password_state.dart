part of 'reset_password_bloc.dart';

class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.password = '',
    this.confirm = '',
    this.loading = false,
    this.success = false,
    this.onboardingComplete = false,
    this.formError,
  });

  final String password;
  final String confirm;
  final bool loading;
  final bool success;
  final bool onboardingComplete;
  final String? formError;

  // The four rules shown in the design.
  bool get rulesMet =>
      AuthValidators.hasMinLength(password) &&
      AuthValidators.hasSymbol(password) &&
      AuthValidators.hasUppercase(password) &&
      AuthValidators.hasNumber(password);

  bool get canSubmit =>
      rulesMet && confirm.isNotEmpty && confirm == password && !loading;

  ResetPasswordState copyWith({
    String? password,
    String? confirm,
    bool? loading,
    bool? success,
    bool? onboardingComplete,
    String? Function()? formError,
  }) => ResetPasswordState(
    password: password ?? this.password,
    confirm: confirm ?? this.confirm,
    loading: loading ?? this.loading,
    success: success ?? this.success,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    formError: formError != null ? formError() : this.formError,
  );

  @override
  List<Object?> get props => [
    password,
    confirm,
    loading,
    success,
    onboardingComplete,
    formError,
  ];
}
