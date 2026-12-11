import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';

import 'otp_event.dart';
import 'otp_state.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  OtpBloc({required this.email, required AuthRepository repository})
    : _repository = repository,
      super(const OtpState()) {
    on<OtpChanged>(_onChanged);
    on<OtpSubmitted>(_onSubmitted);
    on<OtpResendPressed>(_onResend);
  }

  final String email;
  final AuthRepository _repository;

  void _onChanged(OtpChanged event, Emitter<OtpState> emit) {
    emit(state.copyWith(otp: event.otp, status: OtpStatus.initial));
  }

  Future<void> _onSubmitted(OtpSubmitted event, Emitter<OtpState> emit) async {
    if (!state.isComplete || state.isSubmitting) return;

    emit(state.copyWith(status: OtpStatus.submitting));
    try {
      final onboardingComplete = await _repository.verifyOtp(
        email: email,
        otp: state.otp,
      );
      emit(
        state.copyWith(
          status: OtpStatus.success,
          onboardingComplete: onboardingComplete,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: 'Invalid OTP! Verify again.',
        ),
      );
    }
  }

  Future<void> _onResend(OtpResendPressed event, Emitter<OtpState> emit) async {
    try {
      await _repository.resendOtp(email);
      emit(
        state.copyWith(
          otp: '',
          status: OtpStatus.initial,
          resendCount: state.resendCount + 1,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: 'Could not resend OTP. Try again.',
        ),
      );
    }
  }
}
