import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/app/app_routes.dart';

import 'package:travel_app/core/utils/token_claims.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';

class SplashCubit extends Cubit<String?> {
  SplashCubit(this._repo) : super(null);
  final AuthRepository _repo;

  static const _minimumDuration = Duration(milliseconds: 1500);

  Future<void> check() async {
    final minimum = Future<void>.delayed(_minimumDuration);
    var route = AppRoutes.login;

    try {
      if (await _repo.restoreSession()) {
        route = AppRoutes.afterAuth(
          onboardingComplete: await TokenClaims.onboardingComplete(),
        );
      }
    } catch (_) {}

    await minimum;
    if (!isClosed) emit(route);
  }
}
