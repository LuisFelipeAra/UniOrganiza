import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFE3F2FD);
  static const primary = Color(0xFF3B82C4);
  static const dark = Color(0xFF14325C);
  static const muted = Color(0xFF7A8CA5);
  static const danger = Color(0xFFD9534F);
  static const success = Color(0xFF2E8B57);
  static const warning = Color(0xFFE8963A);
}

OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      scaffoldBackgroundColor: AppColors.background,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: _border(const Color(0xFF9DB8D9)),
        enabledBorder: _border(const Color(0xFF9DB8D9)),
        focusedBorder: _border(AppColors.primary, 2),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 3,
        shadowColor: Colors.black26,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
