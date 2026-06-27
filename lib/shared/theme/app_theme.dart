import 'package:flutter/material.dart';

abstract final class AppColors {
  static const orange = Color(0xFFF4D80A);
  static const darkOrange = Color(0xFFF1A208);
  static const mint = Color(0xFF20C997);
  static const darkBackground = Color(0xFF1F1F1F);
  static const darkCard = Color(0xFF2F2F2F);
  static const darkNav = Color(0xFF151515);
  static const lightBackground = Color(0xFFF5F5F5);
  static const textDark = Color(0xFF2F2F2F);
}

abstract final class AppTheme {
  static ThemeData light(String language) => _theme(Brightness.light, language);
  static ThemeData dark(String language) => _theme(Brightness.dark, language);

  static ThemeData _theme(Brightness brightness, String language) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      brightness: brightness,
      primary: AppColors.darkOrange,
      secondary: AppColors.mint,
      surface: dark ? AppColors.darkCard : Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      fontFamily: language == 'ar' ? 'NotoSansArabic' : 'RobotoLocal',
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? AppColors.darkNav : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: dark ? const Color(0xFF515151) : const Color(0xFFE2E2E2),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF252525) : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: AppColors.textDark,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
