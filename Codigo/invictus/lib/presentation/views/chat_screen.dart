import 'package:flutter/material.dart';
import 'package:invictus/core/models/message_model.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/core/services/chat_service.dart';
import 'package:invictus/core/services/friends_service.dart';
import 'package:invictus/presentation/viewmodels/chat_viewmodel.dart';
import 'package:invictus/presentation/widgets/chat/message_bubble.dart';
import 'package:invictus/presentation/widgets/chat/message_input.dart';
import 'package:provider/provider.dart';

class ChatScreen extends StatefulWidget {
  final String currentUserId;
  final String friendId;

  const ChatScreen({
    super.key,
    required this.currentUserId,
    required this.friendId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late ChatViewModel _chatViewModel;

  @override
  void initState() {
    super.initState();
    // Cria uma nova instância do ChatViewModel para esta tela
    _chatViewModel = ChatViewModel(
      Provider.of<ChatService>(context, listen: false),
      Provider.of<FriendsService>(context, listen: false),
    );
    _chatViewModel.initializeChat(widget.currentUserId, widget.friendId);
  }

  @override
  void dispose() {
    _chatViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Cores da AppBar baseadas no chat da IA
    final appBarColor = isDarkMode
        ? const Color(0xFF1B2838)
        : const Color(0xFF0B9FCB);
    final appBarContentColor = isDarkMode
        ? const Color(0xFFB5F562)
        : Colors.white;

    return ChangeNotifierProvider.value(
      value: _chatViewModel,
      child: Consumer<ChatViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: appBarColor,
              foregroundColor: appBarContentColor,
              elevation: 0,
              titleSpacing: 0,
              title: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: appBarContentColor,
                    backgroundImage: viewModel.otherUser != null
                        ? NetworkImage(viewModel.otherUser!.profilePicUrl!)
                        : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
                    child: viewModel.otherUser?.profilePicUrl == null
                        ? Text(
                            viewModel.otherUser?.nome
                                    .substring(0, 1)
                                    .toUpperCase() ??
                                '?',
                            style: TextStyle(
                              fontSize: 16,
                              color: appBarColor,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          viewModel.otherUser?.nome ?? 'Carregando...',
                          style: TextStyle(
                            fontSize: 16,
                            color: appBarContentColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            body: viewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(child: _buildMessagesList(viewModel)),
                      MessageInput(
                        onSend: (content) => viewModel.sendMessage(content),
                        isSending: viewModel.isSendingMessage,
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildMessagesList(ChatViewModel viewModel) {
    if (viewModel.messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhuma mensagem ainda',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Envie a primeira mensagem!',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Carrega mais mensagens quando chegar perto do topo
        if (notification is ScrollUpdateNotification) {
          if (notification.metrics.pixels <= 50 && !viewModel.isLoadingMore) {
            viewModel.loadOlderMessages();
          }
        }
        return false;
      },
      child: ListView.builder(
        controller: viewModel.scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        itemCount:
            viewModel.messages.length + (viewModel.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (viewModel.isLoadingMore && index == 0) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }

          final messageIndex = viewModel.isLoadingMore ? index - 1 : index;
          final message = viewModel.messages[messageIndex];
          final isMyMessage = viewModel.isMyMessage(message);

          // Verifica se deve mostrar data/hora
          final showDate = _shouldShowDate(viewModel.messages, messageIndex);

          return Column(
            children: [
              if (showDate) _buildDateDivider(message.createdAt),
              MessageBubble(message: message, isMyMessage: isMyMessage),
            ],
          );
        },
      ),
    );
  }

  bool _shouldShowDate(List<MessageModel> messages, int index) {
    if (index == 0) return true;

    final currentDate = messages[index].createdAt;
    final previousDate = messages[index - 1].createdAt;

    return currentDate.day != previousDate.day ||
        currentDate.month != previousDate.month ||
        currentDate.year != previousDate.year;
  }

  Widget _buildDateDivider(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Cores do tema para melhor visibilidade
    final bgColor = isDarkMode
        ? const Color(0xFF293347)
        : const Color(0xFF0B9FCB);
    final textColor = Colors.white;

    String dateText;
    if (messageDate == today) {
      dateText = 'Hoje';
    } else if (messageDate == yesterday) {
      dateText = 'Ontem';
    } else {
      dateText =
          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            dateText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
