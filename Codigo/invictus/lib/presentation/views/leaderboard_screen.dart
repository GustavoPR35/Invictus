import 'package:flutter/material.dart';
import 'package:invictus/core/models/leaderboard_entry.dart';
import 'package:invictus/presentation/viewmodels/leaderboard_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/widgets/leaderboard/leaderboard_podium.dart';
import 'package:invictus/presentation/widgets/leaderboard/leaderboard_tile.dart';
import 'package:provider/provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLeaderboard();
    });
  }

  void _initializeLeaderboard() {
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    final leaderboardViewModel = Provider.of<LeaderboardViewModel>(
      context,
      listen: false,
    );

    if (userViewModel.user != null) {
      leaderboardViewModel.initialize(userViewModel.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆'),
            const SizedBox(width: 8),
            const Text('Leaderboard'),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Consumer<LeaderboardViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: colorScheme.error),
                  const SizedBox(height: 16),
                  Text(
                    viewModel.error!,
                    style: TextStyle(color: colorScheme.error),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: viewModel.refresh,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: CustomScrollView(
              slivers: [
                // Seletor de período
                SliverToBoxAdapter(
                  child: _buildPeriodSelector(context, viewModel),
                ),

                // Pódio (Top 3)
                SliverToBoxAdapter(
                  child: LeaderboardPodium(topThree: viewModel.topThree),
                ),

                // Divisor
                if (viewModel.entries.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(
                        color: colorScheme.onSurface.withOpacity(0.2),
                      ),
                    ),
                  ),

                // Lista completa (do 1º ao último)
                if (viewModel.entries.isNotEmpty)
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final entry = viewModel.entries[index];
                      return LeaderboardTile(
                        entry: entry,
                        position: index + 1, // Posição começa em 1
                      );
                    }, childCount: viewModel.entries.length),
                  ),

                // Espaço no final
                const SliverToBoxAdapter(child: SizedBox(height: 32)),

                // Mensagem se não houver amigos
                if (viewModel.entries.length <= 1)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 64,
                            color: colorScheme.onSurface.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Adicione amigos para competir!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.5),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'O leaderboard mostra o ranking entre você e seus amigos.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.4),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector(
    BuildContext context,
    LeaderboardViewModel viewModel,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Cores para modo escuro
    final selectedBgDark = const Color(0xFFCCFF00); // Verde limão
    final selectedTextDark = Colors.black;
    final unselectedBgDark = const Color(0xFF293347);
    final unselectedTextDark = Colors.white;

    // Cores para modo claro
    final selectedBgLight = const Color(0xFF0B9FCB); // Azul
    final selectedTextLight = Colors.white;
    final unselectedBgLight = const Color(0xFFE0E0E0);
    final unselectedTextLight = const Color(0xFF0a1d47);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: LeaderboardPeriod.values.map((period) {
          final isSelected = viewModel.selectedPeriod == period;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(period.label),
              selected: isSelected,
              onSelected: (_) => viewModel.changePeriod(period),
              selectedColor: isDarkMode ? selectedBgDark : selectedBgLight,
              backgroundColor: isDarkMode
                  ? unselectedBgDark
                  : unselectedBgLight,
              labelStyle: TextStyle(
                color: isSelected
                    ? (isDarkMode ? selectedTextDark : selectedTextLight)
                    : (isDarkMode ? unselectedTextDark : unselectedTextLight),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected
                    ? Colors.transparent
                    : (isDarkMode
                          ? const Color(0xFF3D4A5C)
                          : const Color(0xFFBDBDBD)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Cores adaptadas
    final bgColor = isDarkMode ? const Color(0xFF293347) : Colors.white;
    final titleColor = isDarkMode ? Colors.white : const Color(0xFF0a1d47);
    final textColor = isDarkMode ? Colors.white : const Color(0xFF0a1d47);
    final subtextColor = isDarkMode
        ? Colors.white70
        : const Color(0xFF0a1d47).withOpacity(0.7);
    final buttonColor = isDarkMode
        ? const Color(0xFFCCFF00)
        : const Color(0xFF0B9FCB);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgColor,
        title: Row(
          children: [
            const Text('🏆'),
            const SizedBox(width: 8),
            Text('Como funciona?', style: TextStyle(color: titleColor)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pontuação:',
              style: TextStyle(fontWeight: FontWeight.bold, color: titleColor),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              context,
              Icons.fitness_center,
              'Dia com treino',
              '+4 pts',
            ),
            _buildInfoRow(context, Icons.restaurant, 'Dia com dieta', '+4 pts'),
            _buildInfoRow(
              context,
              Icons.star,
              'Dia completo (treino + dieta)',
              '+10 pts',
            ),
            _buildInfoRow(
              context,
              Icons.local_fire_department,
              'Bônus por sequência (2+ dias)',
              '+2 pts',
            ),
            const SizedBox(height: 16),
            Text(
              'Dica:',
              style: TextStyle(fontWeight: FontWeight.bold, color: titleColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Mantenha uma sequência de 2 ou mais dias ativos para ganhar o bônus de +2 pts! Se ficar um dia inativo, você perde o streak.',
              style: TextStyle(color: subtextColor, fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Entendi',
              style: TextStyle(color: buttonColor, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDarkMode ? Colors.white70 : const Color(0xFF0a1d47);
    final textColor = isDarkMode ? Colors.white : const Color(0xFF0a1d47);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: TextStyle(color: textColor)),
          ),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
        ],
      ),
    );
  }
}
