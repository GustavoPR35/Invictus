import 'package:flutter/material.dart';
import 'package:invictus/core/models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMyMessage;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMyMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Cores baseadas no chat da IA para melhor legibilidade
    final myBubbleColor = isDarkMode
        ? const Color(0xFFB5F562) // Verde limão no dark
        : const Color(0xFF0B9FCB).withValues(alpha: 0.85); // Azul no light
    final otherBubbleColor = isDarkMode
        ? const Color(0xFF293347) // Azul escuro no dark
        : const Color(0xFF0B9FCB); // Azul no light
    final myTextColor = isDarkMode ? Colors.black : Colors.white;
    final otherTextColor = Colors.white;

    return Align(
      alignment: isMyMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: EdgeInsets.only(
          left: isMyMessage ? 48 : 8,
          right: isMyMessage ? 8 : 48,
          top: 4,
          bottom: 4,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMyMessage ? myBubbleColor : otherBubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMyMessage ? 16 : 4),
            bottomRight: Radius.circular(isMyMessage ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMyMessage ? myTextColor : otherTextColor,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: isMyMessage
                        ? myTextColor.withValues(alpha: 0.7)
                        : otherTextColor.withValues(alpha: 0.7),
                  ),
                ),
                if (isMyMessage) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    size: 14,
                    color: message.isRead
                        ? (isDarkMode
                              ? Colors.blue.shade700
                              : Colors.blue.shade200)
                        : myTextColor.withValues(alpha: 0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
