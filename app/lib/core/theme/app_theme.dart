import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Theme Palette (Dark Mode Premium)
  static const Color backgroundColor = Color(0xFF0F172A); // Slate 900 deep background
  static const Color surfaceColor = Color(0xFF1E293B); // Slate 800 cards
  static const Color primaryColor = Color(0xFF06B6D4); // Cyan 500 accents
  static const Color secondaryColor = Color(0xFF3B82F6); // Blue 500 accents
  static const Color accentColor = Color(0xFF10B981); // Emerald 500 normal
  static const Color alertColor = Color(0xFFEF4444); // Red 500 hazard
  static const Color textPrimary = Color(0xFFF8FAFC); // Slate 50 text
  static const Color textSecondary = Color(0xFF94A3B8); // Slate 400 text

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryColor,
      cardTheme: const CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.outfit(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.outfit(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: GoogleFonts.outfit(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.normal,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 14,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
      ),
    );
  }
}
