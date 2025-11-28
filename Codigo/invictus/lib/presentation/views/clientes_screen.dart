import 'package:flutter/material.dart';
import 'package:invictus/core/models/service_contract_model.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:invictus/presentation/views/client_workout_editor.dart';
import 'package:invictus/presentation/views/client_diet_editor.dart';
import 'package:provider/provider.dart';

class ClientesPage extends StatefulWidget {
  const ClientesPage({super.key});

  @override
  State<ClientesPage> createState() => _ClientesPageState();
}

class _ClientesPageState extends State<ClientesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<MarketplaceViewModel>();
      final userId = viewModel.currentUserId;
      print('ClientesPage: userId = $userId');
      if (userId != null) {
        viewModel.loadMyClients(userId);
      } else {
        print('ClientesPage: ERRO - userId é null!');
      }
    });
  }

  String _getSpecialtyLabel(String specialty) {
    switch (specialty) {
      case 'personal':
        return 'Personal Trainer';
      case 'nutritionist':
        return 'Nutricionista';
      case 'both':
        return 'Personal + Nutricionista';
      default:
        return specialty;
    }
  }

  void _showCreateWorkoutDialog(ServiceContractModel contract) {
    final nameController = TextEditingController();
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Criar treino para ${contract.clientName}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nome do treino',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.fitness_center),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: Consumer<MarketplaceViewModel>(
                  builder: (context, viewModel, child) {
                    return FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: viewModel.isLoading
                          ? null
                          : () async {
                              if (nameController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Informe o nome do treino'),
                                  ),
                                );
                                return;
                              }

                              final workout = await viewModel
                                  .createWorkoutForClient(
                                    clientId: contract.clientId,
                                    professionalId: viewModel.currentUserId!,
                                    workoutName: nameController.text.trim(),
                                  );

                              if (!context.mounted) return;
                              Navigator.of(sheetContext).pop();

                              if (workout != null) {
                                // Navegar para a tela de edição de treino
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ClientWorkoutEditorPage(
                                          workout: workout,
                                          clientName: contract.clientName,
                                          professionalId:
                                              viewModel.currentUserId!,
                                        ),
                                    settings: const RouteSettings(
                                      name: 'client_workout_editor',
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      viewModel.errorMessage ??
                                          'Erro ao criar treino',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                      child: viewModel.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Criar treino',
                              style: TextStyle(
                                color: theme.colorScheme.surface,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCreateDietDialog(ServiceContractModel contract) {
    final nameController = TextEditingController();
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Criar dieta para ${contract.clientName}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nome da dieta',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.restaurant_menu),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: Consumer<MarketplaceViewModel>(
                  builder: (context, viewModel, child) {
                    return FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: viewModel.isLoading
                          ? null
                          : () async {
                              if (nameController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Informe o nome da dieta'),
                                  ),
                                );
                                return;
                              }

                              final diet = await viewModel.createDietForClient(
                                clientId: contract.clientId,
                                professionalId: viewModel.currentUserId!,
                                dietName: nameController.text.trim(),
                              );

                              if (!context.mounted) return;
                              Navigator.of(sheetContext).pop();

                              if (diet != null) {
                                // Navegar para a tela de edição de dieta
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ClientDietEditorPage(
                                      diet: diet,
                                      clientName: contract.clientName,
                                      professionalId: viewModel.currentUserId!,
                                    ),
                                    settings: const RouteSettings(
                                      name: 'client_diet_editor',
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      viewModel.errorMessage ??
                                          'Erro ao criar dieta',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                      child: viewModel.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Criar dieta',
                              style: TextStyle(
                                color: theme.colorScheme.surface,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = colorScheme.surfaceContainerHighest;
    final cardBorderColor = colorScheme.surfaceContainerLowest;
    final textColor = colorScheme.onSurface;
    final accentColor = colorScheme.primary;
    final green = colorScheme.secondary;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Meus clientes'),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: textColor,
      ),
      body: Consumer<MarketplaceViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.myClients.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64,
                    color: textColor.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Você ainda não tem clientes',
                    style: TextStyle(
                      color: textColor.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Quando alguém contratar seus\nserviços, aparecerá aqui!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor.withOpacity(0.4),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () {
              final userId = viewModel.currentUserId;
              if (userId != null) {
                return viewModel.loadMyClients(userId);
              }
              return Future.value();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              itemCount: viewModel.myClients.length,
              itemBuilder: (context, index) {
                final contract = viewModel.myClients[index];
                final canCreateWorkout =
                    contract.specialty == 'personal' ||
                    contract.specialty == 'both';
                final canCreateDiet =
                    contract.specialty == 'nutritionist' ||
                    contract.specialty == 'both';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: cardBorderColor),
                      ),
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundImage: contract.clientPhoto.isNotEmpty
                                    ? NetworkImage(contract.clientPhoto)
                                    : null,
                                child: contract.clientPhoto.isEmpty
                                    ? Icon(Icons.person, color: accentColor)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      contract.clientName,
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      contract.adTitle,
                                      style: TextStyle(
                                        color: accentColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: green.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _getSpecialtyLabel(contract.specialty),
                                  style: TextStyle(
                                    color: green,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'R\$ ${contract.priceAgreed.toStringAsFixed(2)}/sessão',
                                style: TextStyle(
                                  color: textColor.withOpacity(0.6),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (canCreateWorkout)
                                SizedBox(
                                  height: 32,
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _showCreateWorkoutDialog(contract),
                                    icon: const Icon(
                                      Icons.fitness_center,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Criar treino',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: accentColor),
                                      foregroundColor: accentColor,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                  ),
                                ),
                              if (canCreateWorkout && canCreateDiet)
                                const SizedBox(width: 8),
                              if (canCreateDiet)
                                SizedBox(
                                  height: 32,
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _showCreateDietDialog(contract),
                                    icon: const Icon(
                                      Icons.restaurant_menu,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Criar dieta',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: accentColor,
                                      foregroundColor: cardBorderColor,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
