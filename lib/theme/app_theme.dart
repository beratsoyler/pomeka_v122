import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pomeka Apple-Inspired Premium Theme System
/// 
/// Design Philosophy: Clean, minimal, sophisticated.
/// Following Apple's Human Interface Guidelines.
class AppTheme {
  AppTheme._();

  // ============================================
  // COLOR TOKENS (Apple System Colors)
  // ============================================

  // Light Mode Colors
  static const _appleBlue = Color(0xFF007AFF);
  static const _appleGray = Color(0xFF8E8E93);
  static const _appleLightBg = Color(0xFFF2F2F7);
  static const _appleLightSurface = Color(0xFFFFFFFF);
  static const _appleLightLabel = Color(0xFF000000);
  static const _appleLightSecondaryLabel = Color(0xFF3C3C43);
  static const _appleLightSeparator = Color(0xFFC6C6C8);

  // Dark Mode Colors
  static const _appleDarkBlue = Color(0xFF0A84FF);
  static const _appleDarkBg = Color(0xFF000000);
  static const _appleDarkSurface = Color(0xFF1C1C1E);
  static const _appleDarkLabel = Color(0xFFFFFFFF);
  static const _appleDarkSecondaryLabel = Color(0xFFEBEBF5);
  static const _appleDarkSeparator = Color(0xFF38383A);

  // Semantic Colors
  static const success = Color(0xFF34C759);
  static const warning = Color(0xFFFF9500);
  static const error = Color(0xFFFF3B30);
  static const info = _appleBlue;

  // ============================================
  // SPACING & RADIUS TOKENS
  // ============================================

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 14;
  static const double radiusXl = 16;
  static const double radius2xl = 20;

  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;

  // ============================================
  // THEME GENERATORS
  // ============================================

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _appleLightBg,
      colorScheme: const ColorScheme.light(
        primary: _appleBlue,
        onPrimary: Colors.white,
        surface: _appleLightSurface,
        onSurface: _appleLightLabel,
        surfaceContainerHighest: Color(0xFFE5E5EA),
        outline: _appleLightSeparator,
        error: error,
      ),
      textTheme: _buildTextTheme(Brightness.light),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: _appleLightBg.withValues(alpha: 0.8),
        foregroundColor: _appleLightLabel,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: _appleLightLabel,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXl),
          side: const BorderSide(color: _appleLightSeparator, width: 0.5),
        ),
        color: _appleLightSurface,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _appleLightSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: _appleLightSeparator, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: _appleLightSeparator, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: _appleBlue, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: _appleLightSecondaryLabel.withValues(alpha: 0.6),
          fontSize: 15,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _appleBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _appleDarkBg,
      colorScheme: const ColorScheme.dark(
        primary: _appleDarkBlue,
        onPrimary: Colors.white,
        surface: _appleDarkSurface,
        onSurface: _appleDarkLabel,
        surfaceContainerHighest: Color(0xFF2C2C2E),
        outline: _appleDarkSeparator,
        error: error,
      ),
      textTheme: _buildTextTheme(Brightness.dark),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: _appleDarkBg.withValues(alpha: 0.8),
        foregroundColor: _appleDarkLabel,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: _appleDarkLabel,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXl),
          side: const BorderSide(color: _appleDarkSeparator, width: 0.5),
        ),
        color: _appleDarkSurface,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _appleDarkSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: _appleDarkSeparator, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: _appleDarkSeparator, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: _appleDarkBlue, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: _appleDarkSecondaryLabel.withValues(alpha: 0.6),
          fontSize: 15,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _appleDarkBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final color =
        brightness == Brightness.light ? _appleLightLabel : _appleDarkLabel;
    final secondaryColor = brightness == Brightness.light
        ? _appleLightSecondaryLabel
        : _appleDarkSecondaryLabel;

    return TextTheme(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.8,
      ),
      displayMedium: GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.6,
      ),
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.4,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.2,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: color,
        letterSpacing: -0.2,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: color,
        letterSpacing: -0.1,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        letterSpacing: 0.1,
      ),
    );
  }

  // Premium Shadows
  static List<BoxShadow> get appleShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 10,
      spreadRadius: 0,
      offset: const Offset(0, 4),
    ),
  ];
}
