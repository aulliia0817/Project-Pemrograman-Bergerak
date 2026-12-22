import 'package:flutter/material.dart';

/// Token warna dari Figma (collection "color/...").
class AppColors {
  AppColors._();

  // Brand
  static const brandDeep = Color(0xFF084F4A); // color/brand/deep
  static const brandPrimary = Color(0xFF0F766E); // color/brand/primary
  static const brandSubtle = Color(0xFFE8F5F1); // color/brand/subtle

  // Surface
  static const white = Color(0xFFFFFFFF); // color/surface/white
  static const surfaceMuted = Color(0xFFEDF1EF); // color/surface/muted

  // Text
  static const textPrimary = Color(0xFF172E2C); // color/text/primary
  static const textSecondary = Color(0xFF61716F); // color/text/secondary

  // Border
  static const border = Color(0xFFDCE5E2); // color/border/default

  // Supporting
  static const heroBody = Color(0xFFD9ECE6); // color/supporting/d9ece6
  static const heroCaption = Color(0xFFC9E1D9); // color/supporting/c9e1d9
  static const toggleOff = Color(0xFFA8B5B0); // color/supporting/a8b5b0
  static const black = Color(0xFF000000); // color/supporting/000000

  // Status
  static const successSurface = Color(0xFFEAF5EC);
  static const successText = Color(0xFF23724D);
  static const tripSurface = Color(0xFFE9F3F8);
  static const tripText = Color(0xFF2F6880);
  static const warningSurface = Color(0xFFFFF3D9);
  static const warningText = Color(0xFF8C5A10);
  static const dangerSurface = Color(0xFFFDECEA);
  static const dangerText = Color(0xFFB4232C);

  // Avatar
  static const avatarKamu = Color(0xFFDDEEE7);
  static const avatarRina = Color(0xFFF9E3D8);
  static const avatarDimas = Color(0xFFE0E9FA);
  static const avatarSari = Color(0xFFEEE3F5);

  /// Shadow kartu: 0 3 12 rgba(24,63,53,0.06)
  static const cardShadow = [
    BoxShadow(
      color: Color(0x0F183F35),
      offset: Offset(0, 3),
      blurRadius: 12,
    ),
  ];
}
