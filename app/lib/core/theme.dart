import 'package:flutter/material.dart';

// Palet resmi dari PPT (slide 8)
class AppColors {
  static const navy = Color(0xFF123C69);
  static const blue = Color(0xFF2878A8);
  static const teal = Color(0xFF55B9B0);
  static const pale = Color(0xFFEAF5F8);
  static const white = Color(0xFFFFFFFF);

  // Pendukung
  static const grey = Color(0xFF5B6F80);
  static const amber = Color(0xFFECB54C);
  static const tealSoft = Color(0xFFCDEBE8);
  static const shadow = Color(0x24123C69);

  static const paleWhite = pale; // nama lama
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal).copyWith(
    primary: AppColors.teal,
    onPrimary: Colors.white,
    secondary: AppColors.blue,
    surface: Colors.white,
  ),
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: AppColors.navy,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.navy,
    ),
  ),
  cardTheme: CardThemeData(
    color: AppColors.pale,
    elevation: 2,
    shadowColor: AppColors.shadow,
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.teal,
      foregroundColor: Colors.white,
      minimumSize: const Size(64, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.navy,
      minimumSize: const Size(64, 48),
      side: const BorderSide(color: AppColors.navy),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: AppColors.tealSoft,
  ),
  chipTheme: const ChipThemeData(
    selectedColor: AppColors.tealSoft,
    checkmarkColor: AppColors.navy,
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    filled: true,
    fillColor: Colors.white,
  ),
);
