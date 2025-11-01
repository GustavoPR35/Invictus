import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';

class OnboardingViewModel extends ChangeNotifier {
  UserViewModel _userViewModel;
  OnboardingViewModel(this._userViewModel);
  void updateUserViewModel(UserViewModel newVM) {
    _userViewModel = newVM;
  }

  String _objetivoFitness = '';
  double _peso = 0.0;
  int _altura = 0;
  String _pronome = '';
  String _sexo = '';
  Set<String> _diasAtividade = {};
  String _atividadeFavorita = '';
  bool _isLoading = false;
  String get objetivoFitness => _objetivoFitness;
  double get peso => _peso;
  int get altura => _altura;
  String get pronome => _pronome;
  String get sexo => _sexo;
  Set<String> get diasAtividade => _diasAtividade;
  String get atividadeFavorita => _atividadeFavorita;
  bool get isLoading => _isLoading;

  void setObjetivo(String? objetivo) {
    if (objetivo != null) {
      _objetivoFitness = objetivo;
    }
  }

  void setPeso(double? peso) {
    if (peso != null) {
      _peso = peso;
    }
  }

  void setAltura(int? altura) {
    if (altura != null) {
      _altura = altura;
    }
  }

  void setPronome(String? pronome) {
    if (pronome != null) {
      _pronome = pronome;
    }
  }

  void setSexo(String? sexo) {
    if (sexo != null) {
      _sexo = sexo;
    }
  }

  void setDiasAtividade(Set<String>? diasAtividade) {
    if (diasAtividade != null && diasAtividade.isNotEmpty) {
      _diasAtividade = diasAtividade;
    }
  }

  void setAtividadeFavorita(String? atividadeFavorita) {
    if (atividadeFavorita != null && atividadeFavorita.isNotEmpty) {
      _atividadeFavorita = atividadeFavorita;
    }
  }

  Future<bool> saveOnboardingData() async {
    _isLoading = true;
    notifyListeners();
    try {
      print("salvando onboarding");
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("Erro: nao era pra acontecer");
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final userDocRef = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid);
      final dataToSave = {
        'objetivo': objetivoFitness,
        'peso': peso,
        'altura': altura,
        'pronome': pronome,
        'sexo': sexo,
        'diasAtividade': diasAtividade.toList(),
        'atividadeFavorita': atividadeFavorita,
        'onboardingComplete': true,
      };
      await userDocRef.update(dataToSave);
      print("Dados salvos. Atualizando o UserViewModel...");
      await _userViewModel.loadUserData();
      print("UserViewModel atualizado.");
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print("Erro ao salvar dados do onboarding: $e");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
