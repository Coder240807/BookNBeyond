import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle get title => GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );
  static TextStyle get subtitle =>
      GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary);
  static TextStyle get label =>
      GoogleFonts.inter(fontSize: 12, height: 16 / 12, color: AppColors.hint);
  static TextStyle get hint =>
      GoogleFonts.inter(fontSize: 14, height: 16 / 14, color: AppColors.hint);
  static TextStyle get input => GoogleFonts.inter(
    fontSize: 14,
    height: 16 / 14,
    color: AppColors.inputText,
  );
  static TextStyle get inputError =>
      GoogleFonts.inter(fontSize: 14, height: 16 / 14, color: AppColors.error);
  static TextStyle get error =>
      GoogleFonts.inter(fontSize: 12, color: AppColors.error);
  static TextStyle get button =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500);
}
