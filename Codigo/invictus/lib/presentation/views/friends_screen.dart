import 'package:flutter/material.dart';
import 'package:invictus/core/models/user_search_result.dart';
import 'package:invictus/presentation/viewmodels/friends_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/chat_screen.dart';
import 'package:invictus/presentation/widgets/friends/friend_request_card.dart';
import 'package:invictus/presentation/widgets/friends/friend_tile.dart';
import 'package:invictus/presentation/widgets/friends/user_search_tile.dart';
import 'package:provider/provider.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchMode = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Inicializa o FriendsViewModel com o usuário atual
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      final friendsViewModel = Provider.of<FriendsViewModel>(
        context,
        listen: false,
      );

      if (userViewModel.user != null) {
        friendsViewModel.initialize(userViewModel.user!.uid);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchMode = !_isSearchMode;
      if (!_isSearchMode) {
        _searchController.clear();
        Provider.of<FriendsViewModel>(context, listen: false).clearSearch();
      }
    });
  }

  void _onSearch(String query) {
    if (query.length >= 2) {
      Provider.of<FriendsViewModel>(context, listen: false).searchUsers(query);
    } else {
      Provider.of<FriendsViewModel>(context, listen: false).clearSearch();
    }
  }

  void _openChat(String friendId) {
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    if (userViewModel.user == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          currentUserId: userViewModel.user!.uid,
          friendId: friendId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: _isSearchMode
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Buscar usuários...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                style: TextStyle(color: colorScheme.onSurface),
                onChanged: _onSearch,
              )
            : const Text('Amigos'),
        actions: [
          IconButton(
            icon: Icon(_isSearchMode ? Icons.close : Icons.search),
            onPressed: _toggleSearchMode,
          ),
        ],
        bottom: _isSearchMode
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Consumer<FriendsViewModel>(
                  builder: (context, viewModel, child) {
                    final pendingCount = viewModel.pendingRequests.length;
                    return TabBar(
                      controller: _tabController,
                      tabs: [
                        const Tab(text: 'Amigos'),
                        Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Solicitações'),
                              if (pendingCount > 0) ...[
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
                                  child: Text(
                                    pendingCount.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
      ),
      body: _isSearchMode ? _buildSearchResults() : _buildTabContent(),
    );
  }

  Widget _buildSearchResults() {
    return Consumer<FriendsViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isSearching) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_searchController.text.length < 2) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search,
                  size: 64,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Digite pelo menos 2 caracteres\npara buscar usuários',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        }

        if (viewModel.searchResults.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_off,
                  size: 64,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nenhum usuário encontrado',
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: viewModel.searchResults.length,
          itemBuilder: (context, index) {
            final user = viewModel.searchResults[index];
            final isFriend = viewModel.isFriend(user.uid);
            final hasPending = viewModel.hasPendingRequest(user.uid);

            return UserSearchTile(
              user: user,
              isFriend: isFriend,
              hasPendingRequest: hasPending,
              onAddFriend: () async {
                final success = await viewModel.sendFriendRequest(user.uid);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Solicitação enviada!')),
                  );
                } else if (!success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        viewModel.error ?? 'Erro ao enviar solicitação',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              onOpenChat: () => _openChat(user.uid),
            );
          },
        );
      },
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      controller: _tabController,
      children: [_buildFriendsList(), _buildPendingRequests()],
    );
  }

  Widget _buildFriendsList() {
    return Consumer2<FriendsViewModel, UserViewModel>(
      builder: (context, friendsViewModel, userViewModel, child) {
        if (friendsViewModel.friends.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.people_outline,
                  size: 64,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Você ainda não tem amigos',
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Toque no ícone de busca para encontrar pessoas',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: friendsViewModel.friends.length,
          itemBuilder: (context, index) {
            final friendship = friendsViewModel.friends[index];
            final friendId = friendship.getOtherUserId(userViewModel.user!.uid);
            final friendData = friendsViewModel.getUserData(friendId);

            return FriendTile(
              user:
                  friendData ??
                  UserSearchResult(uid: friendId, nome: 'Carregando...'),
              onTap: () => _openChat(friendId),
              onRemove: () => _showRemoveFriendDialog(friendship.id),
            );
          },
        );
      },
    );
  }

  Widget _buildPendingRequests() {
    return Consumer<FriendsViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.pendingRequests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.mail_outline,
                  size: 64,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nenhuma solicitação pendente',
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: viewModel.pendingRequests.length,
          itemBuilder: (context, index) {
            final request = viewModel.pendingRequests[index];
            final senderData = viewModel.getUserData(request.senderId);

            return FriendRequestCard(
              user:
                  senderData ??
                  UserSearchResult(
                    uid: request.senderId,
                    nome: 'Carregando...',
                  ),
              onAccept: () async {
                final success = await viewModel.acceptFriendRequest(request.id);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Solicitação aceita!')),
                  );
                }
              },
              onReject: () async {
                final success = await viewModel.rejectFriendRequest(request.id);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Solicitação recusada')),
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  void _showRemoveFriendDialog(String friendshipId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover amigo'),
        content: const Text('Tem certeza que deseja remover este amigo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final viewModel = Provider.of<FriendsViewModel>(
                context,
                listen: false,
              );
              final success = await viewModel.removeFriend(friendshipId);
              if (success && mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Amigo removido')));
              }
            },
            child: const Text('Remover', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
