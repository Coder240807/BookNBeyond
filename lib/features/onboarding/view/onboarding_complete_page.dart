import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/success_animation.dart';

class OnboardingCompletedPage extends StatelessWidget {
  const OnboardingCompletedPage({
    super.key,
    required this.onDone,
    this.title = 'Congratulations!',
    this.subtitle = 'Your account has been successfully created',
    this.buttonLabel = 'Done',
    this.onAnimationComplete,
  });

  final VoidCallback onDone;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback? onAnimationComplete;

  @override
  Widget build(BuildContext context) => OnboardingCompletedView(
    onDone: onDone,
    title: title,
    subtitle: subtitle,
    buttonLabel: buttonLabel,
    onAnimationComplete: onAnimationComplete,
  );
}

class OnboardingCompletedView extends StatelessWidget {
  const OnboardingCompletedView({
    super.key,
    required this.onDone,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    this.onAnimationComplete,
  });

  final VoidCallback onDone;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback? onAnimationComplete;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.pagePadding,
            vertical: AppDimens.minVerticalPadding,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 345),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(title: title, subtitle: subtitle),
                const SizedBox(height: 30),
                Center(
                  child: SuccessTickAnimation(
                    width: 247.7544403076172,
                    height: 256.53253173828125,
                    onComplete: onAnimationComplete,
                  ),
                ),
                const SizedBox(height: 30),
                FilledButton(onPressed: onDone, child: Text(buttonLabel)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SvgPicture.asset(
        AppAssets.logo,
        width: AppDimens.logoSize,
        height: AppDimens.logoSize,
      ),
      const SizedBox(height: AppDimens.logoGap),
      Text(
        title,
        textAlign: TextAlign.center,
        style: AppTextStyles.title.copyWith(height: 1.0),
      ),
      const SizedBox(height: AppDimens.titleGap),
      Text(
        subtitle,
        textAlign: TextAlign.center,
        style: AppTextStyles.subtitle.copyWith(height: 1.0),
      ),
    ],
  );
}
