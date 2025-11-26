import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';

class HomeAppBarTitle extends StatelessWidget {
  const HomeAppBarTitle({super.key});

  void _showDashboardSelector(BuildContext context, UserViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Selecione o Modo de Visualização",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text("Dashboard"),
                subtitle: const Text("Meus treinos e dietas"),
                selected:
                    viewModel.currentDashboardMode == DashboardMode.personal,
                trailing:
                    viewModel.currentDashboardMode == DashboardMode.personal
                    ? Icon(Icons.check, color: Theme.of(context).primaryColor)
                    : null,
                onTap: () {
                  viewModel.setDashboardMode(DashboardMode.personal);
                  Navigator.pop(ctx);
                },
              ),
              if (viewModel.canSwitchToProfessional)
                ListTile(
                  leading: const Icon(Icons.work),
                  title: const Text("Área Profissional"),
                  subtitle: const Text("Gerenciar alunos"),
                  selected:
                      viewModel.currentDashboardMode ==
                      DashboardMode.professional,
                  trailing:
                      viewModel.currentDashboardMode ==
                          DashboardMode.professional
                      ? Icon(Icons.check, color: Theme.of(context).primaryColor)
                      : null,
                  onTap: () {
                    viewModel.setDashboardMode(DashboardMode.professional);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final theme = Theme.of(context);
    final bool isPro = userViewModel.canSwitchToProfessional;

    String titleText =
        userViewModel.currentDashboardMode == DashboardMode.personal
        ? "Dashboard"
        : "Área Profissional";

    if (!isPro) {
      return Text(
        "Dashboard",
        style: theme.textTheme.titleLarge?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return GestureDetector(
      onTap: () => _showDashboardSelector(context, userViewModel),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              titleText,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.arrow_drop_down, color: theme.colorScheme.onPrimary),
        ],
      ),
    );
  }
}
