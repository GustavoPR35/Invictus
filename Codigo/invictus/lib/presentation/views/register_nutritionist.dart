import 'package:flutter/material.dart';
import 'package:invictus/core/enums/user_role.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';

class CadastroNutricionistaPage extends StatefulWidget {
  const CadastroNutricionistaPage({super.key});

  @override
  State<CadastroNutricionistaPage> createState() =>
      _CadastroNutricionistaPageState();
}

class _CadastroNutricionistaPageState extends State<CadastroNutricionistaPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _crnController = TextEditingController();
  bool _aceitouTermos = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _crnController.dispose();
    super.dispose();
  }

  Future<void> _salvarCadastro() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_aceitouTermos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Você precisa aceitar os termos de responsabilidade.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      // se eh personal, vira ALL (3), se nao, vira NUTRICIONISTA (1).
      UserRole novoRole = userViewModel.user?.isPersonalTrainer == true
          ? UserRole.all
          : UserRole.nutritionist;

      await userViewModel.updateProfessionalData(
        role: novoRole,
        registroProfissional: _crnController.text,
        tipoRegistro: 'CRN',
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastro de Nutricionista realizado com sucesso!'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Validação Profissional",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Para atuar como Nutricionista, é necessário informar seu registro no CRN.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _crnController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Número do CRN',
                  hintText: 'Ex: 12345/SP',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'O número do CRN é obrigatório';
                  }
                  if (value.length < 5) {
                    return 'Número de registro inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withAlpha(77)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CheckboxListTile(
                  value: _aceitouTermos,
                  onChanged: (bool? value) {
                    setState(() {
                      _aceitouTermos = value ?? false;
                    });
                  },
                  title: const Text(
                    "Declaro que sou um profissional habilitado e possuo registro ativo no Conselho Regional de Nutrição.",
                    style: TextStyle(fontSize: 13),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _salvarCadastro,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Confirmar e Continuar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
