import 'package:flutter/material.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/core/models/user_search_result.dart';

class FriendRequestCard extends StatelessWidget {
  final UserSearchResult user;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const FriendRequestCard({
    super.key,
    required this.user,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Cores adaptadas ao tema
    final acceptBgColor = isDark
        ? const Color(0xFFCCFF00) // Verde lima do tema escuro
        : const Color(0xFF0B9FCB); // Azul do tema claro
    final acceptIconColor = Colors.black;

    final rejectBgColor = isDark
        ? const Color(0xFF4A3030) // Vermelho escuro para tema escuro
        : const Color(0xFFFFDAD6); // Vermelho claro para tema claro
    final rejectIconColor = isDark
        ? const Color(0xFFFFB4AB)
        : const Color(0xFFBA1A1A);

    return Card(
      color: colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: user.profilePicUrl != null
                  ? NetworkImage(user.profilePicUrl!)
                  : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
              backgroundColor: colorScheme.secondary,
              child: user.profilePicUrl == null
                  ? Text(
                      user.nome.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        color: isDark ? Colors.black : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.nome,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Quer ser seu amigo',
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Botão Recusar
                Material(
                  color: rejectBgColor,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onReject,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Icon(
                        Icons.close_rounded,
                        color: rejectIconColor,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Botão Aceitar
                Material(
                  color: acceptBgColor,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onAccept,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Icon(
                        Icons.check_rounded,
                        color: acceptIconColor,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
