import 'package:flutter/material.dart';

class SouProfissionalPage extends StatelessWidget {
  const SouProfissionalPage({super.key});

  // No futuro, isso virá do UserViewModel ou similar.
  bool get _isNutricionista => true; // mock
  bool get _isPersonal => true;      // mock

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dividerColor = theme.dividerColor.withOpacity(0.3);

    final List<Widget> buttons = [];

    if (_isNutricionista) {
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              // Navegar para página de criar dieta
            },
            child: const Text('Criar Dieta'),
          ),
        ),
      );
    }

    if (_isPersonal) {
      if (buttons.isNotEmpty) {
        buttons.add(const SizedBox(height: 16));
      }
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              // Navegar para página de criar treino
            },
            child: const Text('Criar Treino'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Área do Profissional',
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: dividerColor, width: 0.5)),
        ),
        child: const BottomAppBar(
          elevation: 0,
          color: Colors.transparent,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                '© 2025 Todos os direitos reservados',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: buttons,
        ),
      ),
    );
  }
}
