import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- ENDÜSTRİYEL AYDINLIK: ANA TEMA RENKLERİ ---
  static const Color primaryBlack = Color(0xFF0F172A);
  static const Color neonGreen = Color(0xFFCCFF00);
  static const Color offWhite = Color(0xFFF8FAFC);
  static const Color slateGrey = Color(0xFF64748B);
  static const Color borderGrey = Color(0xFFE2E8F0);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: neonGreen,
      brightness: Brightness.light,
      primary: primaryBlack,
      secondary: neonGreen,
      surface: Colors.white,
      onPrimary: neonGreen,
      onSurface: primaryBlack,
      error: Colors.redAccent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: offWhite,
      colorScheme: colorScheme,

      // --- TİPOGRAFİ MÜHRÜ --- ✅
      textTheme: GoogleFonts.interTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
              fontWeight: FontWeight.w900,
              color: primaryBlack,
              letterSpacing: -1),
          headlineMedium: TextStyle(
              fontWeight: FontWeight.w800,
              color: primaryBlack,
              letterSpacing: -0.5),
          bodyLarge: TextStyle(
              fontSize: 16, color: primaryBlack, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(
              fontSize: 14, color: slateGrey, fontWeight: FontWeight.w500),
          labelSmall: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: slateGrey),
        ),
      ),

      // --- GLOBAL APPBAR STANDARTI --- ✅
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryBlack, size: 20),
        titleTextStyle: TextStyle(
          color: primaryBlack,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 3,
        ),
      ),

      // --- OPERATÖR PANELİ BUTONLARI --- ✅
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlack,
          foregroundColor: neonGreen,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBlack,
          side: const BorderSide(color: primaryBlack, width: 2),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),

      // --- ENDÜSTRİYEL GİRDİ ALANLARI (INPUTS) --- ✅
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(20),
        hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
        labelStyle: const TextStyle(
            color: slateGrey, fontSize: 12, fontWeight: FontWeight.w700),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderGrey, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryBlack, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),

      // --- HATA GİDERİLDİ: CARDTHEME -> CARDTHEMEDATA --- ✅
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderGrey, width: 1),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: borderGrey,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
