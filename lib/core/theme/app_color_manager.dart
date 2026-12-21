import 'package:flutter/material.dart';

/// Centralized Mohtadon color tokens aligned with `assets/png/logo.png`
/// and the original Android `res/values/colors.xml`.
class AppColorManager {
  AppColorManager._();

  // Core Brand Teal (exact logo & Android main_color)
  static const Color primary = Color(0xFF148BA1);
  static const Color primaryDark = Color(0xFF0E6B7D);
  static const Color primaryLight = Color(0xFF2EC4B6);
  static const Color primarySoft = Color(0xFFEBF3F3);

  // Light Mode Surfaces & Text
  static const Color lightBackground = Color(0xFFF6F8F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color deepTealText = Color(0xFF1E433D);
  static const Color subtitleTealText = Color(0x991E433D);

  // Dark Mode Surfaces (harmonized with logo teal)
  static const Color darkBackground = Color(0xFF0E181B);
  static const Color darkSurface = Color(0xFF152428);
  static const Color darkCard = Color(0xFF1A2C31);
  static const Color darkText = Color(0xFFF0F6F7);

  // Feature Accent Colors (from Android colors.xml)
  static const Color moshafAccent = Color(0xFF2EC4B6);
  static const Color azkarAccent = Color(0xFF148BA1);
  static const Color duaaAccent = Color(0xFFE68A3E);
  static const Color hadithAccent = Color(0xFF39A978);
  static const Color tafseerAccent = Color(0xFF2B8CBE);
  static const Color accentOrange = Color(0xFFFF7700);

  // Semantic Colors
  static const Color success = Color(0xFF1E9E5A);
  static const Color error = Color(0xFFFD5A5A);
  static const Color mushafLightPaper = Color(0xFFFDF8EE);
  static const Color mushafDarkPaper = Color(0xFF131D20);
}
