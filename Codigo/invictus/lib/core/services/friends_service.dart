import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/friendship_model.dart';
import 'package:invictus/core/models/user_search_result.dart';

class FriendsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Busca usuários por nome (apenas campos públicos: nome e foto)
  /// Exclui o usuário atual da busca
  Future<List<UserSearchResult>> searchUsers(
    String query,
    String currentUserId,
  ) async {
    if (query.trim().isEmpty) return [];

    try {
      final queryLower = query.trim().toLowerCase();

      // Busca todos os usuários e filtra localmente
      // Isso é mais simples e funciona sem precisar de índices especiais
      final snapshot = await _db.collection('usuarios').limit(100).get();

      final results = snapshot.docs
          .where((doc) {
            final data = doc.data();
            final nome = (data['nome'] as String?)?.toLowerCase() ?? '';
            // Filtra por nome que contém a query e não é o usuário atual
            return nome.contains(queryLower) && doc.id != currentUserId;
          })
          .map((doc) => UserSearchResult.fromMap(doc.data()))
          .take(20)
          .toList();

      print('Busca por "$query": encontrados ${results.length} usuários');
      return results;
    } catch (e) {
      print('Erro ao buscar usuários: $e');
      return [];
    }
  }

  /// Envia uma solicitação de amizade
  Future<bool> sendFriendRequest(String senderId, String receiverId) async {
    try {
      // Verifica se já existe uma solicitação entre os usuários
      final existing = await _getExistingFriendship(senderId, receiverId);
      if (existing != null) {
        print('Já existe uma solicitação de amizade entre esses usuários');
        return false;
      }

      final docRef = _db.collection('friendships').doc();
      final friendship = FriendshipModel(
        id: docRef.id,
        senderId: senderId,
        receiverId: receiverId,
        status: FriendshipStatus.pending,
        createdAt: DateTime.now(),
      );

      await docRef.set(friendship.toMap());
      return true;
    } catch (e) {
      print('Erro ao enviar solicitação de amizade: $e');
      return false;
    }
  }

  /// Aceita uma solicitação de amizade
  Future<bool> acceptFriendRequest(String friendshipId) async {
    try {
      await _db.collection('friendships').doc(friendshipId).update({
        'status': FriendshipStatus.accepted.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Erro ao aceitar solicitação: $e');
      return false;
    }
  }

  /// Recusa uma solicitação de amizade
  Future<bool> rejectFriendRequest(String friendshipId) async {
    try {
      await _db.collection('friendships').doc(friendshipId).update({
        'status': FriendshipStatus.rejected.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Erro ao recusar solicitação: $e');
      return false;
    }
  }

  /// Remove uma amizade
  Future<bool> removeFriend(String friendshipId) async {
    try {
      await _db.collection('friendships').doc(friendshipId).delete();
      return true;
    } catch (e) {
      print('Erro ao remover amigo: $e');
      return false;
    }
  }

  /// Obtém stream de solicitações de amizade pendentes recebidas
  Stream<List<FriendshipModel>> getPendingRequestsStream(String userId) {
    return _db
        .collection('friendships')
        .where('receiverId', isEqualTo: userId)
        .where('status', isEqualTo: FriendshipStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FriendshipModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Obtém stream de amigos aceitos
  Stream<List<FriendshipModel>> getFriendsStream(String userId) {
    // Precisamos fazer duas queries: uma onde o usuário é sender e outra onde é receiver
    return _db
        .collection('friendships')
        .where('status', isEqualTo: FriendshipStatus.accepted.name)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FriendshipModel.fromMap(doc.data()))
              .where(
                (friendship) =>
                    friendship.senderId == userId ||
                    friendship.receiverId == userId,
              )
              .toList(),
        );
  }

  /// Obtém dados públicos de um usuário pelo ID
  Future<UserSearchResult?> getUserPublicData(String userId) async {
    try {
      final doc = await _db.collection('usuarios').doc(userId).get();
      if (doc.exists) {
        return UserSearchResult.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar dados do usuário: $e');
      return null;
    }
  }

  /// Obtém dados públicos de múltiplos usuários
  Future<Map<String, UserSearchResult>> getUsersPublicData(
    List<String> userIds,
  ) async {
    if (userIds.isEmpty) return {};

    try {
      final Map<String, UserSearchResult> result = {};

      // Firestore limita whereIn a 10 itens, então dividimos em chunks
      final chunks = <List<String>>[];
      for (var i = 0; i < userIds.length; i += 10) {
        chunks.add(
          userIds.sublist(i, i + 10 > userIds.length ? userIds.length : i + 10),
        );
      }

      for (final chunk in chunks) {
        final snapshot = await _db
            .collection('usuarios')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        for (final doc in snapshot.docs) {
          result[doc.id] = UserSearchResult.fromMap(doc.data());
        }
      }

      return result;
    } catch (e) {
      print('Erro ao buscar dados dos usuários: $e');
      return {};
    }
  }

  /// Verifica se já existe uma amizade/solicitação entre dois usuários
  Future<FriendshipModel?> _getExistingFriendship(
    String userId1,
    String userId2,
  ) async {
    try {
      // Verifica se userId1 enviou para userId2
      var snapshot = await _db
          .collection('friendships')
          .where('senderId', isEqualTo: userId1)
          .where('receiverId', isEqualTo: userId2)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return FriendshipModel.fromMap(snapshot.docs.first.data());
      }

      // Verifica se userId2 enviou para userId1
      snapshot = await _db
          .collection('friendships')
          .where('senderId', isEqualTo: userId2)
          .where('receiverId', isEqualTo: userId1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return FriendshipModel.fromMap(snapshot.docs.first.data());
      }

      return null;
    } catch (e) {
      print('Erro ao verificar amizade existente: $e');
      return null;
    }
  }

  /// Verifica o status de amizade entre dois usuários
  Future<FriendshipStatus?> getFriendshipStatus(
    String currentUserId,
    String otherUserId,
  ) async {
    final friendship = await _getExistingFriendship(currentUserId, otherUserId);
    return friendship?.status;
  }

  /// Obtém a amizade entre dois usuários (se existir)
  Future<FriendshipModel?> getFriendship(
    String currentUserId,
    String otherUserId,
  ) async {
    return await _getExistingFriendship(currentUserId, otherUserId);
  }
}
