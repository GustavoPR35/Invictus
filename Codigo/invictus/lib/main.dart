import 'package:flutter/material.dart';
import 'package:invictus/app/pages/home_page.dart';
import 'package:invictus/app/pages/login_page.dart';
import 'package:invictus/core/theme/app_theme.dart';
import 'package:invictus/presentation/managers/theme_manager.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeManager(),
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeManager>(
      builder: (context, themeManager, child) {
        return MaterialApp(
          title: "Invictus",
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeManager.themeMode,
          initialRoute: "/",
          routes: {
            '/': (context) => const HomePage(),
            '/login': (context) => const LoginPage(),
          },
        );
      },
    );
  }
}
