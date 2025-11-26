import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:invictus/core/enums/streak_type.dart';
import 'package:invictus/core/enums/user_role.dart';
import 'package:invictus/core/models/user_model.dart';
import 'package:invictus/core/services/daily_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DashboardMode { personal, professional }

class UserViewModel extends ChangeNotifier {
  final DailyService _dailyService;
  UserViewModel(this._dailyService) {
    fetchUserStreaks();
  }
  Map<String, StreakType> _streakMap = {};
  Map<String, StreakType> get streakMap => _streakMap;
  UserModel? _user;
  UserModel? get user => _user;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  DashboardMode _currentDashboardMode = DashboardMode.personal;
  DashboardMode get currentDashboardMode => _currentDashboardMode;
  bool get canSwitchToProfessional => user?.isProfessional ?? false;

  void setDashboardMode(DashboardMode mode) {
    _currentDashboardMode = mode;
    notifyListeners();
  }

  Future<void> updateProfessionalData({
    required UserRole role,
    required String registroProfissional,
    required String tipoRegistro,
  }) async {
    if (_user == null) return;
    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(_user!.uid)
        .update({
          'role': role.id,
          'dadosProfissionais.$tipoRegistro': registroProfissional,
        });
    await loadUserData();
    notifyListeners();
  }

  Future<void> removeProfessionalRole({
    required String tipoProfissional,
  }) async {
    if (_user == null) return;
    UserRole novaRole = UserRole.common;
    String campoParaRemover = '';
    if (tipoProfissional == 'personal') {
      campoParaRemover = 'CREF';
      novaRole = (_user!.role == UserRole.all)
          ? UserRole.nutritionist
          : UserRole.common;
    } else if (tipoProfissional == 'nutri') {
      campoParaRemover = 'CRN';
      novaRole = (_user!.role == UserRole.all)
          ? UserRole.personal
          : UserRole.common;
    }
    if (novaRole == UserRole.common) {
      setDashboardMode(DashboardMode.personal);
    }
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_user!.uid)
          .update({
            'role': novaRole.id,
            'dadosProfissionais.$campoParaRemover': FieldValue.delete(),
          });
      await loadUserData();
      notifyListeners();
    } catch (e) {
      print("Erro ao remover vínculo profissional: $e");
      rethrow;
    }
  }

  Future<void> fetchUserStreaks() async {
    if (_user == null) return;
    final rawStreaks = await _dailyService.getMonthStreaks(_user!.uid);
    _streakMap.clear();
    rawStreaks.forEach((date, status) {
      bool diet = status['hasDiet'] == true;
      bool workout = status['hasWorkout'] == true;
      if (diet && workout) {
        _streakMap[date] = StreakType.golden;
      } else if (diet) {
        _streakMap[date] = StreakType.diet;
      } else if (workout) {
        _streakMap[date] = StreakType.workout;
      } else {
        _streakMap[date] = StreakType.none;
      }
    });
    notifyListeners();
  }

  StreakType getStreakForDate(DateTime date) {
    String dateKey =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    return _streakMap[dateKey] ?? StreakType.none;
  }

  Future<void> loadUserData() async {
    _isLoading = true;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }
    try {
      final docSnap = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();

      if (docSnap.exists) {
        _user = UserModel.fromMap(docSnap.data() as Map<String, dynamic>);
        await fetchUserStreaks();
        notifyListeners();
      }
    } catch (e) {
      print("Erro ao carregar dados do usuário: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearUserData() async {
    try {
      _user = null;
      notifyListeners();
    } catch (e) {
      print("Erro ao fazer logout: $e");
    }
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('rememberMe');
      _user = null;
      notifyListeners();
    } catch (e) {
      print("Erro ao fazer logout: $e");
    }
  }
}
