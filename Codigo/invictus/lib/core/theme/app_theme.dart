import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primaryLight,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryLight,
      secondary: Color(0xFFB9F562),
      surface: AppColors.backgroundLight,
      onPrimary: AppColors.onPrimaryLight,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFFB9F562),
        foregroundColor: Colors.black,
      ),
    ),
    unselectedWidgetColor: Color(0xAA095A7D),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color(0xFFE2E2E2),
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
      secondary: Color(0xFFCCFF00),
      onPrimary: AppColors.onPrimaryDark,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFFCCFF00),
        foregroundColor: Colors.black,
      ),
    ),
    unselectedWidgetColor: Color(0xAAe8e8e8),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color(0xFF1F2738),
    ),
    textTheme: const TextTheme(bodyLarge: TextStyle(color: AppColors.textDark)),
  );
}
