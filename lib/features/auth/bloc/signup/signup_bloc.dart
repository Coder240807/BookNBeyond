import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';
import 'package:travel_app/features/auth/validators/validators.dart';

import '../../data/auth_repository.dart';

part 'signup_event.dart';
part 'signup_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc(this._repo) : super(const SignUpState()) {
    on<SignUpEmailChanged>(
      (e, emit) => emit(state.copyWith(email: e.value, emailError: () => null)),
    );
    on<SignUpPasswordChanged>(
      (e, emit) => emit(state.copyWith(password: e.value)),
    );
    on<SignUpConfirmChanged>(
      (e, emit) => emit(state.copyWith(confirm: e.value)),
    );
    on<SignUpSubmitted>(_onSubmitted);
  }

  final AuthRepository _repo;

  Future<void> _onSubmitted(
    SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(loading: true, success: false, formError: () => null));
    try {
      await _repo.register(
        RegisterRequest(email: state.email.trim(), password: state.password),
      );
      emit(state.copyWith(loading: false, success: true));
    } on ApiException catch (e) {
      // 409 means the email is already registered.
      final isEmail = e.statusCode == 409;
      emit(
        state.copyWith(
          loading: false,
          emailError: () => isEmail ? 'Email already registered!' : null,
          formError: () => isEmail
              ? null
              : e.statusCode == 429
              ? 'Too many attempts. Please wait and try again.'
              : e.message,
        ),
      );
    } catch (e, stack) {
      addError(e, stack);
      emit(
        state.copyWith(
          loading: false,
          formError: () => 'Something went wrong.',
        ),
      );
    }
  }
}
