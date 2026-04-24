import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Brand Colours ───────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF); // Electric purple
  static const Color accent = Color(0xFF00D4FF); // Cyan
  static const Color success = Color(0xFF2ED573); // Mint
  static const Color error = Color(0xFFFF4757); // Coral
  static const Color warning = Color(0xFFFFBE00); // Amber

  // ─── Backgrounds ─────────────────────────────────────────
  static const Color bgDark = Color(0xFF0A0A0F);
  static const Color bgCard = Color(0xFF151522);
  static const Color bgSurface = Color(0xFF1E1E2E);

  // ─── Category Card Gradients ──────────────────────────────
  static const List<Color> chest = [Color(0xFFFF6B35), Color(0xFFFF8C00)];
  static const List<Color> back = [Color(0xFF2193B0), Color(0xFF6DD5FA)];
  static const List<Color> legs = [Color(0xFF11998E), Color(0xFF38EF7D)];
  static const List<Color> abs = [Color(0xFFEB3349), Color(0xFFF45C43)];
  static const List<Color> fullBody = [Color(0xFF8360C3), Color(0xFF2EBF91)];
  static const List<Color> beginner = [Color(0xFF1CB5E0), Color(0xFF000851)];
  static const List<Color> intermediate = [
    Color(0xFFF7971E),
    Color(0xFFFFD200)
  ];
  static const List<Color> advanced = [Color(0xFFB21F1F), Color(0xFFFF416C)];

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: bgCard,
        error: error,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: bgDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: bgCard,
        selectedItemColor: primary,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle:
              GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        labelStyle: const TextStyle(color: Colors.white54),
        hintStyle: const TextStyle(color: Colors.white30),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
