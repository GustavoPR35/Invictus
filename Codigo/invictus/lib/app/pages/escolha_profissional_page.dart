import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/register_nutritionist.dart';
import 'package:invictus/presentation/views/register_trainer.dart';
import 'package:provider/provider.dart';

class EscolhaProfissionalPage extends StatelessWidget {
  const EscolhaProfissionalPage({super.key});

  void _navegarParaCadastro(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  void _iniciarCadastroAmbos(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CadastroPersonalPage(
          onSuccess: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CadastroNutricionistaPage(),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.user;
    final isPersonal = user?.isPersonalTrainer ?? false;
    final isNutri = user?.isNutritionist ?? false;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dividerColor = theme.dividerColor.withValues(alpha: 0.3);

    return Scaffold(
      appBar: AppBar(title: const Text('Área do Profissional')),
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Escolha sua modalidade",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _ProfessionalCard(
              title: "Personal Trainer",
              icon: Icons.fitness_center,
              color: Colors.orange,
              isActive: isPersonal,
              onTap: () {
                if (isPersonal) {
                  _mostrarDialogoEncerrar(context, "Personal Trainer");
                } else {
                  _navegarParaCadastro(context, const CadastroPersonalPage());
                }
              },
            ),
            const SizedBox(height: 16),
            _ProfessionalCard(
              title: "Nutricionista",
              icon: Icons.restaurant_menu,
              color: Colors.green,
              isActive: isNutri,
              onTap: () {
                if (isNutri) {
                  _mostrarDialogoEncerrar(context, "Nutricionista");
                } else {
                  _navegarParaCadastro(
                    context,
                    const CadastroNutricionistaPage(),
                  );
                }
              },
            ),
            const SizedBox(height: 16),
            if (!isPersonal && !isNutri)
              _ProfessionalCard(
                title: "Quero ser Ambos",
                subtitle: "Personal Trainer + Nutricionista",
                icon: Icons.star,
                color: Colors.purple,
                isActive: false,
                onTap: () => _iniciarCadastroAmbos(context),
              ),
          ],
        ),
      ),
    );
  }

  void _mostrarDialogoEncerrar(BuildContext context, String tipo) {
    String remove = tipo == "Personal Trainer" ? "personal" : "nutri";
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Encerrar conta de $tipo?"),
        backgroundColor: Theme.of(context).colorScheme.surface,
        content: const Text(
          "Você perderá acesso às funcionalidades exclusivas e seus dados profissionais serão removidos.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await Provider.of<UserViewModel>(
                  context,
                  listen: false,
                ).removeProfessionalRole(tipoProfissional: remove);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Vínculo de $tipo encerrado com sucesso.'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Erro ao encerrar vínculo. Tente novamente.',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text("Encerrar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Widget Auxiliar para o Card Bonito
class _ProfessionalCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final bool isActive; // Define se mostra "Cadastrar" ou "Gerenciar/Encerrar"
  final VoidCallback onTap;

  const _ProfessionalCard({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      isActive
                          ? "Toque para encerrar vínculo"
                          : "Toque para se cadastrar",
                      style: TextStyle(
                        color: isActive ? Colors.red : Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isActive ? Icons.settings : Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
