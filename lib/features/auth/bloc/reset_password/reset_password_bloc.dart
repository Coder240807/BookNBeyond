import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/validators/validators.dart';

import '../../data/auth_repository.dart';

part 'reset_password_event.dart';
part 'reset_password_state.dart';

class ResetPasswordBloc extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  ResetPasswordBloc({required this.resetToken, required this._repo})
    : super(const ResetPasswordState()) {
    on<ResetPasswordChanged>(
      (e, emit) => emit(state.copyWith(password: e.value)),
    );
    on<ResetConfirmChanged>(
      (e, emit) => emit(state.copyWith(confirm: e.value)),
    );
    on<ResetPasswordSubmitted>(_onSubmitted);
  }

  final String resetToken;
  final AuthRepository _repo;

  Future<void> _onSubmitted(
    ResetPasswordSubmitted event,
    Emitter<ResetPasswordState> emit,
  ) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(loading: true, success: false, formError: () => null));
    try {
      final onboardingComplete = await _repo.resetPassword(
        resetToken: resetToken,
        newPassword: state.password,
      );
      emit(
        state.copyWith(
          loading: false,
          success: true,
          onboardingComplete: onboardingComplete,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          loading: false,
          formError: () => e.statusCode == 429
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
