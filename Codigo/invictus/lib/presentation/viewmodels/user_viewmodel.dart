import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  bool _isAuthCheckComplete = false;
  bool get isAuthCheckComplete => _isAuthCheckComplete;
  DashboardMode _currentDashboardMode = DashboardMode.personal;
  DashboardMode get currentDashboardMode => _currentDashboardMode;
  bool get canSwitchToProfessional => user?.isProfessional ?? false;

  void setDashboardMode(DashboardMode mode) {
    _currentDashboardMode = mode;
    notifyListeners();
  }

  Future<void> pickImageOnly(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 100,
      );
      if (image != null) {
        _isLoading = true;
        notifyListeners();
        if (FirebaseAuth.instance.currentUser == null) {
          try {
            await FirebaseAuth.instance
                .authStateChanges()
                .firstWhere((user) => user != null)
                .timeout(const Duration(seconds: 10));
          } catch (e) {
            _isLoading = false;
            notifyListeners();
            return;
          }
        }
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await _uploadProfilePicture(File(image.path));
        }
      }
    } catch (e) {
      print("[ERROR] - userViewModel, pickImageOnly: $e");
    }
  }

  int _calcularIdade(DateTime dataNascimento) {
    final hoje = DateTime.now();
    int idade = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) {
      idade--;
    }
    return idade;
  }

  double _calcularTMB(UserModel u) {
    if (u.peso == null ||
        u.altura == null ||
        u.dataNasc == null ||
        u.sexo == null) {
      return 0.0;
    }
    int idade = _calcularIdade(u.dataNasc!);
    double tmb =
        (10 * u.peso!) +
        (6.25 * u.altura!) -
        (5 * idade); // Fórmula Mifflin-St Jeor
    if (u.sexo!.toLowerCase().startsWith('m')) {
      tmb += 5;
    } else {
      tmb -= 161;
    }
    return tmb;
  }

  int _calcularMetaCalorica(UserModel u, double tmb) {
    if (u.diasAtividade == null || u.objetivo == null) return tmb.round();
    double fatorAtividade = 1.2;
    int diasTreino = u.diasAtividade!.length;
    if (diasTreino >= 6)
      fatorAtividade = 1.725; // Muito ativo
    else if (diasTreino >= 4)
      fatorAtividade = 1.55; // Moderadamente ativo
    else if (diasTreino >= 2)
      fatorAtividade = 1.375; // Levemente ativo
    else
      fatorAtividade = 1.2; // Sedentário

    double gastoTotalDiario = tmb * fatorAtividade;
    if (u.objetivo!.contains("lose_weight")) {
      return (gastoTotalDiario - 500).round(); // Déficit calórico
    } else if (u.objetivo!.contains("hypertrophy")) {
      return (gastoTotalDiario + 300).round(); // Superávit calórico
    } else {
      return gastoTotalDiario.round(); // Manutenção
    }
  }

  Future<void> _uploadProfilePicture(File imageFile) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_pics')
          .child('${user.uid}.jpg');
      await storageRef.putFile(imageFile);
      final String downloadUrl = await storageRef.getDownloadURL();
      print("☁️ Upload concluído: $downloadUrl");
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .update({'profilePicUrl': downloadUrl});
      if (_user != null) {
        _user = _user!.copyWith(profilePicUrl: downloadUrl);
      } else {
        await loadUserData();
      }
    } catch (e) {
      print("🔥 Erro no Upload/Firestore: $e");
      rethrow;
    }
  }

  Future<void> removeProfilePicture() async {
    final currentUser = _user;
    if (currentUser == null) return;
    if (currentUser.profilePicUrl == DEFAULT_PROFILE_URL) return;
    try {
      _isLoading = true;
      notifyListeners();

      try {
        await FirebaseStorage.instance
            .ref()
            .child('profile_pics/${currentUser.uid}.jpg')
            .delete();
      } catch (e) {
        print("Erro ao deletar arquivo antigo (não crítico): $e");
      }
      final updatedUser = currentUser.copyWith(
        profilePicUrl: DEFAULT_PROFILE_URL,
      );
      await updateUserData(user: updatedUser);
    } catch (e) {
      print("Erro ao remover foto: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserData({required UserModel user}) async {
    if (_user == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      double novoTmb = _calcularTMB(user);
      int novaMeta = _calcularMetaCalorica(user, novoTmb);
      UserModel finalUser = user.copyWith(tmb: novoTmb, metaCalorica: novaMeta);
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(_user!.uid)
          .update(finalUser.toMap());
      await loadUserData();
    } catch (e) {
      print("Erro ao atualizar dados do usuário: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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

  Future<void> loadUserData({String? targetUid}) async {
    _isLoading = true;
    final uid = targetUid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }
    try {
      final docSnap = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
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
      _streakMap = {};
      notifyListeners();
    } catch (e) {
      print("Erro ao fazer logout: $e");
    }
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      await clearUserData();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('rememberMe');
      _user = null;
      _isAuthCheckComplete = true;
      notifyListeners();
    } catch (e) {
      print("Erro ao fazer logout: $e");
    }
  }
}
