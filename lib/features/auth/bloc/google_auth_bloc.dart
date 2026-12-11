import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';

import '../data/auth_repository.dart';

sealed class GoogleAuthState {}

final class GoogleAuthIdle extends GoogleAuthState {}

final class GoogleAuthLoading extends GoogleAuthState {}

final class GoogleAuthSuccess extends GoogleAuthState {
  GoogleAuthSuccess({required this.onboardingComplete});
  final bool onboardingComplete;
}

final class GoogleAuthFailure extends GoogleAuthState {
  GoogleAuthFailure(this.message);
  final String message;
}

class GoogleAuthCubit extends Cubit<GoogleAuthState> {
  GoogleAuthCubit(this._repo) : super(GoogleAuthIdle());
  final AuthRepository _repo;

  Future<void> signIn() async {
    if (state is GoogleAuthLoading) return;
    emit(GoogleAuthLoading());
    try {
      final onboardingComplete = await _repo.signInWithGoogle();
      emit(
        onboardingComplete == null
            ? GoogleAuthIdle()
            : GoogleAuthSuccess(onboardingComplete: onboardingComplete),
      );
    } on ApiException catch (e) {
      emit(GoogleAuthFailure(e.message));
    } catch (e, stack) {
      addError(e, stack);
      emit(GoogleAuthFailure('Google sign in failed.'));
    }
  }
}
