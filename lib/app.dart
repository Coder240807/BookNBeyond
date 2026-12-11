import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_theme.dart';
import 'package:travel_app/features/auth/view/signup_page.dart';

import 'core/network/dio_client.dart';

import 'features/auth/view/login_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    navigatorKey: navigatorKey,
    theme: AppTheme.light,
    home: const LoginPage(),
    routes: {
      '/login': (_) => const LoginPage(),
      '/signup': (_) => const SignUpPage(),
    },
  );
}
