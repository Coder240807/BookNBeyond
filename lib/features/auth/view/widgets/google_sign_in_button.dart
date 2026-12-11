import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/features/auth/bloc/google_auth_bloc.dart';
import 'package:travel_app/features/auth/view/home_page.dart';

import '../../../../core/theme/app_assets.dart';
import '../../data/auth_repository.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => GoogleAuthCubit(context.read<AuthRepository>()),
    child: BlocConsumer<GoogleAuthCubit, GoogleAuthState>(
      listener: (context, state) {
        switch (state) {
          case GoogleAuthSuccess():
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomePage()),
              (_) => false,
            );
          case GoogleAuthFailure(:final message):
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          default:
            break;
        }
      },
      builder: (context, state) => OutlinedButton(
        onPressed: state is GoogleAuthLoading
            ? null
            : () => context.read<GoogleAuthCubit>().signIn(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppAssets.google,
              width: AppDimens.googleIconSize,
              height: AppDimens.googleIconSize,
            ),
            const SizedBox(width: AppDimens.buttonIconGap),
            const Text('Continue with Google'),
          ],
        ),
      ),
    ),
  );
}
