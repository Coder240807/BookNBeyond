import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/features/auth/bloc/splash/splash_bloc.dart';

import 'package:travel_app/features/auth/data/auth_repository.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SplashCubit(context.read<AuthRepository>())..check(),
    child: BlocListener<SplashCubit, String?>(
      listener: (context, route) {
        if (route != null) {
          Navigator.pushReplacementNamed(context, route);
        }
      },
      child: const Scaffold(body: Center(child: CircularProgressIndicator())),
    ),
  );
}
