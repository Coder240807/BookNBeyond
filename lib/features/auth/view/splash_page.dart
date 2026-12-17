import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/features/auth/bloc/splash/splash_bloc.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  static const _logoSize = 90.0;
  static const _logoRadius = 26.0;
  static const _titleGap = 10.0; // estimated from the design

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SplashCubit(context.read<AuthRepository>())..check(),
    child: BlocListener<SplashCubit, String?>(
      listener: (context, route) {
        if (route != null) Navigator.pushReplacementNamed(context, route);
      },
      child: Scaffold(
        body: Center(
          // The logo is centred on the screen, like the design.
          // The title hangs below it, so it can't push the logo up.
          child: SizedBox.square(
            dimension: _logoSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(_logoRadius),
                  child: SvgPicture.asset(
                    AppAssets.logo,
                    width: _logoSize,
                    height: _logoSize,
                  ),
                ),
                Positioned(
                  top: _logoSize + _titleGap,
                  left: -100,
                  right: -100,
                  child: Text.rich(
                    TextSpan(
                      text: 'Book',
                      children: [
                        TextSpan(
                          text: 'N',
                          style: TextStyle(color: AppColors.brandAccent),
                        ),
                        TextSpan(text: 'Beyond'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.splashTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
