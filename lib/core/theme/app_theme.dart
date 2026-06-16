import 'package:flutter/material.dart';
import 'app_colors_light.dart';
import 'app_colors_dark.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData lightTheme({bool isArabic = false}) {
    final fontFamily = isArabic ? 'Tajawal' : 'Inter';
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
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: fontFamily,
      textTheme: _getTextTheme(AppColorsLight.textPrimary, AppColorsLight.textSecondary, fontFamily),
      cardColor: AppColorsLight.surface,
      cardTheme: CardThemeData(
        color: AppColorsLight.surface,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColorsLight.textPrimary),
        actionsIconTheme: const IconThemeData(color: AppColorsLight.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColorsLight.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: fontFamily,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColorsLight.surface,
        selectedItemColor: AppColorsLight.primary,
        unselectedItemColor: AppColorsLight.textSecondary,
        elevation: 8,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColorsLight.surface,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColorsLight.surface,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColorsLight.textPrimary),
      dividerTheme: const DividerThemeData(
        color: AppColorsLight.border,
        thickness: 1,
      ),
    );
  }

  static ThemeData darkTheme({bool isArabic = false}) {
    final fontFamily = isArabic ? 'Tajawal' : 'Inter';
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
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: fontFamily,
      textTheme: _getTextTheme(AppColorsDark.textPrimary, AppColorsDark.textSecondary, fontFamily),
      cardColor: AppColorsDark.surface,
      cardTheme: CardThemeData(
        color: AppColorsDark.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColorsDark.textPrimary),
        actionsIconTheme: const IconThemeData(color: AppColorsDark.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColorsDark.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: fontFamily,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColorsDark.textPrimary),
      dividerTheme: const DividerThemeData(
        color: AppColorsDark.border,
        thickness: 1,
      ),
    );
  }

  static TextTheme _getTextTheme(Color primaryText, Color secondaryText, String fontFamily) {
    return TextTheme(
      headlineLarge: AppTextStyles.h1.copyWith(color: primaryText, fontFamily: fontFamily),
      headlineMedium: AppTextStyles.h2.copyWith(color: primaryText, fontFamily: fontFamily),
      titleLarge: AppTextStyles.h3.copyWith(color: primaryText, fontFamily: fontFamily),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(color: primaryText, fontFamily: fontFamily),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(color: primaryText, fontFamily: fontFamily),
      bodySmall: AppTextStyles.bodySmall.copyWith(color: secondaryText, fontFamily: fontFamily),
    );
  }
}
