import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color pitchBlack = Color(0xFF000000);
  static const Color deepCharcoal = Color(0xFF121212);
  static const Color electricLime = Color(0xFFCCFF00);
  static const Color warmAmber = Color(0xFFF4A623);
  static const Color vividCrimson = Color(0xFFE74C3C);
  static const Color mediumGrey = Color(0xFF888888);
  static const Color lightGrey = Color(0xFFE0E0E0);

  static TextStyle get timerTextStyle => GoogleFonts.spaceMono(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      );

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: pitchBlack,
      primaryColor: electricLime,
      colorScheme: const ColorScheme.dark(
        primary: electricLime,
        secondary: electricLime,
        surface: deepCharcoal,
        onSurface: Colors.white,
        error: vividCrimson,
      ),
      cardTheme: const CardThemeData(
        color: deepCharcoal,
        elevation: 0,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    );
  }
}
