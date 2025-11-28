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
  static final ThemeData lightHighContrast = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white, // Branco Puro

    colorScheme: const ColorScheme.highContrastLight(
      // Usamos seu azul mais escuro para máximo contraste no branco
      primary: Color(0xFF0a1d47),
      onPrimary: Colors.white,

      secondary: Color(
        0xFF0a1d47,
      ), // Reduzimos cores secundárias para focar na leitura
      onSecondary: Colors.white,

      surface: Colors.white,
      onSurface: Colors.black, // Preto puro para texto
      // Cores de contêineres e bordas
      surfaceContainer: Colors.white,
      outline: Colors.black, // Cor para bordas
      // Ajuste das suas cores semânticas para HC
      surfaceBright: Color(
        0xFF0a1d47,
      ), // Topo do gradiente (agora sólido ou forte)
      surfaceDim: Color(0xFF000000), // Base do gradiente
      surfaceTint: Colors.black, // Letras do calendário
      surfaceContainerHigh: Colors.black,
      surfaceContainerHighest: Colors.white, // Fundo da lista
      surfaceContainerLowest: Colors.black, // Borda da lista
    ),

    // Card com Borda Preta Grossa
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0, // Sem sombra
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black, width: 3), // Borda Grossa
      ),
    ),

    // Botão com Borda e Texto Grande
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0a1d47), // Azul Escuro
        foregroundColor: Colors.white,
        elevation: 0,
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
      ),
    ),

    // Ícones Pretos
    iconTheme: const IconThemeData(color: Colors.black, size: 26),

    // Bottom Bar com contraste
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFF0a1d47),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: Colors.white);
        }
        return const IconThemeData(color: Colors.black);
      }),
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      bodyMedium: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(color: Colors.black, fontWeight: FontWeight.w900),
    ),
  );

  // ----------------------------------------------------
  // 4. Dark Alto Contraste (High Contrast)
  // ----------------------------------------------------
  static final ThemeData darkHighContrast = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.black, // Preto Puro

    colorScheme: const ColorScheme.highContrastDark(
      // Usamos seu Verde Neon, pois ele brilha muito no preto (ótimo contraste)
      primary: Color(0xFFCCFF00),
      onPrimary: Colors.black,

      secondary: Color(0xFFCCFF00),
      onSecondary: Colors.black,

      surface: Colors.black,
      onSurface: Colors.white, // Branco puro para texto

      surfaceContainer: Colors.black,
      outline: Colors.white, // Borda Branca
      // Mapeando suas cores customizadas
      scrim: Color(0xFFCCFF00), // Fontes de destaque
      inversePrimary: Colors.black,
      onInverseSurface: Colors.white,
      tertiaryFixed: Color(0xFFCCFF00),
      onTertiaryFixedVariant: Colors.black,

      // Gradientes simplificados para Preto/Verde
      surfaceBright: Color(0xFFCCFF00),
      surfaceDim: Colors.black,

      surfaceTint: Color(0xFFCCFF00),
      surfaceContainerHigh: Color(0xFFCCFF00),
      surfaceContainerHighest: Colors.black,
      surfaceContainerLowest: Colors.white, // Borda Branca
    ),

    // Card Preto com Borda Branca Grossa
    cardTheme: CardThemeData(
      color: Colors.black,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Color(0xFFCCFF00),
          width: 3,
        ), // Borda Neon
      ),
    ),

    // Botão Neon com Texto Preto
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFCCFF00),
        foregroundColor: Colors.black,
        elevation: 0,
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Colors.white, width: 2),
        ),
      ),
    ),

    // Ícones Amarelos/Neon
    iconTheme: const IconThemeData(color: Color(0xFFCCFF00), size: 26),

    // Bottom Bar
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.black,
      indicatorColor: const Color(0xFFCCFF00),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: Colors.black);
        }
        return const IconThemeData(color: Colors.white);
      }),
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      bodyMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(
        color: Color(0xFFCCFF00),
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}
