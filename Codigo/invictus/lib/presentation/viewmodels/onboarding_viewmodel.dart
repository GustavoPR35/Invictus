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

  void clearData() {
    setAltura(0);
    setAtividadeFavorita('');
    setDiasAtividade({});
    setObjetivo('');
    setPeso(0.0);
    setPronome('');
    setSexo('');
  }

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

  int calcularIdade(DateTime dataNascimento) {
    final hoje = DateTime.now();
    int idade = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) {
      idade--;
    }
    return idade;
  }

  double _calcularTMB() {
    if (_userViewModel.user!.dataNasc == null) return 0.0;
    int idadeAtual = calcularIdade(_userViewModel.user!.dataNasc!);
    double tmb =
        (10 * _peso) +
        (6.25 * _altura) -
        (5 * idadeAtual); // Fórmula Mifflin-St Jeor
    if (_sexo.toLowerCase().startsWith('m')) {
      tmb += 5;
    } else {
      tmb -= 161;
    }
    return tmb;
  }

  int _calcularMetaCalorica(double tmb) {
    double fatorAtividade = 1.2; // Sedentário base
    int diasTreino = _diasAtividade.length;
    if (diasTreino >= 6) {
      fatorAtividade = 1.725; // Muito ativo
    } else if (diasTreino >= 4) {
      fatorAtividade = 1.55; // Moderadamente ativo
    } else if (diasTreino >= 2) {
      fatorAtividade = 1.375; // Levemente ativo
    } else {
      fatorAtividade = 1.2; // Sedentário
    }
    double gastoTotalDiario = tmb * fatorAtividade;
    if (_objetivoFitness.contains("lose_weight")) {
      return (gastoTotalDiario - 500).round(); // Déficit calórico
    } else if (_objetivoFitness.contains("hypertrophy")) {
      return (gastoTotalDiario + 300).round(); // Superávit calórico
    } else {
      return gastoTotalDiario.round(); // Manutenção
    }
  }

  Future<bool> saveOnboardingData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("Erro: nao era pra acontecer");
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final double tmb = _calcularTMB();
      final int metaCalorica = _calcularMetaCalorica(tmb);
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
        'tmb': tmb,
        'metaCalorica': metaCalorica,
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
