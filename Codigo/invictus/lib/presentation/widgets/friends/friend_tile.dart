import 'package:flutter/material.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/core/models/user_search_result.dart';

class FriendTile extends StatelessWidget {
  final UserSearchResult user;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final int unreadCount;

  const FriendTile({
    super.key,
    required this.user,
    required this.onTap,
    required this.onRemove,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeColor = isDark
        ? const Color(0xFFCCFF00)
        : const Color(0xFF0B9FCB);

    return ListTile(
      onTap: onTap,
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: user.profilePicUrl != null
                ? NetworkImage(user.profilePicUrl!)
                : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
            backgroundColor: colorScheme.primaryContainer,
            child: user.profilePicUrl == null
                ? Text(
                    user.nome.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          if (unreadCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colorScheme.surface, width: 2),
                ),
                constraints: const BoxConstraints(minWidth: 18),
                child: Text(
                  unreadCount > 99 ? '99+' : unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      title: Text(
        user.nome,
        style: TextStyle(
          fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      subtitle: Text(
        unreadCount > 0
            ? '$unreadCount mensagem${unreadCount > 1 ? 's' : ''} não lida${unreadCount > 1 ? 's' : ''}'
            : 'Toque para conversar',
        style: TextStyle(
          color: unreadCount > 0 ? badgeColor : null,
          fontWeight: unreadCount > 0 ? FontWeight.w500 : null,
        ),
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'remove') {
            onRemove();
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'remove',
            child: Row(
              children: [
                Icon(Icons.person_remove, color: Colors.red, size: 20),
                SizedBox(width: 8),
                Text('Remover amigo', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
