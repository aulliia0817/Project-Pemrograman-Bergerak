import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Gaya teks "SplitMate/<size>/<weight>" dari Figma. Font: Inter.
/// Line-height 1.45 untuk teks paragraf, `normal` (null) untuk label pendek.
class AppText {
  AppText._();

  static TextStyle _inter(
    double size,
    FontWeight weight, {
    Color color = AppColors.textPrimary,
    double? height = 1.45,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  static const _r = FontWeight.w400;
  static const _m = FontWeight.w500;
  static const _sb = FontWeight.w600;
  static const _b = FontWeight.w700;

  static TextStyle regular(double size, {Color color = AppColors.textPrimary}) =>
      _inter(size, _r, color: color);
  static TextStyle medium(double size, {Color color = AppColors.textPrimary}) =>
      _inter(size, _m, color: color);
  static TextStyle semiBold(double size, {Color color = AppColors.textPrimary}) =>
      _inter(size, _sb, color: color);
  static TextStyle bold(double size, {Color color = AppColors.textPrimary}) =>
      _inter(size, _b, color: color);

  /// Label tanpa line-height (badge, tombol, tab, inisial avatar).
  static TextStyle label(double size, FontWeight weight,
          {Color color = AppColors.textPrimary}) =>
      _inter(size, weight, color: color, height: null);

  // Gaya yang sering dipakai
  static TextStyle get heroTitle => bold(32, color: AppColors.white); // 32/Bold
  static TextStyle get pageTitle => bold(28); // 28/Bold
  static TextStyle get screenTitle => bold(20); // 20/Bold (back header)
  static TextStyle get sectionTitle => bold(16); // 16/Bold
  static TextStyle get body => regular(13, color: AppColors.textSecondary);
  static TextStyle get caption => regular(12, color: AppColors.textSecondary);
  static TextStyle get button => label(14, _sb, color: AppColors.white);
}
