import 'dart:async';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/chat_model.dart';
import 'package:invictus/core/models/message_model.dart';
import 'package:invictus/core/models/user_search_result.dart';
import 'package:invictus/core/services/chat_service.dart';
import 'package:invictus/core/services/friends_service.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatService _chatService;
  final FriendsService _friendsService;

  String? _currentUserId;
  String? _currentChatId;
  UserSearchResult? _otherUser;

  // Estado do chat atual
  ChatModel? _chat;
  ChatModel? get chat => _chat;

  // Estado das mensagens
  List<MessageModel> _messages = [];
  List<MessageModel> get messages => _messages;

  // Estado de carregamento
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isSendingMessage = false;
  bool get isSendingMessage => _isSendingMessage;
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  // Estado de erro
  String? _error;
  String? get error => _error;

  // Dados do outro usuário
  UserSearchResult? get otherUser => _otherUser;

  // Subscriptions
  StreamSubscription? _messagesSubscription;
  StreamSubscription? _chatSubscription;

  // Controller para scroll automático
  final ScrollController scrollController = ScrollController();

  ChatViewModel(this._chatService, this._friendsService);

  void clearData() {
    _messages = [];
  }

  /// Inicializa o chat com outro usuário
  Future<void> initializeChat(String currentUserId, String otherUserId) async {
    _currentUserId = currentUserId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Carrega dados do outro usuário
      _otherUser = await _friendsService.getUserPublicData(otherUserId);

      // Obtém ou cria o chat
      _chat = await _chatService.getOrCreateChat(currentUserId, otherUserId);
      _currentChatId = _chat!.id;

      // Inicia os listeners
      _listenToMessages();
      _listenToChat();

      // Marca mensagens como lidas
      await _chatService.markMessagesAsRead(_currentChatId!, currentUserId);
    } catch (e) {
      _error = 'Erro ao inicializar chat';
      print('Erro ao inicializar chat: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Escuta mensagens em tempo real
  void _listenToMessages() {
    _messagesSubscription?.cancel();
    if (_currentChatId == null) return;

    _messagesSubscription = _chatService
        .getRecentMessagesStream(_currentChatId!, limit: 50)
        .listen(
          (messages) {
            _messages = messages;
            notifyListeners();

            // Auto scroll para a última mensagem
            _scrollToBottom();

            // Marca mensagens recebidas como lidas
            if (_currentChatId != null && _currentUserId != null) {
              _markMessagesAsRead();
            }
          },
          onError: (e) {
            print('Erro ao escutar mensagens: $e');
            _error = 'Erro ao carregar mensagens';
            notifyListeners();
          },
        );
  }

  /// Marca mensagens como lidas
  Future<void> _markMessagesAsRead() async {
    if (_currentChatId == null || _currentUserId == null) return;

    // Verifica se há mensagens não lidas de outros usuários
    final hasUnread = _messages.any(
      (m) => m.senderId != _currentUserId && !m.isRead,
    );

    if (hasUnread) {
      await _chatService.markMessagesAsRead(_currentChatId!, _currentUserId!);
    }
  }

  /// Escuta atualizações do chat
  void _listenToChat() {
    _chatSubscription?.cancel();
    if (_currentChatId == null) return;

    _chatSubscription = _chatService
        .getChatStream(_currentChatId!)
        .listen(
          (chat) {
            _chat = chat;
            notifyListeners();
          },
          onError: (e) {
            print('Erro ao escutar chat: $e');
          },
        );
  }

  /// Envia uma mensagem
  Future<bool> sendMessage(String content) async {
    if (_currentUserId == null || _currentChatId == null) return false;
    if (content.trim().isEmpty) return false;

    _isSendingMessage = true;
    _error = null;
    notifyListeners();

    try {
      await _chatService.sendMessage(
        chatId: _currentChatId!,
        senderId: _currentUserId!,
        content: content.trim(),
      );
      return true;
    } catch (e) {
      _error = 'Erro ao enviar mensagem';
      print('Erro ao enviar mensagem: $e');
      return false;
    } finally {
      _isSendingMessage = false;
      notifyListeners();
    }
  }

  /// Carrega mensagens mais antigas
  Future<void> loadOlderMessages() async {
    if (_isLoadingMore || _messages.isEmpty || _currentChatId == null) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final oldestMessage = _messages.first;
      final olderMessages = await _chatService.loadOlderMessages(
        _currentChatId!,
        oldestMessage.createdAt,
      );

      if (olderMessages.isNotEmpty) {
        _messages = [...olderMessages, ..._messages];
        notifyListeners();
      }
    } catch (e) {
      print('Erro ao carregar mensagens antigas: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Marca mensagens como lidas
  Future<void> markAsRead() async {
    if (_currentUserId == null || _currentChatId == null) return;
    await _chatService.markMessagesAsRead(_currentChatId!, _currentUserId!);
  }

  /// Scroll automático para a última mensagem
  void _scrollToBottom() {
    if (scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  /// Verifica se a mensagem é do usuário atual
  bool isMyMessage(MessageModel message) {
    return message.senderId == _currentUserId;
  }

  /// Limpa erro
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Limpa o estado do chat atual
  void clearChat() {
    _messagesSubscription?.cancel();
    _chatSubscription?.cancel();
    _messages = [];
    _chat = null;
    _currentChatId = null;
    _otherUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _chatSubscription?.cancel();
    scrollController.dispose();
    super.dispose();
  }
}
