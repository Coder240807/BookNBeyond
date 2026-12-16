import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_dimension.dart';

import 'app_colors.dart';

abstract final class AppDecorations {
  static BoxDecoration field() => BoxDecoration(
    color: AppColors.field,
    borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
  );

  static BoxDecoration roleCard({required bool selected}) => BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
    border: Border.all(
      color: selected ? AppColors.primary : Colors.transparent,
    ),
    boxShadow: const [
      BoxShadow(color: Color(0x0D000000), blurRadius: 35, offset: Offset(0, 4)),
    ],
  );
}
