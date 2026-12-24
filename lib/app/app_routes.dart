import 'package:flutter/material.dart';
import 'package:travel_app/core/utils/after_auth.dart';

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
  static const vendorAgency = '/vendor-agency';
}

extension AuthNavigation on BuildContext {
  Future<void> goAfterLogin() async {
    final route = await resolveAfterAuthRoute();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(this, route, (_) => false);
  }
}
