import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

class MohtadonTheme {
  MohtadonTheme._();

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColorManager.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColorManager.primary,
          onPrimary: Colors.white,
          secondary: AppColorManager.primaryLight,
          onSecondary: Colors.white,
          surface: AppColorManager.lightCard,
          onSurface: AppColorManager.deepTealText,
          error: AppColorManager.error,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      primaryColor: AppColorManager.primary,
      scaffoldBackgroundColor: AppColorManager.lightBackground,
      cardColor: AppColorManager.lightCard,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColorManager.primary,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.white),
        actionsIconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: AppColorManager.lightCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColorManager.lightCard,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        indicatorColor: AppColorManager.primary.withOpacity(0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            color: isSelected
                ? AppColorManager.primary
                : AppColorManager.subtitleTealText,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? AppColorManager.primary
                : AppColorManager.subtitleTealText,
          );
        }),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColorManager.primary,
          foregroundColor: Colors.white,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColorManager.primary,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white70),
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(
        bodyColor: AppColorManager.deepTealText,
        displayColor: AppColorManager.deepTealText,
      ),
    );
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColorManager.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColorManager.primaryLight,
          onPrimary: Colors.black,
          secondary: AppColorManager.primary,
          onSecondary: Colors.white,
          surface: AppColorManager.darkCard,
          onSurface: AppColorManager.darkText,
          error: AppColorManager.error,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      primaryColor: AppColorManager.primary,
      scaffoldBackgroundColor: AppColorManager.darkBackground,
      cardColor: AppColorManager.darkCard,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColorManager.darkSurface,
        foregroundColor: AppColorManager.darkText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColorManager.darkText),
        actionsIconTheme: IconThemeData(color: AppColorManager.darkText),
      ),
      cardTheme: CardThemeData(
        color: AppColorManager.darkCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColorManager.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        indicatorColor: AppColorManager.primary.withOpacity(0.28),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            color: isSelected ? AppColorManager.primaryLight : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColorManager.primaryLight : Colors.white70,
          );
        }),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColorManager.primaryLight,
        unselectedLabelColor: Colors.white60,
        indicatorColor: AppColorManager.primaryLight,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColorManager.primary,
          foregroundColor: Colors.white,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColorManager.primaryLight,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(
        bodyColor: AppColorManager.darkText,
        displayColor: AppColorManager.darkText,
      ),
    );
  }
}
