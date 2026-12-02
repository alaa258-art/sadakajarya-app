import 'package:flutter/material.dart';

class AppColors {
  static const green = Color(0xFF1B7F5A);
  static const greenDark = Color(0xFF4CA37F);
  static const gold = Color(0xFFC58A2E);
  static const paper = Color(0xFFF7F5F0);
  static const ink = Color(0xFF1F2421);
  static const inkDark = Color(0xFF12161A);
  static const cardDark = Color(0xFF1A2026);
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green,
        brightness: brightness,
        primary: isDark ? AppColors.greenDark : AppColors.green,
        secondary: AppColors.gold,
      ),
      scaffoldBackgroundColor: isDark ? AppColors.inkDark : AppColors.paper,
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? AppColors.cardDark : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? const Color(0xFF2A333B) : const Color(0xFFE7E3DA),
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(elevation: 0, centerTitle: false),
    );
  }
}
