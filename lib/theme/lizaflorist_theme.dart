import 'package:flutter/material.dart';

class LizaFloristTheme {
  /* ================= COLORS ================= */

  static const Color primary = Color(0xFFFFE08A);     // soft yellow
  static const Color secondary = Color(0xFF8D6E63);   // brown
  static const Color background = Color(0xFFFFFBF2);  // cream

  static const Color textPrimary = Color(0xFF4E342E);
  static const Color textSecondary = Color(0xFF7B5E57);

  static const Color success = Color(0xFF689F38);
  static const Color danger = Color(0xFFD32F2F);

  /* ================= TEXT STYLES ================= */

  static const TextStyle heading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static const TextStyle subHeading = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: textSecondary,
  );

  /* ================= THEME DATA ================= */

  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: background,
    primaryColor: primary,

    appBarTheme: const AppBarTheme(
      backgroundColor: secondary,
      foregroundColor: Colors.white,
      elevation: 1,
      centerTitle: true,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: textPrimary,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: secondary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: secondary),
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: secondary, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  );
}
