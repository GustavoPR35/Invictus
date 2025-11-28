import 'dart:async';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/friendship_model.dart';
import 'package:invictus/core/models/user_search_result.dart';
import 'package:invictus/core/services/friends_service.dart';

class FriendsViewModel extends ChangeNotifier {
  final FriendsService _friendsService;
  String? _currentUserId;

  // Estado de amigos aceitos
  List<FriendshipModel> _friends = [];
  List<FriendshipModel> get friends => _friends;

  // Estado de solicitações pendentes recebidas
  List<FriendshipModel> _pendingRequests = [];
  List<FriendshipModel> get pendingRequests => _pendingRequests;

  // Cache de dados públicos dos usuários
  Map<String, UserSearchResult> _usersCache = {};
  Map<String, UserSearchResult> get usersCache => _usersCache;

  // Estado de busca
  List<UserSearchResult> _searchResults = [];
  List<UserSearchResult> get searchResults => _searchResults;
  bool _isSearching = false;
  bool get isSearching => _isSearching;

  // Loading states
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isSendingRequest = false;
  bool get isSendingRequest => _isSendingRequest;

  // Error state
  String? _error;
  String? get error => _error;

  // Subscriptions para os streams
  StreamSubscription? _friendsSubscription;
  StreamSubscription? _pendingRequestsSubscription;

  FriendsViewModel(this._friendsService);

  void clearData() {
    _friends = [];
    _pendingRequests = [];
    _usersCache = {};
    _searchResults = [];
  }

  /// Inicializa o ViewModel com o ID do usuário atual
  void initialize(String userId) {
    if (_currentUserId == userId) return;

    _currentUserId = userId;
    _listenToFriends();
    _listenToPendingRequests();
  }

  /// Escuta mudanças na lista de amigos
  void _listenToFriends() {
    _friendsSubscription?.cancel();
    if (_currentUserId == null) return;

    _friendsSubscription = _friendsService
        .getFriendsStream(_currentUserId!)
        .listen(
          (friendships) async {
            _friends = friendships;
            await _loadUsersData();
            notifyListeners();
          },
          onError: (e) {
            print('Erro ao escutar amigos: $e');
            _error = 'Erro ao carregar amigos';
            notifyListeners();
          },
        );
  }

  /// Escuta mudanças nas solicitações pendentes
  void _listenToPendingRequests() {
    _pendingRequestsSubscription?.cancel();
    if (_currentUserId == null) return;

    _pendingRequestsSubscription = _friendsService
        .getPendingRequestsStream(_currentUserId!)
        .listen(
          (requests) async {
            _pendingRequests = requests;
            await _loadUsersData();
            notifyListeners();
          },
          onError: (e) {
            print('Erro ao escutar solicitações: $e');
            _error = 'Erro ao carregar solicitações';
            notifyListeners();
          },
        );
  }

  /// Carrega dados públicos dos usuários envolvidos
  Future<void> _loadUsersData() async {
    final userIds = <String>{};

    // Coleta IDs de amigos
    for (final friendship in _friends) {
      userIds.add(friendship.getOtherUserId(_currentUserId!));
    }

    // Coleta IDs de quem enviou solicitações
    for (final request in _pendingRequests) {
      userIds.add(request.senderId);
    }

    // Remove IDs já no cache
    final idsToFetch = userIds
        .where((id) => !_usersCache.containsKey(id))
        .toList();

    if (idsToFetch.isNotEmpty) {
      final newUsers = await _friendsService.getUsersPublicData(idsToFetch);
      _usersCache.addAll(newUsers);
    }
  }

  /// Busca usuários por nome
  Future<void> searchUsers(String query) async {
    if (_currentUserId == null) return;

    _isSearching = true;
    _error = null;
    notifyListeners();

    try {
      _searchResults = await _friendsService.searchUsers(
        query,
        _currentUserId!,
      );
    } catch (e) {
      _error = 'Erro ao buscar usuários';
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Limpa os resultados de busca
  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  /// Envia uma solicitação de amizade
  Future<bool> sendFriendRequest(String receiverId) async {
    if (_currentUserId == null) return false;

    _isSendingRequest = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _friendsService.sendFriendRequest(
        _currentUserId!,
        receiverId,
      );

      if (!success) {
        _error = 'Já existe uma solicitação pendente';
      }

      return success;
    } catch (e) {
      _error = 'Erro ao enviar solicitação';
      return false;
    } finally {
      _isSendingRequest = false;
      notifyListeners();
    }
  }

  /// Aceita uma solicitação de amizade
  Future<bool> acceptFriendRequest(String friendshipId) async {
    _error = null;
    notifyListeners();

    try {
      final success = await _friendsService.acceptFriendRequest(friendshipId);
      if (success) {
        // Remove da lista local imediatamente para feedback instantâneo
        _pendingRequests.removeWhere((r) => r.id == friendshipId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Erro ao aceitar solicitação';
      notifyListeners();
      return false;
    }
  }

  /// Recusa uma solicitação de amizade
  Future<bool> rejectFriendRequest(String friendshipId) async {
    _error = null;
    notifyListeners();

    try {
      final success = await _friendsService.rejectFriendRequest(friendshipId);
      if (success) {
        // Remove da lista local imediatamente para feedback instantâneo
        _pendingRequests.removeWhere((r) => r.id == friendshipId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Erro ao recusar solicitação';
      notifyListeners();
      return false;
    }
  }

  /// Remove um amigo
  Future<bool> removeFriend(String friendshipId) async {
    _error = null;

    try {
      return await _friendsService.removeFriend(friendshipId);
    } catch (e) {
      _error = 'Erro ao remover amigo';
      notifyListeners();
      return false;
    }
  }

  /// Obtém dados públicos de um usuário (do cache ou busca)
  UserSearchResult? getUserData(String userId) {
    return _usersCache[userId];
  }

  /// Verifica se um usuário já é amigo
  bool isFriend(String userId) {
    return _friends.any((f) => f.senderId == userId || f.receiverId == userId);
  }

  /// Verifica se já existe uma solicitação pendente para o usuário
  bool hasPendingRequest(String userId) {
    // Verifica se o usuário atual enviou ou recebeu solicitação pendente
    return _pendingRequests.any(
      (r) => r.senderId == userId || r.receiverId == userId,
    );
  }

  /// Obtém o status de amizade com um usuário específico
  Future<FriendshipStatus?> getFriendshipStatus(String otherUserId) async {
    if (_currentUserId == null) return null;
    return await _friendsService.getFriendshipStatus(
      _currentUserId!,
      otherUserId,
    );
  }

  /// Limpa erro
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _friendsSubscription?.cancel();
    _pendingRequestsSubscription?.cancel();
    super.dispose();
  }
}
