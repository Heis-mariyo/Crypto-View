import 'dart:ui';
import 'package:material_ui/material_ui.dart';

/// Midnight Blue design system tokens and ThemeData for Crypto-View.
class AppColors {
  AppColors._();

  // Core palette
  static const Color background = Color(0xFF0B1220);
  static const Color surface = Color(0xFF151E2F);
  static const Color surfaceElevated = Color(0xFF1B263B);
  static const Color surfaceSubtle = Color(0xFF101828);

  // Text
  static const Color textPrimary = Color(0xFFE6EDF7);
  static const Color textSecondary = Color(0xFF8E9BB0);
  static const Color textMuted = Color(0xFF5C6B82);

  // Accents & Semantic
  static const Color accent = Color(0xFF4C8DFF);
  static const Color accentSoft = Color(0x264C8DFF);
  static const Color positive = Color(0xFF22C55E);
  static const Color positiveSoft = Color(0x2122C55E);
  static const Color negative = Color(0xFFF87171);
  static const Color negativeSoft = Color(0x21F87171);

  // Borders & Dividers
  static const Color border = Color(0x14E6EDF7); // ~8% Soft White
  static const Color borderStrong = Color(0x24E6EDF7); // ~14% Soft White
  static const Color borderAccent = Color(0x734C8DFF); // ~45% Electric Blue
  static const Color divider = Color(0x12E6EDF7);
}

class AppTypography {
  AppTypography._();

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static const TextStyle displayPrice = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    height: 1.15,
    fontFeatures: tabular,
  );

  static const TextStyle headline = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.25,
  );

  static const TextStyle cardTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  static const TextStyle priceMedium = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontFeatures: tabular,
  );

  static const TextStyle priceLarge = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    fontFeatures: tabular,
  );

  static const TextStyle body = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  static const TextStyle micro = TextStyle(
    color: AppColors.textMuted,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    height: 1.2,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.accent,
      onPrimary: AppColors.textPrimary,
      secondary: AppColors.accent,
      onSecondary: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.negative,
      onError: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      cardColor: AppColors.surface,
      dividerColor: AppColors.divider,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: AppTypography.body,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: const TextTheme(
        headlineMedium: AppTypography.headline,
        titleLarge: AppTypography.sectionTitle,
        titleMedium: AppTypography.cardTitle,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
      ),
    );
  }
}
