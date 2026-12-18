import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SacredColors {
  SacredColors._();

  // Core Sacred Scroll palette
  static const Color warmIvory = Color(0xFFFAF7F2);
  static const Color softParchment = Color(0xFFF2ECE1);
  static const Color deepForestGreen = Color(0xFF1B4332);
  static const Color mutedGold = Color(0xFFB08D57);
  static const Color charcoalInk = Color(0xFF1F2421);
  static const Color mutedSlate = Color(0xFF5C645E);

  // Dark theme palette
  static const Color darkBackground = Color(0xFF121614);
  static const Color darkSurface = Color(0xFF1B211E);
  static const Color darkText = Color(0xFFF0EDE6);

  // Tradition-specific accents
  static const Color gitaAccent = Color(0xFF9E5A28); // Warm terracotta/saffron
  static const Color gurbaniAccent = Color(0xFF1D4E6B); // Deep serene blue
}

class SacredTheme {
  SacredTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: SacredColors.deepForestGreen,
      secondary: SacredColors.mutedGold,
      surface: SacredColors.warmIvory,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: SacredColors.charcoalInk,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SacredColors.warmIvory,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: SacredColors.warmIvory,
        foregroundColor: SacredColors.charcoalInk,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: SacredColors.mutedGold.withValues(alpha: 0.18)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SacredColors.warmIvory,
        indicatorColor: SacredColors.deepForestGreen.withValues(alpha: 0.12),
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: SacredColors.mutedGold,
      secondary: SacredColors.deepForestGreen,
      surface: SacredColors.darkSurface,
      onPrimary: SacredColors.darkBackground,
      onSecondary: Colors.white,
      onSurface: SacredColors.darkText,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SacredColors.darkBackground,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: SacredColors.darkBackground,
        foregroundColor: SacredColors.darkText,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: SacredColors.darkSurface,
        elevation: 0.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: SacredColors.mutedGold.withValues(alpha: 0.2)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SacredColors.darkSurface,
        indicatorColor: SacredColors.mutedGold.withValues(alpha: 0.18),
      ),
    );
  }
}
