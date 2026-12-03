import 'package:material_ui/material_ui.dart';

/// Centralized Material 3 theme and design tokens for Product Explorer.
class AppTheme {
  AppTheme._();

  static const Color _seedColor = Color(0xFF1E40AF);
  static const Color surfaceBackground = Color(0xFFF8FAFC);
  static const Color imageBackground = Color(0xFFF1F5F9);
  static const Color cardBorderColor = Color(0xFFE2E8F0);
  static const Color shimmerBaseColor = Color(0xFFE2E8F0);
  static const Color shimmerHighlightColor = Color(0xFFF8FAFC);
  static const Color neutralPillBackground = Color(0xFFE2E8F0);
  static const Color neutralPillText = Color(0xFF334155);
  static const Color warningBannerBackground = Color(0xFFFEF3C7);
  static const Color warningBannerForeground = Color(0xFF92400E);
  static const Color ratingHighColor = Color(0xFF16A34A);
  static const Color ratingHighTextColor = Color(0xFF15803D);
  static const Color ratingMediumColor = Color(0xFFF59E0B);
  static const Color ratingMediumTextColor = Color(0xFF92400E);
  static const Color ratingLowColor = Color(0xFFDC2626);
  static const Color ratingLowTextColor = Color(0xFFB91C1C);
  static const Color discountBadgeColor = Color(0xFFDC2626);
  static const Color inStockColor = Color(0xFF16A34A);
  static const Color lowStockColor = Color(0xFFD97706);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: cardBorderColor),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: colorScheme.primaryContainer,
        side: const BorderSide(color: cardBorderColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );
  }
}
