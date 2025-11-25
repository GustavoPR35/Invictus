import 'package:flutter/material.dart';
import 'package:invictus/presentation/views/professional.dart';

class CadastroNutricionistaPage extends StatefulWidget {
  const CadastroNutricionistaPage({super.key});

  @override
  State<CadastroNutricionistaPage> createState() =>
      _CadastroNutricionistaPageState();
}

class _CadastroNutricionistaPageState extends State<CadastroNutricionistaPage> {
  final TextEditingController _crnController = TextEditingController();

  @override
  void dispose() {
    _crnController.dispose();
    super.dispose();
  }

  void _confirmar(BuildContext context) {
    // Aqui você pode salvar o CRN no backend / Firestore etc.
    // Depois navega para a página do profissional:
    Navigator.of(context).pushReplacement(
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
          'Cadastro Nutricionista',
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
            TextField(
              controller: _crnController,
              decoration: const InputDecoration(
                labelText: 'CRN',
                hintText: 'Informe seu CRN',
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_crnController.text.isNotEmpty) {
                    _confirmar(context);
                  }
                },
                child: const Text('Confirmar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
