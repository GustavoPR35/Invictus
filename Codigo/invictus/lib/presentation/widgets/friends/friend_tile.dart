import 'package:flutter/material.dart';
import 'package:invictus/core/models/user_search_result.dart';

class FriendTile extends StatelessWidget {
  final UserSearchResult user;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const FriendTile({
    super.key,
    required this.user,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: user.profilePicUrl != null
            ? NetworkImage(user.profilePicUrl!)
            : null,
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
      title: Text(
        user.nome,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: const Text('Toque para conversar'),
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
