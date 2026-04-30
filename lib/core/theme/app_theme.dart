import 'package:flutter/material.dart';
import 'app_colors_light.dart';
import 'app_colors_dark.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColorsLight.primary,
        surface: AppColorsLight.surface,
        onSurface: AppColorsLight.textPrimary,
        onSurfaceVariant: AppColorsLight.textSecondary,
        outline: AppColorsLight.border,
        error: AppColorsLight.error,
      ),
      scaffoldBackgroundColor: AppColorsLight.background,
      fontFamily: 'Inter',
      textTheme: _getTextTheme(AppColorsLight.textPrimary, AppColorsLight.textSecondary),
      // Other theme components like cardTheme, appBarTheme etc can be added here
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColorsDark.primary,
        surface: AppColorsDark.surface,
        onSurface: AppColorsDark.textPrimary,
        onSurfaceVariant: AppColorsDark.textSecondary,
        outline: AppColorsDark.border,
        error: AppColorsDark.error,
      ),
      scaffoldBackgroundColor: AppColorsDark.background,
      fontFamily: 'Inter',
      textTheme: _getTextTheme(AppColorsDark.textPrimary, AppColorsDark.textSecondary),
    );
  }

  static TextTheme _getTextTheme(Color primaryText, Color secondaryText) {
    return TextTheme(
      headlineLarge: AppTextStyles.h1.copyWith(color: primaryText),
      headlineMedium: AppTextStyles.h2.copyWith(color: primaryText),
      titleLarge: AppTextStyles.h3.copyWith(color: primaryText),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(color: primaryText),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(color: primaryText),
      bodySmall: AppTextStyles.bodySmall.copyWith(color: secondaryText),
    );
  }
}
