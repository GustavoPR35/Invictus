/// Modelo para uma entrada no leaderboard
/// Contém informações do usuário e suas métricas de atividade
class LeaderboardEntry {
  final String oderId;
  final String nome;
  final String? profilePicUrl;
  final int workoutOnlyDays; // Dias com apenas treino (sem dieta)
  final int dietOnlyDays; // Dias com apenas dieta (sem treino)
  final int completeDays; // Dias com treino E dieta
  final int totalScore; // Pontuação calculada
  final int currentStreak; // Sequência atual de dias consecutivos
  final bool isCurrentUser; // Indica se é o usuário logado

  LeaderboardEntry({
    required this.oderId,
    required this.nome,
    this.profilePicUrl,
    required this.workoutOnlyDays,
    required this.dietOnlyDays,
    required this.completeDays,
    required this.totalScore,
    required this.currentStreak,
    this.isCurrentUser = false,
  });

  // Getters para compatibilidade
  int get workoutDays => workoutOnlyDays + completeDays;
  int get dietDays => dietOnlyDays + completeDays;

  /// Calcula a pontuação baseada nas métricas
  /// - Dia com apenas treino = 4 pontos
  /// - Dia com apenas dieta = 4 pontos
  /// - Dia completo (treino + dieta) = 10 pontos
  /// - Bônus por streak = +2 pontos (apenas se streak > 1)
  static int calculateScore({
    required int workoutOnlyDays,
    required int dietOnlyDays,
    required int completeDays,
    required int currentStreak,
  }) {
    // Bônus de streak só é aplicado se o usuário estiver ativo por mais de 1 dia consecutivo
    final streakBonus = currentStreak > 1 ? 2 : 0;
    return (workoutOnlyDays * 4) +
        (dietOnlyDays * 4) +
        (completeDays * 10) +
        streakBonus;
  }

  factory LeaderboardEntry.fromData({
    required String oderId,
    required String nome,
    String? profilePicUrl,
    required int workoutOnlyDays,
    required int dietOnlyDays,
    required int completeDays,
    required int currentStreak,
    bool isCurrentUser = false,
  }) {
    final score = calculateScore(
      workoutOnlyDays: workoutOnlyDays,
      dietOnlyDays: dietOnlyDays,
      completeDays: completeDays,
      currentStreak: currentStreak,
    );

    return LeaderboardEntry(
      oderId: oderId,
      nome: nome,
      profilePicUrl: profilePicUrl,
      workoutOnlyDays: workoutOnlyDays,
      dietOnlyDays: dietOnlyDays,
      completeDays: completeDays,
      totalScore: score,
      currentStreak: currentStreak,
      isCurrentUser: isCurrentUser,
    );
  }

  LeaderboardEntry copyWith({
    String? oderId,
    String? nome,
    String? profilePicUrl,
    int? workoutOnlyDays,
    int? dietOnlyDays,
    int? completeDays,
    int? totalScore,
    int? currentStreak,
    bool? isCurrentUser,
  }) {
    return LeaderboardEntry(
      oderId: oderId ?? this.oderId,
      nome: nome ?? this.nome,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      workoutOnlyDays: workoutOnlyDays ?? this.workoutOnlyDays,
      dietOnlyDays: dietOnlyDays ?? this.dietOnlyDays,
      completeDays: completeDays ?? this.completeDays,
      totalScore: totalScore ?? this.totalScore,
      currentStreak: currentStreak ?? this.currentStreak,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }

  @override
  String toString() {
    return 'LeaderboardEntry(oderId: $oderId, nome: $nome, score: $totalScore, streak: $currentStreak)';
  }
}

/// Enum para período do leaderboard
enum LeaderboardPeriod { weekly, monthly }

extension LeaderboardPeriodExtension on LeaderboardPeriod {
  String get label {
    switch (this) {
      case LeaderboardPeriod.weekly:
        return 'Semanal';
      case LeaderboardPeriod.monthly:
        return 'Mensal';
    }
  }

  int get days {
    switch (this) {
      case LeaderboardPeriod.weekly:
        return 7;
      case LeaderboardPeriod.monthly:
        return 30;
    }
  }
}
