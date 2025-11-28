import 'package:flutter/material.dart';
import 'package:invictus/core/models/service_contract_model.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/core/models/user_search_result.dart';
import 'package:invictus/core/services/chat_service.dart';
import 'package:invictus/presentation/viewmodels/friends_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/chat_screen.dart';
import 'package:invictus/presentation/views/friends_screen.dart';
import 'package:provider/provider.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ChatService _chatService = ChatService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final userViewModel = context.read<UserViewModel>();
    final friendsViewModel = context.read<FriendsViewModel>();
    final marketplaceViewModel = context.read<MarketplaceViewModel>();
    final userId = userViewModel.user?.uid;

    if (userId != null) {
      friendsViewModel.initialize(userId);
      // Carregar profissionais contratados (contratos do cliente)
      marketplaceViewModel.loadMyContracts(userId);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openChat(String otherUserId) {
    final userViewModel = context.read<UserViewModel>();
    if (userViewModel.user == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          currentUserId: userViewModel.user!.uid,
          friendId: otherUserId,
        ),
      ),
    );
  }

  Widget _buildTabWithBadge(
    String label,
    String userId,
    List<String> otherUserIds,
  ) {
    if (userId.isEmpty || otherUserIds.isEmpty) {
      return Tab(text: label);
    }

    return Tab(
      child: StreamBuilder<Map<String, int>>(
        stream: _chatService.getUnreadCountsForUsersStream(
          userId,
          otherUserIds,
        ),
        builder: (context, snapshot) {
          final unreadCounts = snapshot.data ?? {};
          final totalUnread = unreadCounts.values.fold(
            0,
            (sum, count) => sum + count,
          );

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              if (totalUnread > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(minWidth: 18),
                  child: Text(
                    totalUnread > 99 ? '99+' : totalUnread.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversas'),
        actions: [
          Consumer<FriendsViewModel>(
            builder: (context, friendsViewModel, child) {
              final pendingCount = friendsViewModel.pendingRequests.length;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.person_add),
                    tooltip: 'Gerenciar amigos',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FriendsScreen(),
                        ),
                      );
                    },
                  ),
                  if (pendingCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 18),
                        child: Text(
                          pendingCount > 99 ? '99+' : pendingCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child:
              Consumer3<MarketplaceViewModel, FriendsViewModel, UserViewModel>(
                builder: (context, marketplaceVM, friendsVM, userVM, _) {
                  final userId = userVM.user?.uid;
                  final contracts = marketplaceVM.myContracts
                      .where((c) => c.status == ContractStatus.accepted)
                      .toList();
                  final professionalIds = contracts
                      .map((c) => c.professionalId)
                      .toList();
                  final friendIds = friendsVM.friends
                      .map((f) => f.getOtherUserId(userId ?? ''))
                      .toList();

                  return TabBar(
                    controller: _tabController,
                    tabs: [
                      _buildTabWithBadge(
                        'Profissionais',
                        userId ?? '',
                        professionalIds,
                      ),
                      _buildTabWithBadge('Amigos', userId ?? '', friendIds),
                    ],
                  );
                },
              ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildProfessionalsTab(), _buildFriendsTab()],
      ),
    );
  }

  Widget _buildProfessionalsTab() {
    return Consumer2<MarketplaceViewModel, UserViewModel>(
      builder: (context, marketplaceViewModel, userViewModel, child) {
        if (marketplaceViewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final contracts = marketplaceViewModel.myContracts
            .where((c) => c.status == ContractStatus.accepted)
            .toList();

        if (contracts.isEmpty) {
          return _buildEmptyState(
            icon: Icons.work_outline,
            title: 'Nenhum profissional contratado',
            subtitle:
                'Quando você contratar um profissional\nno marketplace, poderá conversar aqui',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            final userId = userViewModel.user?.uid;
            if (userId != null) {
              await marketplaceViewModel.loadMyContracts(userId);
            }
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: contracts.length,
            itemBuilder: (context, index) {
              final contract = contracts[index];
              return _ProfessionalConversationTile(
                contract: contract,
                currentUserId: userViewModel.user!.uid,
                onTap: () => _openChat(contract.professionalId),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFriendsTab() {
    return Consumer2<FriendsViewModel, UserViewModel>(
      builder: (context, friendsViewModel, userViewModel, child) {
        if (friendsViewModel.friends.isEmpty) {
          return _buildEmptyState(
            icon: Icons.people_outline,
            title: 'Nenhum amigo ainda',
            subtitle: 'Adicione amigos para conversar',
            action: TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FriendsScreen()),
                );
              },
              icon: const Icon(Icons.person_add),
              label: const Text('Adicionar amigos'),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            final userId = userViewModel.user?.uid;
            if (userId != null) {
              friendsViewModel.initialize(userId);
            }
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: friendsViewModel.friends.length,
            itemBuilder: (context, index) {
              final friendship = friendsViewModel.friends[index];
              final friendId = friendship.getOtherUserId(
                userViewModel.user!.uid,
              );
              final friendData = friendsViewModel.getUserData(friendId);

              return _FriendConversationTile(
                user:
                    friendData ??
                    UserSearchResult(uid: friendId, nome: 'Carregando...'),
                currentUserId: userViewModel.user!.uid,
                onTap: () => _openChat(friendId),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? action,
  }) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: textColor.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: textColor.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: textColor.withOpacity(0.4)),
            ),
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      ),
    );
  }
}

class _ProfessionalConversationTile extends StatelessWidget {
  final ServiceContractModel contract;
  final String currentUserId;
  final VoidCallback onTap;

  const _ProfessionalConversationTile({
    required this.contract,
    required this.currentUserId,
    required this.onTap,
  });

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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final chatService = ChatService();
    final chatId = chatService.getChatId(
      currentUserId,
      contract.professionalId,
    );

    return StreamBuilder<int>(
      stream: chatService.getUnreadCountStream(chatId, currentUserId),
      builder: (context, snapshot) {
        final unreadCount = snapshot.data ?? 0;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            radius: 28,
            backgroundImage: contract.professionalPhoto.isNotEmpty
                ? NetworkImage(contract.professionalPhoto)
                : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
          ),
          title: Text(
            contract.professionalName,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getSpecialtyLabel(contract.specialty),
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                contract.adTitle,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          trailing: unreadCount > 0
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : Icon(Icons.chat_bubble_outline, color: colorScheme.primary),
          onTap: onTap,
        );
      },
    );
  }
}

class _FriendConversationTile extends StatelessWidget {
  final UserSearchResult user;
  final String currentUserId;
  final VoidCallback onTap;

  const _FriendConversationTile({
    required this.user,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final chatService = ChatService();
    final chatId = chatService.getChatId(currentUserId, user.uid);

    return StreamBuilder<int>(
      stream: chatService.getUnreadCountStream(chatId, currentUserId),
      builder: (context, snapshot) {
        final unreadCount = snapshot.data ?? 0;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            radius: 28,
            backgroundImage: NetworkImage(
              user.profilePicUrl ?? UserModel.DEFAULT_PROFILE_URL,
            ),
          ),
          title: Text(
            user.nome,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          subtitle: Text(
            'Amigo',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          trailing: unreadCount > 0
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : Icon(Icons.chat_bubble_outline, color: colorScheme.primary),
          onTap: onTap,
        );
      },
    );
  }
}
