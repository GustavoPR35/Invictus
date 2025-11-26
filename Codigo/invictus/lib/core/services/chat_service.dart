import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/chat_model.dart';
import 'package:invictus/core/models/message_model.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Gera um ID único para o chat entre dois usuários
  /// O ID é sempre o mesmo independente da ordem dos usuários
  String _generateChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  /// Obtém ou cria um chat entre dois usuários
  Future<ChatModel> getOrCreateChat(String userId1, String userId2) async {
    final chatId = _generateChatId(userId1, userId2);

    try {
      final docRef = _db.collection('chats').doc(chatId);
      final doc = await docRef.get();

      if (doc.exists) {
        return ChatModel.fromMap(doc.data()!);
      }

      // Cria um novo chat
      final chat = ChatModel(
        id: chatId,
        participants: [userId1, userId2],
        createdAt: DateTime.now(),
      );

      await docRef.set(chat.toMap());
      return chat;
    } catch (e) {
      print('Erro ao obter/criar chat: $e');
      rethrow;
    }
  }

  /// Envia uma mensagem em um chat
  Future<MessageModel> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
  }) async {
    try {
      final messagesRef = _db
          .collection('chats')
          .doc(chatId)
          .collection('messages');

      final docRef = messagesRef.doc();
      final message = MessageModel(
        id: docRef.id,
        chatId: chatId,
        senderId: senderId,
        content: content,
        createdAt: DateTime.now(),
      );

      // Batch write para atualizar mensagem e metadados do chat
      final batch = _db.batch();

      batch.set(docRef, message.toMap());
      batch.update(_db.collection('chats').doc(chatId), {
        'lastMessage': content,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastMessageSenderId': senderId,
      });

      await batch.commit();
      return message;
    } catch (e) {
      print('Erro ao enviar mensagem: $e');
      rethrow;
    }
  }

  /// Stream de mensagens de um chat em tempo real
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Stream de mensagens recentes (últimas N mensagens)
  Stream<List<MessageModel>> getRecentMessagesStream(
    String chatId, {
    int limit = 50,
  }) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data()))
              .toList()
              .reversed
              .toList(),
        );
  }

  /// Obtém o stream do chat (para atualizações de metadados)
  Stream<ChatModel?> getChatStream(String chatId) {
    return _db.collection('chats').doc(chatId).snapshots().map((doc) {
      if (doc.exists) {
        return ChatModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  /// Obtém todos os chats do usuário
  Stream<List<ChatModel>> getUserChatsStream(String userId) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Marca mensagens como lidas
  Future<void> markMessagesAsRead(String chatId, String readerId) async {
    try {
      // Query simples: busca mensagens não lidas
      final snapshot = await _db
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('isRead', isEqualTo: false)
          .get();

      if (snapshot.docs.isEmpty) return;

      final batch = _db.batch();
      int count = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        // Só marca como lida se não for mensagem do próprio usuário
        if (data['senderId'] != readerId) {
          batch.update(doc.reference, {'isRead': true});
          count++;
        }
      }

      if (count > 0) {
        await batch.commit();
        print('Marcadas $count mensagens como lidas');
      }
    } catch (e) {
      print('Erro ao marcar mensagens como lidas: $e');
    }
  }

  /// Obtém contagem de mensagens não lidas em um chat
  Future<int> getUnreadCount(String chatId, String userId) async {
    try {
      final snapshot = await _db
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('senderId', isNotEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      print('Erro ao obter contagem de não lidas: $e');
      return 0;
    }
  }

  /// Deleta um chat e todas as suas mensagens
  Future<bool> deleteChat(String chatId) async {
    try {
      // Primeiro deleta todas as mensagens
      final messagesSnapshot = await _db
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .get();

      final batch = _db.batch();
      for (final doc in messagesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Depois deleta o chat
      batch.delete(_db.collection('chats').doc(chatId));

      await batch.commit();
      return true;
    } catch (e) {
      print('Erro ao deletar chat: $e');
      return false;
    }
  }

  /// Carrega mensagens mais antigas (paginação)
  Future<List<MessageModel>> loadOlderMessages(
    String chatId,
    DateTime beforeDate, {
    int limit = 20,
  }) async {
    try {
      final snapshot = await _db
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .where('createdAt', isLessThan: Timestamp.fromDate(beforeDate))
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data()))
          .toList()
          .reversed
          .toList();
    } catch (e) {
      print('Erro ao carregar mensagens antigas: $e');
      return [];
    }
  }
}
