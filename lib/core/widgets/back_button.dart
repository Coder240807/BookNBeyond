import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.primary,
    borderRadius: BorderRadius.circular(AppDimens.backButtonRadius),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onPressed ?? () => Navigator.maybePop(context),
      child: const SizedBox.square(
        dimension: AppDimens.backButtonSize,
        child: Icon(
          Icons.arrow_back,
          size: 20,
          color: AppColors.onPrimary,
          semanticLabel: 'Back',
        ),
      ),
    ),
  );
}
