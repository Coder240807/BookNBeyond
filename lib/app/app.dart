import 'package:flutter/material.dart';
import 'package:travel_app/app/app_routes.dart';

import 'package:travel_app/core/theme/app_theme.dart';
import 'package:travel_app/features/auth/view/home_page.dart';
import 'package:travel_app/features/auth/view/login_page.dart';
import 'package:travel_app/features/auth/view/signup_page.dart';
import 'package:travel_app/features/auth/view/splash_page.dart';
import 'package:travel_app/features/onboarding/view/onboarding_complete_page.dart';
import 'package:travel_app/features/onboarding/view/select_role_page.dart';
import 'package:travel_app/features/onboarding/view/traveller_page.dart';
import 'package:travel_app/features/onboarding/view/vendor_service_page.dart';
import 'package:travel_app/features/onboarding/view/widgets/vendor_pages.dart';

import '../core/network/dio_client.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    navigatorKey: navigatorKey,
    theme: AppTheme.light,
    home: const SplashPage(),
    routes: {
      AppRoutes.login: (_) => const LoginPage(),
      AppRoutes.signup: (_) => const SignUpPage(),
      AppRoutes.selectRole: (_) => const SelectRolePage(),
      AppRoutes.travellerSetup: (_) => const TravellerSetupPage(),
      AppRoutes.vendorOnboarding: (_) => const VendorServicePage(),
      AppRoutes.vendorTransportation: (_) => const TransportationPage(),
      AppRoutes.vendorAccommodation: (_) => const AccommodationPage(),
      AppRoutes.vendorAgency: (_) => const AgencyPage(),
      AppRoutes.onboardingCompleted: (context) => OnboardingCompletedPage(
        onDone: () =>
            Navigator.of(context)
                .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
      ),
      AppRoutes.home: (_) => const HomePage(),
    },
  );
}
