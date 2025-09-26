import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primaryLight,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryLight,
      surface: AppColors.backgroundLight,
      onPrimary: AppColors.textLight,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryLight,
        foregroundColor: Colors.white,
      ),
    ),
    unselectedWidgetColor: Color(0xAA303030),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color(0xFFF4EDE4),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.textLight),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryDark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryDark,
      surface: AppColors.backgroundDark,
      onPrimary: AppColors.textDark,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.black,
      ),
    ),
    unselectedWidgetColor: Color(0xAAe8e8e8),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color(0xFF057BC1),
    ),
    textTheme: const TextTheme(bodyLarge: TextStyle(color: AppColors.textDark)),
  );
}
