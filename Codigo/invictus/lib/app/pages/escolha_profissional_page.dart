import 'package:flutter/material.dart';
import 'package:invictus/presentation/views/register_nutritionist.dart';
import 'package:invictus/presentation/views/register_trainer.dart';
import 'package:invictus/presentation/views/professional.dart';

class EscolhaProfissionalPage extends StatelessWidget {
  const EscolhaProfissionalPage({super.key});

  void _irParaCadastroNutricionista(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CadastroNutricionistaPage(),
      ),
    );
  }

  void _irParaCadastroPersonal(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CadastroPersonalPage(),
      ),
    );
  }

  void _irParaSouProfissional(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SouProfissionalPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dividerColor = theme.dividerColor.withValues(alpha: 0.3);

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
          children: [
            // Botão: Cadastro de Nutricionista
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _irParaCadastroNutricionista(context),
                child: const Text('Cadastro de Nutricionista'),
              ),
            ),
            const SizedBox(height: 16),
            // Botão: Cadastro de Personal Trainer
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _irParaCadastroPersonal(context),
                child: const Text('Cadastro de Personal Trainer'),
              ),
            ),
            const SizedBox(height: 16),
            // Botão: Já sou profissional
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _irParaSouProfissional(context),
                child: const Text('Já sou profissional'),
              ),
            ),
            
          ],
        ),
      ),
    );
  }
}
