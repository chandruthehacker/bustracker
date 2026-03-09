import 'package:flutter/material.dart';

class AppTheme {
  // ─── Brand Color Palette ──────────────────────────────────────────────────
  // Deep electric indigo + vibrant amber accent — premium transit feel
  static const Color primaryIndigo   = Color(0xFF4F46E5); // Deep electric indigo
  static const Color accentAmber     = Color(0xFFFFC107); // Vibrant amber
  static const Color darkBackground  = Color(0xFF0A0E1A); // Deep navy-black
  static const Color darkSurface     = Color(0xFF151A2E); // Card surface
  static const Color darkCard        = Color(0xFF1E2540); // Elevated card
  static const Color successGreen    = Color(0xFF00E676); // Arriving soon
  static const Color warningOrange   = Color(0xFFFF6D00); // Delayed
  static const Color errorRed        = Color(0xFFFF1744); // Error

  // ─── Light Theme ─────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryIndigo,
        brightness: Brightness.light,
        primary: primaryIndigo,
        secondary: accentAmber,
        surface: const Color(0xFFF5F5FF),
        error: errorRed,
      ),
      scaffoldBackgroundColor: const Color(0xFFF0F2FF),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: primaryIndigo,
      ),
      sliderTheme: const SliderThemeData(
        thumbColor: primaryIndigo,
        activeTrackColor: primaryIndigo,
        inactiveTrackColor: Color(0xFFBDBFF8),
        overlayColor: Color(0x294F46E5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryIndigo,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primaryIndigo),
      ),
    );
  }

  // ─── Dark Theme ──────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryIndigo,
        brightness: Brightness.dark,
        primary: const Color(0xFF818CF8), // Lighter indigo for dark mode
        secondary: accentAmber,
        surface: darkSurface,
        error: errorRed,
      ),
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),

      sliderTheme: const SliderThemeData(
        thumbColor: Color(0xFF818CF8),
        activeTrackColor: Color(0xFF818CF8),
        inactiveTrackColor: Color(0xFF2A3050),
        overlayColor: Color(0x29818CF8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF818CF8),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: const Color(0xFF818CF8)),
      ),
    );
  }
}
