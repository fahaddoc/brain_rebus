import 'package:flutter/material.dart';

abstract final class AppTheme {
  // Vibrant game palette
  static const primary = Color(0xFF7C3AED);
  static const primaryLight = Color(0xFFA855F7);
  static const primaryDark = Color(0xFF5B21B6);

  static const pink = Color(0xFFFF6B9D);
  static const pinkHot = Color(0xFFFF4081);
  static const orange = Color(0xFFFF9F43);
  static const yellow = Color(0xFFFFD93D);
  static const yellowDark = Color(0xFFF4A100);
  static const cyan = Color(0xFF22D3EE);
  static const mint = Color(0xFF34D399);

  static const backgroundTop = Color(0xFF6C63FF);
  static const backgroundMid = Color(0xFF9B59FF);
  static const backgroundBottom = Color(0xFFFFE066);

  static const surface = Color(0xFFFFFFFF);
  static const surfaceGlass = Color(0xF2FFFFFF);

  static const textPrimary = Color(0xFF1E1B4B);
  static const textSecondary = Color(0xFF6366A0);
  static const textOnPrimary = Color(0xFFFFFFFF);

  static const success = Color(0xFF22C55E);
  static const error = Color(0xFFFF4757);

  static const easy = Color(0xFF34D399);
  static const medium = Color(0xFFFF9F43);
  static const hard = Color(0xFFFF4757);

  static const radiusSm = 12.0;
  static const radiusMd = 18.0;
  static const radiusLg = 24.0;
  static const radiusXl = 32.0;

  static const spacingXs = 8.0;
  static const spacingSm = 12.0;
  static const spacingMd = 16.0;
  static const spacingLg = 24.0;

  static const ctaShadow = BoxShadow(
    color: Color(0x99000000),
    blurRadius: 0,
    offset: Offset(0, 6),
  );

  static const cardShadow = BoxShadow(
    color: Color(0x40000000),
    blurRadius: 20,
    offset: Offset(0, 8),
  );

  static LinearGradient get skyGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [backgroundTop, backgroundMid, Color(0xFFB388FF), backgroundBottom],
        stops: [0.0, 0.35, 0.65, 1.0],
      );

  static LinearGradient get ctaGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF6B9D), Color(0xFFFF4081), Color(0xFFE91E8C)],
      );

  static LinearGradient get coinGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE566), Color(0xFFFFB800), Color(0xFFE89B00)],
      );

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: pink,
        surface: surface,
        error: error,
      ),
      scaffoldBackgroundColor: backgroundMid,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 42,
          fontWeight: FontWeight.w900,
          color: textOnPrimary,
          letterSpacing: -1,
          shadows: [
            Shadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
      ),
    );
  }
}
