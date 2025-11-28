import 'package:flutter/material.dart';
import 'package:invictus/core/models/leaderboard_entry.dart';

class LeaderboardPodium extends StatelessWidget {
  final List<LeaderboardEntry> topThree;

  const LeaderboardPodium({super.key, required this.topThree});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Cores das medalhas
    const goldColor = Color(0xFFFFD700);
    const silverColor = Color(0xFFC0C0C0);
    const bronzeColor = Color(0xFFCD7F32);

    if (topThree.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            'Adicione amigos para ver o ranking!',
            style: TextStyle(color: colorScheme.onSurface.withOpacity(0.5)),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2º lugar (esquerda)
          if (topThree.length > 1)
            _buildPodiumItem(
              context,
              entry: topThree[1],
              position: 2,
              height: 80,
              medalColor: silverColor,
            )
          else
            const SizedBox(width: 100),

          const SizedBox(width: 8),

          // 1º lugar (centro, mais alto)
          if (topThree.isNotEmpty)
            _buildPodiumItem(
              context,
              entry: topThree[0],
              position: 1,
              height: 100,
              medalColor: goldColor,
            ),

          const SizedBox(width: 8),

          // 3º lugar (direita)
          if (topThree.length > 2)
            _buildPodiumItem(
              context,
              entry: topThree[2],
              position: 3,
              height: 60,
              medalColor: bronzeColor,
            )
          else
            const SizedBox(width: 100),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(
    BuildContext context, {
    required LeaderboardEntry entry,
    required int position,
    required double height,
    required Color medalColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isCurrentUser = entry.isCurrentUser;

    // Cores adaptadas para cada modo
    final avatarBgColor = isDarkMode
        ? const Color(0xFF293347)
        : const Color(0xFFE8EAF6);
    final avatarTextColor = isDarkMode ? Colors.white : const Color(0xFF0a1d47);
    final nameColor = isCurrentUser
        ? colorScheme.secondary
        : (isDarkMode ? Colors.white : const Color(0xFF0a1d47));
    final scoreTextColor = isDarkMode ? Colors.white : const Color(0xFF0a1d47);
    final pedestalTextColor = isDarkMode ? Colors.black : Colors.white;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar com borda de destaque
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCurrentUser ? colorScheme.secondary : medalColor,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: medalColor.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: position == 1 ? 36 : 30,
                backgroundColor: avatarBgColor,
                backgroundImage: entry.profilePicUrl != null
                    ? NetworkImage(entry.profilePicUrl!)
                    : null,
                child: entry.profilePicUrl == null
                    ? Text(
                        entry.nome.isNotEmpty
                            ? entry.nome[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontSize: position == 1 ? 28 : 22,
                          fontWeight: FontWeight.bold,
                          color: avatarTextColor,
                        ),
                      )
                    : null,
              ),
            ),
            // Medalha no canto
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: medalColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  _getMedalEmoji(position),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Nome
        SizedBox(
          width: 90,
          child: Text(
            isCurrentUser ? 'Você' : _getFirstName(entry.nome),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w500,
              color: nameColor,
              fontSize: 14,
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Pontuação
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: medalColor.withOpacity(isDarkMode ? 0.3 : 0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: medalColor.withOpacity(0.5), width: 1),
          ),
          child: Text(
            '${entry.totalScore} pts',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: scoreTextColor,
              fontSize: 12,
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Pedestal
        Container(
          width: 90,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [medalColor, medalColor.withOpacity(0.7)],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: medalColor.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$positionº',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: pedestalTextColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getMedalEmoji(int position) {
    switch (position) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '';
    }
  }

  String _getFirstName(String fullName) {
    final parts = fullName.trim().split(' ');
    return parts.isNotEmpty ? parts.first : fullName;
  }
}
