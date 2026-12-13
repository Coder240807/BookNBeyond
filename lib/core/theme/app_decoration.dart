import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_dimension.dart';

import 'app_colors.dart';

abstract final class AppDecorations {
  static BoxDecoration field() => BoxDecoration(
    color: AppColors.field,
    borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
  );
}
