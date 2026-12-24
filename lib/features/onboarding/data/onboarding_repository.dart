import 'package:travel_app/core/storage/session_storage.dart';
import 'package:travel_app/core/storage/token_storage.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

import 'onboarding_api.dart';
import 'onboarding_models.dart';

class OnboardingRepository {
  OnboardingRepository([OnboardingApi? api]) : _api = api ?? OnboardingApi();
  final OnboardingApi _api;

  Future<AuthUser> completeTraveller(TravellerOnboardingRequest request) =>
      _save(_api.traveller(request));

  Future<AuthUser> completeVendor(VendorOnboardingRequest request) =>
      _save(_api.vendor(request));

  Future<AuthUser> _save(Future<AuthSession> request) async {
    final session = await request;
    await TokenStorage.save(session.tokens);
    await SessionStorage.saveUser(session.user);
    return session.user;
  }
}
