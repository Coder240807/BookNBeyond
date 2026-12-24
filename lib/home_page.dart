import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/app/app_routes.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';
import 'package:travel_app/home_cubit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);

    final navigator = Navigator.of(context);
    await context.read<AuthRepository>().logout();
    if (!mounted) return;

    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HomeCubit()..load(),
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              BlocBuilder<HomeCubit, String?>(
                builder: (context, greeting) => Text(
                  greeting ?? '',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title,
                ),
              ),
              const SizedBox(height: AppDimens.titleGap),
              Text(
                'You are logged in.',
                textAlign: TextAlign.center,
                style: AppTextStyles.subtitle,
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: _loggingOut ? null : _logout,
                child: _loggingOut
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
