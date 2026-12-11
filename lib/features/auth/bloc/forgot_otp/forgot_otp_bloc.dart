import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';

import 'forgot_otp_event.dart';
import 'forgot_otp_state.dart';

class ForgotOtpBloc extends Bloc<ForgotOtpEvent, ForgotOtpState> {
  ForgotOtpBloc({required this.email, required this._repository})
    : super(const ForgotOtpState()) {
    on<ForgotOtpChanged>(
      (e, emit) =>
          emit(state.copyWith(otp: e.otp, status: ForgotOtpStatus.initial)),
    );
    on<ForgotOtpSubmitted>(_onSubmitted);
    on<ForgotOtpResendPressed>(_onResend);
  }

  final String email;
  final AuthRepository _repository;

  Future<void> _onSubmitted(
    ForgotOtpSubmitted event,
    Emitter<ForgotOtpState> emit,
  ) async {
    if (!state.isComplete || state.isSubmitting) return;

    emit(state.copyWith(status: ForgotOtpStatus.submitting));
    try {
      final token = await _repository.verifyResetOtp(
        email: email,
        otp: state.otp,
      );
      emit(state.copyWith(status: ForgotOtpStatus.success, resetToken: token));
    } on ApiException catch (e) {
      final wrongCode = const [400, 401, 422].contains(e.statusCode);
      emit(
        state.copyWith(
          status: ForgotOtpStatus.failure,
          errorMessage: wrongCode ? 'Invalid OTP! Verify again.' : e.message,
        ),
      );
    } catch (e, stack) {
      addError(e, stack);
      emit(
        state.copyWith(
          status: ForgotOtpStatus.failure,
          errorMessage: 'Something went wrong. Try again.',
        ),
      );
    }
  }

  Future<void> _onResend(
    ForgotOtpResendPressed event,
    Emitter<ForgotOtpState> emit,
  ) async {
    try {
      await _repository.sendResetOtp(email);
      emit(
        state.copyWith(
          otp: '',
          status: ForgotOtpStatus.initial,
          resendCount: state.resendCount + 1,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: ForgotOtpStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e, stack) {
      addError(e, stack);
      emit(
        state.copyWith(
          status: ForgotOtpStatus.failure,
          errorMessage: 'Could not resend OTP. Try again.',
        ),
      );
    }
  }
}
