import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/validators/validators.dart';

import '../../data/auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._repo) : super(const LoginState()) {
    on<EmailChanged>(
      (e, emit) =>
          emit(state.copyWith(email: e.email, status: LoginStatus.initial)),
    );
    on<PasswordChanged>(
      (e, emit) => emit(
        state.copyWith(password: e.password, status: LoginStatus.initial),
      ),
    );
    on<PasswordVisibilityToggled>(
      (e, emit) => emit(_keepErrors(obscure: !state.obscure)),
    );
    on<RememberMeToggled>(
      (e, emit) => emit(_keepErrors(remember: !state.remember)),
    );
    on<LoginSubmitted>(_onSubmitted);
  }

  final AuthRepository _repo;

  LoginState _keepErrors({bool? obscure, bool? remember}) => state.copyWith(
    obscure: obscure,
    remember: remember,
    emailError: state.emailError,
    passwordError: state.passwordError,
    formError: state.formError,
  );

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (!state.canSubmit) return;

    final email = state.email.trim();
    final emailError = AuthValidators.email(email);
    final passwordError = AuthValidators.password(state.password);

    if (emailError != null || passwordError != null) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          emailError: emailError,
          passwordError: passwordError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));
    try {
      await _repo.login(identifier: email, password: state.password);
      emit(state.copyWith(status: LoginStatus.success));
    } on ApiException catch (e) {
      emit(state.copyWith(status: LoginStatus.failure, formError: e.message));
    } catch (e, stack) {
      addError(e, stack);
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          formError: 'Something went wrong.',
        ),
      );
    }
  }
}
