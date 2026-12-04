import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// CarCare design system color tokens.
///
/// These are the single source of truth for color in the app — screens and
/// widgets should reference [AppColors] rather than hardcoding hex values.
class AppColors {
  AppColors._();

  // Core palette.
  static const Color background = Color(0xFF080B10);
  static const Color primaryBlue = Color(0xFF4DA3FF);
  static const Color primaryBlueDark = Color(0xFF2E7FD1);
  static const Color success = Color(0xFF48D597);
  static const Color warning = Color(0xFFFFB454);
  static const Color error = Color(0xFFFF6370);
  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFF929BAB);

  // Surface tones derived from the background, for cards, sheets, chips and
  // dividers sitting on top of it.
  static const Color black = Color(0xFF05070A);
  static const Color charcoal = Color(0xFF11151C);
  static const Color surface = Color(0xFF11151C);
  static const Color card = Color(0xFF141922);
  static const Color divider = Color(0xFF232A35);
}

/// [SystemUiOverlayStyle.light]/[.dark] only control the status bar; the
/// Android system navigation bar's icon color is a separate field that those
/// presets leave at a mismatched default, so we define our own here.
class AppSystemOverlay {
  AppSystemOverlay._();

  static const SystemUiOverlayStyle forLightScreens = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.card,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
  );

  static const SystemUiOverlayStyle forDarkScreens = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.black,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: Colors.transparent,
  );
}

class AppTheme {
  AppTheme._();

  /// The CarCare app theme. Dark by design — see the design-system spec.
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryBlue,
        primary: AppColors.primaryBlue,
        secondary: AppColors.primaryBlue,
        error: AppColors.error,
        surface: AppColors.card,
        brightness: Brightness.dark,
      ),
      fontFamily: 'Gilroy',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        centerTitle: false,
        systemOverlayStyle: AppSystemOverlay.forDarkScreens,
        titleTextStyle: TextStyle(
          fontFamily: 'Gilroy',
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Gilroy',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          elevation: 0,
        ),
      ),
      dividerColor: AppColors.divider,
    );
  }
}

class AppRadius {
  AppRadius._();
  static const double card = 20;
  static const double chip = 14;
  static const double button = 14;
}
