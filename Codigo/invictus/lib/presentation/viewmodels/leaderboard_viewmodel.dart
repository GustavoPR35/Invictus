import 'package:flutter/material.dart';
import 'package:invictus/core/models/leaderboard_entry.dart';
import 'package:invictus/core/services/leaderboard_service.dart';

class LeaderboardViewModel extends ChangeNotifier {
  final LeaderboardService _leaderboardService;

  String? _currentUserId;

  // Estado do leaderboard
  List<LeaderboardEntry> _entries = [];
  List<LeaderboardEntry> get entries => _entries;

  // Período selecionado
  LeaderboardPeriod _selectedPeriod = LeaderboardPeriod.weekly;
  LeaderboardPeriod get selectedPeriod => _selectedPeriod;

  // Estados de loading/erro
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Getters úteis
  List<LeaderboardEntry> get topThree => _entries.take(3).toList();
  List<LeaderboardEntry> get restOfList => _entries.skip(3).toList();

  void clearData() {
    _entries = [];
  }

  int? get currentUserPosition {
    final index = _entries.indexWhere((e) => e.isCurrentUser);
    return index >= 0 ? index + 1 : null;
  }

  LeaderboardEntry? get currentUserEntry {
    try {
      return _entries.firstWhere((e) => e.isCurrentUser);
    } catch (_) {
      return null;
    }
  }

  LeaderboardViewModel(this._leaderboardService);

  /// Inicializa o ViewModel com o ID do usuário atual
  /// Sempre recarrega os dados para garantir que estão atualizados
  void initialize(String userId) {
    _currentUserId = userId;
    loadLeaderboard();
  }

  /// Carrega o leaderboard
  Future<void> loadLeaderboard() async {
    if (_currentUserId == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _entries = await _leaderboardService.getLeaderboard(
        currentUserId: _currentUserId!,
        period: _selectedPeriod,
      );
    } catch (e) {
      _error = 'Erro ao carregar o leaderboard';
      _entries = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Altera o período selecionado e recarrega
  Future<void> changePeriod(LeaderboardPeriod period) async {
    if (_selectedPeriod == period) return;

    _selectedPeriod = period;
    notifyListeners();

    await loadLeaderboard();
  }

  /// Atualiza o leaderboard (pull-to-refresh)
  Future<void> refresh() async {
    await loadLeaderboard();
  }

  /// Limpa erro
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
