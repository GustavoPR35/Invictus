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
      onPrimary: AppColors.textLight,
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
      onPrimary: Color(0xFFCCFF00),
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
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.textDark),
      displayLarge: TextStyle(
        // Para o header "Entrar"
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      titleLarge: TextStyle(
        // Para "Bem vindo de volta!"
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
      titleSmall: TextStyle(
        // Para "Entre na sua conta."
        fontSize: 13,
      ),
      labelLarge: TextStyle(
        // Texto dos botões, ex: "Entrar", "Cadastre-se"
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      bodySmall: TextStyle(
        // Texto menor, ex: footer copyright
        fontSize: 12,
      ),
    ),
  );
}
