import 'package:flutter/material.dart';

class AppTheme {
  static const Color bg          = Color(0xFF0A0A0F);
  static const Color bgCard      = Color(0xFF13131A);
  static const Color bgSurface   = Color(0xFF1C1C26);
  static const Color accent      = Color(0xFF7C6FF7);
  static const Color accentAlt   = Color(0xFF4FC3F7);
  static const Color accentGreen = Color(0xFF1DB954);
  static const Color textPrimary    = Color(0xFFF1F1F5);
  static const Color textSecondary  = Color(0xFF8E8EA0);
  static const Color textMuted      = Color(0xFF4A4A5C);
  static const Color border         = Color(0xFF22222E);
  static const Color error          = Color(0xFFE24B4A);

  static const Color netflix  = Color(0xFFE50914);
  static const Color disney   = Color(0xFF113CCF);
  static const Color vidio    = Color(0xFF00B4FF);
  static const Color prime    = Color(0xFF00A8E1);

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      secondary: accentAlt,
      surface: bgCard,
      error: error,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      elevation: 0,
      iconTheme: IconThemeData(color: textPrimary),
      titleTextStyle: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: bgSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: error, width: 1),
      ),
      hintStyle: const TextStyle(color: textMuted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    cardTheme: CardThemeData(
      color: bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: border, width: 0.5),
      ),
    ),
    useMaterial3: true,
  );
}
