import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle get splashTitle =>
      GoogleFonts.itim(fontSize: 32, height: 38 / 32, color: AppColors.primary);

  static TextStyle get title => GoogleFonts.inter(
    fontSize: 24,
    height: 29 / 24,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
  static TextStyle get subtitle => GoogleFonts.inter(
    fontSize: 16,
    height: 19 / 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static TextStyle get signUpSubtitle => GoogleFonts.inter(
    fontSize: 14,
    height: 17 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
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
      GoogleFonts.inter(fontSize: 12, height: 16 / 12, color: AppColors.error);
  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16,
    height: 18 / 16,
    fontWeight: FontWeight.w500,
  );

  static TextStyle get verifyTitle => GoogleFonts.inter(
    fontSize: 24,
    height: 1,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
  static TextStyle get verifySubtitle => GoogleFonts.inter(
    fontSize: 14,
    height: 1,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static TextStyle get resend => GoogleFonts.inter(
    fontSize: 14,
    height: 1,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  static TextStyle get roleTitle => GoogleFonts.inter(
    fontSize: 16,
    height: 19 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
  static TextStyle get roleDescription => GoogleFonts.inter(
    fontSize: 12,
    height: 16 / 12,
    color: AppColors.textSecondary,
  );

  static TextStyle get fieldText => GoogleFonts.inter(
    fontSize: 14,
    height: 16 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.inputText,
  );
  static TextStyle get fieldTextError =>
      fieldText.copyWith(color: AppColors.error);

  static TextStyle get subtitleRegular => GoogleFonts.inter(
    fontSize: 16,
    height: 19 / 16,
    color: AppColors.textSecondary,
  );

  static TextStyle get searchHint => GoogleFonts.inter(
    fontSize: 16,
    height: 1,
    fontWeight: FontWeight.w400,
    color: AppColors.onPrimary,
  );

  static TextStyle get navLabel => GoogleFonts.inter(
    fontSize: 10,
    height: 1,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.normal,
    letterSpacing: 0,
  );
}
