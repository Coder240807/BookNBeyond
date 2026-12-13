import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/app/app_routes.dart';

import 'package:travel_app/features/auth/data/auth_repository.dart';

/// State is the route to open: null while checking.
class SplashCubit extends Cubit<String?> {
  SplashCubit(this._repo) : super(null);
  final AuthRepository _repo;

  Future<void> check() async {
    try {
      // Refreshes the tokens, and clears them if the session is dead.
      if (await _repo.restoreSession()) return emit(AppRoutes.home);
    } catch (_) {
      // No connection or server error: fall through to login.
    }
    emit(AppRoutes.login);
  }
}
