import 'package:flutter/material.dart';
import 'package:invictus/core/models/leaderboard_entry.dart';

class LeaderboardTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final int position;
  final VoidCallback? onTap;

  const LeaderboardTile({
    super.key,
    required this.entry,
    required this.position,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isCurrentUser = entry.isCurrentUser;

    // Cores adaptadas para cada modo
    final tileBgColor = isCurrentUser
        ? (isDarkMode
              ? colorScheme.secondary.withOpacity(0.15)
              : colorScheme.primary.withOpacity(0.1))
        : (isDarkMode ? const Color(0xFF293347) : const Color(0xFFF5F5F5));
    final tileBorderColor = isCurrentUser
        ? colorScheme.secondary
        : (isDarkMode ? const Color(0xFF3D4A5C) : const Color(0xFFE0E0E0));
    final avatarBgColor = isDarkMode
        ? const Color(0xFF3D4A5C)
        : const Color(0xFFE8EAF6);
    final avatarTextColor = isDarkMode ? Colors.white : const Color(0xFF0a1d47);
    final titleColor = isDarkMode ? Colors.white : const Color(0xFF0a1d47);
    final subtitleColor = isDarkMode
        ? Colors.white70
        : const Color(0xFF0a1d47).withOpacity(0.7);
    final scoreContainerColor = isCurrentUser
        ? colorScheme.secondary
        : (isDarkMode ? const Color(0xFF3D4A5C) : const Color(0xFFE0E0E0));
    final scoreTextColor = isCurrentUser
        ? (isDarkMode ? Colors.black : Colors.white)
        : (isDarkMode ? Colors.white : const Color(0xFF0a1d47));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: tileBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tileBorderColor,
          width: isCurrentUser ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Posição
            SizedBox(
              width: 32,
              child: Text(
                '$position',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getPositionColor(position, colorScheme, isDarkMode),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: avatarBgColor,
              backgroundImage: entry.profilePicUrl != null
                  ? NetworkImage(entry.profilePicUrl!)
                  : null,
              child: entry.profilePicUrl == null
                  ? Text(
                      entry.nome.isNotEmpty ? entry.nome[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: avatarTextColor,
                      ),
                    )
                  : null,
            ),
          ],
        ),
        title: Text(
          isCurrentUser ? 'Você (${entry.nome})' : entry.nome,
          style: TextStyle(
            fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w500,
            color: isCurrentUser ? colorScheme.secondary : titleColor,
          ),
        ),
        subtitle: Row(
          children: [
            _buildStatChip(
              context,
              icon: Icons.fitness_center,
              value: '${entry.workoutDays}',
              tooltip: 'Dias de treino',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(width: 8),
            _buildStatChip(
              context,
              icon: Icons.restaurant,
              value: '${entry.dietDays}',
              tooltip: 'Dias de dieta',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(width: 8),
            _buildStatChip(
              context,
              icon: Icons.local_fire_department,
              value: '${entry.currentStreak}',
              tooltip: 'Sequência atual',
              color: Colors.orange,
              isDarkMode: isDarkMode,
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scoreContainerColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '${entry.totalScore}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: scoreTextColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String tooltip,
    Color? color,
    required bool isDarkMode,
  }) {
    final defaultColor = isDarkMode
        ? Colors.white70
        : const Color(0xFF0a1d47).withOpacity(0.6);
    final textColor = isDarkMode
        ? Colors.white70
        : const Color(0xFF0a1d47).withOpacity(0.7);

    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color ?? defaultColor),
          const SizedBox(width: 2),
          Text(value, style: TextStyle(fontSize: 12, color: textColor)),
        ],
      ),
    );
  }

  Color _getPositionColor(
    int position,
    ColorScheme colorScheme,
    bool isDarkMode,
  ) {
    switch (position) {
      case 1:
        return const Color(0xFFFFD700); // Ouro
      case 2:
        return isDarkMode
            ? const Color(0xFFD0D0D0) // Prata mais clara no modo escuro
            : const Color(0xFF9E9E9E); // Prata mais escura no modo claro
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return isDarkMode
            ? Colors.white70
            : const Color(0xFF0a1d47).withOpacity(0.6);
    }
  }
}
