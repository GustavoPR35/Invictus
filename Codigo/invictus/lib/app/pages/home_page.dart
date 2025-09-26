import 'package:flutter/material.dart';
import 'package:invictus/presentation/managers/theme_manager.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  @override
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Home"),
            Consumer<ThemeManager>(
              builder: (context, manager, child) {
                String temaAtual = manager.themeSelected();
                return ElevatedButton(
                  onPressed: () {
                    manager.toggleTheme();
                  },
                  child: Text("Tema: $temaAtual"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
