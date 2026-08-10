import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central design tokens for CozyCare.
/// Keep every color/spacing/type decision here so the whole app
/// stays consistent as more screens get added.
class AppColors {
  static const blush = Color(0xFFF7D7D2);
  static const blushDeep = Color(0xFFE8B4AC);
  static const sage = Color(0xFFA8B58A);
  static const sageDeep = Color(0xFF7C8B5E);
  static const cream = Color(0xFFFFF9F6);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF404040);
  static const inkSoft = Color(0xFF8A8886);
  static const border = Color(0x14404040); // ink @ 8%
  static const errorRed = Color(0xFFB5645A);
}

class AppTextStyles {
  static TextStyle display({double size = 22, FontWeight weight = FontWeight.w600, Color? color}) =>
      GoogleFonts.fraunces(fontSize: size, fontWeight: weight, color: color ?? AppColors.ink);

  static TextStyle body({double size = 14, FontWeight weight = FontWeight.w600, Color? color}) =>
      GoogleFonts.nunito(fontSize: size, fontWeight: weight, color: color ?? AppColors.ink);

  static TextStyle caption({double size = 12, Color? color}) =>
      GoogleFonts.nunito(fontSize: size, fontWeight: FontWeight.w700, color: color ?? AppColors.inkSoft);
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.sageDeep,
        primary: AppColors.sageDeep,
        secondary: AppColors.blushDeep,
        surface: AppColors.white,
      ),
      fontFamily: GoogleFonts.nunito().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        elevation: 0,
        titleTextStyle: AppTextStyles.display(size: 20),
        iconTheme: const IconThemeData(color: AppColors.ink),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.sageDeep,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: AppTextStyles.body(size: 15, weight: FontWeight.w800, color: AppColors.white),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
