import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color background = Color(0xFFF8FAFC);
  static const Color accent = Color(0xFF10B981); // Emerald
  static const Color primary = Color(0xFF2563EB); // Vibrant Blue
  static const Color secondary = Color(0xFF7C3AED); // Soft Purple for gradients
  static const Color textBody = Color(0xFF475569);
  static const Color textHeading = Color(0xFF0F172A);
  static const Color separator = Color(0xFFF1F5F9);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);

  static LinearGradient primaryGradient = const LinearGradient(
    colors: [primary, Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    primaryColor: primary,
    colorScheme: const ColorScheme.light(
      primary: primary,
      secondary: accent,
      surface: Colors.white,
    ),
    dividerTheme: const DividerThemeData(
      color: separator,
      thickness: 1,
    ),
    textTheme: GoogleFonts.outfitTextTheme().copyWith(
      headlineLarge: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: textHeading),
      headlineMedium: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w600, color: textHeading),
      titleLarge: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: textHeading),
      bodyLarge: GoogleFonts.outfit(fontSize: 16, color: textBody),
      bodyMedium: GoogleFonts.outfit(fontSize: 14, color: textBody),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: textHeading),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        shadowColor: primary.withOpacity(0.3),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 1),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
  );
}
