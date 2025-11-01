import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primaryLight,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryLight,
      secondary: Color(0xFF0B9FCB),
      surface: AppColors.backgroundLight,
      onPrimary: AppColors.onPrimaryLight,
      surfaceContainer: Color(0xFF0B9FCB),
      tertiary: AppColors.primaryLight,
      scrim: AppColors.backgroundLight, // Fontes no card principal do dashboard
      inversePrimary: AppColors.backgroundLight, // Fundo do anel de progresso
      onInverseSurface: Color.fromARGB(
        255,
        83,
        101,
        136,
      ), // progresso restante do anel
      tertiaryFixed:
          AppColors.primaryLight, // Fonte dentro do anel de progresso
      onTertiaryFixedVariant: Colors.white, // Fonte card principal da home page
      surfaceBright: Color(
        0xFF0B9FCB,
      ), // Topo do gradiente card principal da home page
      surfaceDim: Color(
        0xFF9BBBC8,
      ), // Base do gradiente card principal da home page
      surfaceTint:
          Colors.white, // Cor das iniciais dos dias da semana na home page
      surfaceContainerHigh:
          Colors.black, // Cor da fonte de saudação do usuário na home page
      surfaceContainerHighest:
          Colors.white, // Caixa com lista de alimentos na dietas page
      surfaceContainerLowest: Color(
        0xFFF3F4F6,
      ), // Borda da caixa com lista de alimentos na dietas page
    ),
    cardColor: Color.fromARGB(255, 176, 216, 209),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF0B9FCB),
        foregroundColor: Colors.black,
      ),
    ),
    unselectedWidgetColor: Color(0xAA095A7D),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color(0xFFE2E2E2),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: Colors.white,
      headerBackgroundColor: Color(0xFF0B9FCB),
      headerForegroundColor: AppColors.textLight,
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Color(0xFF0B9FCB); // Cor do círculo
        }
        return Colors.transparent; // Fundo dos outros dias
      }),
      todayBorder: BorderSide(color: Color(0xFF0B9FCB)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      surfaceContainer: Color(0xFF293347),
      tertiary: AppColors.backgroundLight,
      scrim: Color(0xFFB9F562), // Fontes no card principal do dashboard
      inversePrimary: Color.fromARGB(
        255,
        56,
        56,
        56,
      ), // Fundo do anel de progresso
      onInverseSurface: Color(0xFF717171), // progresso restante no anel
      tertiaryFixed:
          AppColors.onPrimaryDark, // Fonte dentro do anel de progresso
      onTertiaryFixedVariant: Colors.black, // Fonte card principal da home page
      surfaceBright: Color.fromRGBO(
        16,
        96,
        124,
        1,
      ), // Topo do gradiente card principal da home page
      surfaceDim: Color.fromRGBO(
        181,
        241,
        98,
        1,
      ), // Base do gradiente card principal da home page
      surfaceTint: Color(
        0xFFB5CC18,
      ), // Cor das iniciais dos dias da semana na home page
      surfaceContainerHigh: AppColors
          .onPrimaryDark, // Cor da fonte de saudação do usuário na home page
      surfaceContainerHighest: Color(
        0xFF293347,
      ), // Caixa com lista de alimentos na dietas page
      surfaceContainerLowest: Color(
        0xFF192746,
      ), // Borda da caixa com lista de alimentos na dietas page
    ),
    cardColor: Color.fromARGB(255, 83, 101, 136),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFFCCFF00),
        foregroundColor: Colors.black,
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.backgroundDark,
      headerBackgroundColor: Color(0xFFCCFF00),
      headerForegroundColor: Colors.black,
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Color(0xFFCCFF00); // Cor do círculo
        }
        return Colors.transparent; // Fundo dos outros dias
      }),
      todayBorder: BorderSide(color: Color(0xFFCCFF00)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    unselectedWidgetColor: Color(0xAAe8e8e8),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color(0xFF1F2738),
    ),
    textTheme: const TextTheme(bodyLarge: TextStyle(color: AppColors.textDark)),
  );
}
