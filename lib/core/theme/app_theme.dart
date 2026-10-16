import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized color palette for the Ufikile brand.
/// Ultra-modern dark minimalist aesthetic inspired by Nothing OS, Spotify, and Uber.
class AppColors {
  // Primary Palette
  static const Color pitchBlack = Color(0xFF000000);
  static const Color deepCharcoal = Color(0xFF121212);
  static const Color cardSurface = Color(0xFF1E1E1E);
  static const Color cardSurfaceLight = Color(0xFF2A2A2A);

  // Accents
  static const Color electricLime = Color(0xFFCCFF00);    // Primary Accent
  static const Color warmAmber = Color(0xFFF4A623);       // Caution Accent
  static const Color vividCrimson = Color(0xFFE74C3C);    // Emergency Accent

  // Neutrals
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A0A0);
  static const Color textMuted = Color(0xFF666666);
  static const Color borderOutline = Color(0xFF333333);
}

/// Main theme configuration for the Ufikile app.
/// Enforces dark mode throughout with high-contrast flat vector feel.
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.pitchBlack,
      primaryColor: AppColors.electricLime,

      colorScheme: const ColorScheme.dark(
        primary: AppColors.electricLime,
        secondary: AppColors.electricLime,
        surface: AppColors.deepCharcoal,
        error: AppColors.vividCrimson,
        onPrimary: AppColors.pitchBlack,
        onSecondary: AppColors.pitchBlack,
        onSurface: AppColors.textPrimary,
        onError: AppColors.textPrimary,
      ),

      // ───────── TYPOGRAPHY ─────────
      textTheme: TextTheme(
        displayLarge: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: -1.0,
        ),
        displayMedium: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.normal,
        ),
        bodyMedium: GoogleFonts.inter(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        labelLarge: GoogleFonts.inter(
          color: AppColors.pitchBlack,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),

      // ───────── CARD / SURFACE ─────────
      cardTheme: CardThemeData(
        color: AppColors.deepCharcoal,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderOutline, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // ───────── TEXT INPUT ─────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.deepCharcoal,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        hintStyle: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.borderOutline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.borderOutline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.electricLime, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.vividCrimson, width: 1.5),
        ),
      ),

      // ───────── ELEVATED BUTTON ─────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricLime,
          foregroundColor: AppColors.pitchBlack,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
      ),

      // ───────── APP BAR ─────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.pitchBlack,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),

      // ───────── BOTTOM NAV BAR ─────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.deepCharcoal,
        selectedItemColor: AppColors.electricLime,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      // ───────── DIVIDER ─────────
      dividerTheme: const DividerThemeData(
        color: AppColors.borderOutline,
        thickness: 1,
        space: 1,
      ),
    );
  }

  /// Helper for monospaced timer displays (Space Mono font).
  /// Used in countdown timers and shake-to-SOS UI.
  static TextStyle timerTextStyle({
    required double fontSize,
    Color color = AppColors.electricLime,
    FontWeight fontWeight = FontWeight.bold,
  }) {
    return GoogleFonts.spaceMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -1.0,
    );
  }
}
