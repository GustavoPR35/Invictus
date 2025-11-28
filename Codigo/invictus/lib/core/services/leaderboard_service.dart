import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:invictus/core/models/leaderboard_entry.dart';
import 'package:invictus/core/models/friendship_model.dart';
import 'package:invictus/core/services/friends_service.dart';

class LeaderboardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FriendsService _friendsService;

  LeaderboardService(this._friendsService);

  /// Obtém o leaderboard dos amigos do usuário
  Future<List<LeaderboardEntry>> getLeaderboard({
    required String currentUserId,
    required LeaderboardPeriod period,
  }) async {
    try {
      // 1. Buscar lista de amigos aceitos
      final friendships = await _getFriendships(currentUserId);

      // 2. Extrair IDs dos amigos
      final friendIds = friendships
          .map((f) => f.getOtherUserId(currentUserId))
          .toList();

      // 3. Adicionar o próprio usuário à lista
      final allUserIds = [currentUserId, ...friendIds];

      // 4. Buscar dados públicos dos usuários
      final usersData = await _friendsService.getUsersPublicData(allUserIds);

      // 5. Buscar dados do usuário atual também
      final currentUserData = await _friendsService.getUserPublicData(
        currentUserId,
      );
      if (currentUserData != null) {
        usersData[currentUserId] = currentUserData;
      }

      // 6. Calcular métricas para cada usuário
      final entries = <LeaderboardEntry>[];
      final dateRange = _getDateRange(period);

      for (final oderId in allUserIds) {
        final userData = usersData[oderId];

        // Se não encontrou dados do usuário, busca diretamente
        String nome = userData?.nome ?? 'Usuário';
        String? profilePicUrl = userData?.profilePicUrl;

        if (userData == null) {
          // Tenta buscar dados diretamente do Firestore
          try {
            final userDoc = await _db.collection('usuarios').doc(oderId).get();
            if (userDoc.exists) {
              final data = userDoc.data()!;
              nome = data['nome'] as String? ?? 'Usuário';
              profilePicUrl = data['profilePicUrl'] as String?;
            }
          } catch (e) {
            print('Erro ao buscar dados do usuário $oderId: $e');
          }
        }

        final metrics = await _getUserMetrics(oderId, dateRange);

        final entry = LeaderboardEntry.fromData(
          oderId: oderId,
          nome: nome,
          profilePicUrl: profilePicUrl,
          workoutOnlyDays: metrics['workoutOnlyDays'] ?? 0,
          dietOnlyDays: metrics['dietOnlyDays'] ?? 0,
          completeDays: metrics['completeDays'] ?? 0,
          currentStreak: metrics['currentStreak'] ?? 0,
          isCurrentUser: oderId == currentUserId,
        );

        entries.add(entry);
      }

      // 7. Ordenar por pontuação (maior primeiro)
      entries.sort((a, b) => b.totalScore.compareTo(a.totalScore));

      return entries;
    } catch (e) {
      print('Erro ao buscar leaderboard: $e');
      return [];
    }
  }

  /// Busca as amizades aceitas do usuário
  Future<List<FriendshipModel>> _getFriendships(String userId) async {
    try {
      final snapshot = await _db
          .collection('friendships')
          .where('status', isEqualTo: FriendshipStatus.accepted.name)
          .get();

      return snapshot.docs
          .map((doc) => FriendshipModel.fromMap(doc.data()))
          .where((f) => f.senderId == userId || f.receiverId == userId)
          .toList();
    } catch (e) {
      print('Erro ao buscar amizades: $e');
      return [];
    }
  }

  /// Retorna o intervalo de datas para o período selecionado
  List<String> _getDateRange(LeaderboardPeriod period) {
    final dates = <String>[];
    final now = DateTime.now();
    final dateFormat = DateFormat('yyyy-MM-dd');

    for (int i = 0; i < period.days; i++) {
      final date = now.subtract(Duration(days: i));
      dates.add(dateFormat.format(date));
    }

    return dates;
  }

  /// Calcula as métricas de um usuário no período
  /// - workoutOnlyDays: dias com apenas treino (sem dieta)
  /// - dietOnlyDays: dias com apenas dieta (sem treino)
  /// - completeDays: dias com treino E dieta
  Future<Map<String, int>> _getUserMetrics(
    String userId,
    List<String> dates,
  ) async {
    int workoutOnlyDays = 0;
    int dietOnlyDays = 0;
    int completeDays = 0;
    int currentStreak = 0;
    bool streakBroken = false;

    try {
      // Busca todos os daily_logs do usuário
      final logsSnapshot = await _db
          .collection('usuarios')
          .doc(userId)
          .collection('daily_logs')
          .get();

      // Cria um mapa para acesso rápido
      final logsMap = <String, Map<String, dynamic>>{};
      for (final doc in logsSnapshot.docs) {
        logsMap[doc.id] = doc.data();
      }

      print(
        'Leaderboard - User $userId: ${logsSnapshot.docs.length} logs encontrados',
      );
      print('Leaderboard - Datas do período: ${dates.take(3)}...');

      // Itera pelas datas do período
      for (int i = 0; i < dates.length; i++) {
        final date = dates[i];
        final log = logsMap[date];

        if (log != null) {
          final hasWorkout = log['hasWorkout'] == true;
          final hasDiet = log['hasDiet'] == true;

          // Categoriza o dia
          if (hasWorkout && hasDiet) {
            completeDays++; // Dia completo = 10 pts
          } else if (hasWorkout) {
            workoutOnlyDays++; // Apenas treino = 4 pts
          } else if (hasDiet) {
            dietOnlyDays++; // Apenas dieta = 4 pts
          }

          // Calcula streak (sequência de dias com atividade)
          if (!streakBroken && (hasWorkout || hasDiet)) {
            currentStreak++;
          } else if (!hasWorkout && !hasDiet) {
            streakBroken = true;
          }
        } else {
          streakBroken = true;
        }
      }

      print(
        'Leaderboard - User $userId: workoutOnly=$workoutOnlyDays, dietOnly=$dietOnlyDays, complete=$completeDays, streak=$currentStreak',
      );
    } catch (e) {
      print('Erro ao buscar métricas do usuário $userId: $e');
    }

    return {
      'workoutOnlyDays': workoutOnlyDays,
      'dietOnlyDays': dietOnlyDays,
      'completeDays': completeDays,
      'currentStreak': currentStreak,
    };
  }
}
