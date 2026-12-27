import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:travel_app/core/theme/app_assets.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';

class SearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? hintText;

  const SearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.hintText = "Search...",
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimens.searchBarMaxWidth,
        minHeight: AppDimens.searchBarHeight,
        maxHeight: AppDimens.searchBarHeight,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppDimens.searchBarRadius),
          boxShadow: const [
            BoxShadow(
              color: AppColors.searchBarShadow,
              offset: Offset(0, AppDimens.searchBarShadowOffsetY),
              blurRadius: AppDimens.searchBarShadowBlur,
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: AppTextStyles.input,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.searchHint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.searchBarRadius),
              borderSide: BorderSide.none,
            ),
            prefixIcon: SvgPicture.asset(
              AppAssets.search,
              width: AppDimens.searchBarIconSize,
              height: AppDimens.searchBarIconSize,
            ),
          ),
        ),
      ),
    );
  }
}
