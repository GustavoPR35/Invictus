import 'package:flutter/material.dart';
import 'package:invictus/app_providers.dart';
import 'package:invictus/auth_wrapper.dart';
import 'package:invictus/core/theme/app_theme.dart';
import 'package:invictus/presentation/managers/theme_manager.dart';
import 'package:invictus/restart_widget.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('pt_BR', null);
  await dotenv.load(fileName: ".env");

  runApp(
    RestartWidget(child:
      MultiProvider(
        providers: [...servicesProviders, ...viewModelsProviders],
        child: const App(),
      )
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
          debugShowCheckedModeBanner: false,
          title: "Invictus",
          themeMode: themeManager.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const AuthWrapper(),
        );
      },
    );
  }
}
