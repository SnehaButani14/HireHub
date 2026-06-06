import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary      = Color(0xFF1A1F36);
  static const Color accent       = Color(0xFF4F6EF7);
  static const Color accentLight  = Color(0xFFEEF1FF);
  static const Color surface      = Color(0xFFFFFFFF);
  static const Color background   = Color(0xFFF5F6FA);
  static const Color textPrimary  = Color(0xFF1A1F36);
  static const Color textSecondary= Color(0xFF6B7280);
  static const Color borderColor  = Color(0xFFE5E7EB);
  static const Color heartActive  = Color(0xFFEF4444);
  static const Color heartInactive= Color(0xFFD1D5DB);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: accent,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: borderColor,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderColor, width: 1),
        ),
      ),
    );
  }
}