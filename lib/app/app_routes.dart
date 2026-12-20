import 'package:flutter/material.dart';
import 'package:travel_app/core/utils/token_claims.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const signup = '/signup';
  static const selectRole = '/select-role';
  static const travellerSetup = '/traveller-setup';
  static const vendorOnboarding = '/vendor-onboarding';
  static const home = '/home';
  static const onboardingCompleted = '/onboarding-completed';
  static const vendorTransportation = '/vendor-transportation';
  static const vendorAccommodation = '/vendor-accommodation';

  static String afterAuth({required bool onboardingComplete}) =>
      onboardingComplete ? home : selectRole;
}

extension AuthNavigation on BuildContext {
  void goAfterAuth({required bool onboardingComplete}) =>
      Navigator.pushNamedAndRemoveUntil(
        this,
        AppRoutes.afterAuth(onboardingComplete: onboardingComplete),
        (_) => false,
      );

  Future<void> goAfterLogin() async {
    final navigator = Navigator.of(this);
    final done = await TokenClaims.onboardingComplete();
    navigator.pushNamedAndRemoveUntil(
      AppRoutes.afterAuth(onboardingComplete: done),
      (_) => false,
    );
  }
}
