import 'package:flutter/material.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/core/models/user_search_result.dart';

class UserSearchTile extends StatelessWidget {
  final UserSearchResult user;
  final bool isFriend;
  final bool hasPendingRequest;
  final VoidCallback onAddFriend;
  final VoidCallback onOpenChat;

  const UserSearchTile({
    super.key,
    required this.user,
    required this.isFriend,
    required this.hasPendingRequest,
    required this.onAddFriend,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: user.profilePicUrl != null
            ? NetworkImage(user.profilePicUrl!)
            : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
        backgroundColor: colorScheme.secondary,
        child: user.profilePicUrl == null
            ? Text(
                user.nome.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: isDark ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
      title: Text(
        user.nome,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
      ),
      subtitle: _buildSubtitle(context),
      trailing: _buildTrailingButton(context),
    );
  }

  Widget? _buildSubtitle(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (isFriend) {
      return Text('Amigo', style: TextStyle(color: colorScheme.secondary));
    } else if (hasPendingRequest) {
      return Text(
        'Solicitação pendente',
        style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6)),
      );
    }
    return null;
  }

  Widget _buildTrailingButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Cores do tema
    final primaryBgColor = isDark
        ? const Color(0xFFCCFF00)
        : const Color(0xFF0B9FCB);
    final primaryFgColor = Colors.black;

    if (isFriend) {
      return FilledButton.icon(
        onPressed: onOpenChat,
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
        label: const Text('Chat'),
        style: FilledButton.styleFrom(
          backgroundColor: primaryBgColor,
          foregroundColor: primaryFgColor,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
      );
    } else if (hasPendingRequest) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.hourglass_empty_rounded, size: 18),
        label: const Text('Pendente'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
      );
    } else {
      return FilledButton.icon(
        onPressed: onAddFriend,
        icon: const Icon(Icons.person_add_rounded, size: 18),
        label: const Text('Adicionar'),
        style: FilledButton.styleFrom(
          backgroundColor: primaryBgColor,
          foregroundColor: primaryFgColor,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
      );
    }
  }
}
