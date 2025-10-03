import 'package:flutter/material.dart';

class OnboardingViewModel extends ChangeNotifier {
  String _nomeCompleto = '';
  int _idade = 0;
  String _objetivoFitness = '';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String get nomeCompleto => _nomeCompleto;
  void setNomeCompleto(String nome) {
    _nomeCompleto = nome;
  }

  void setIdade(String idade) {
    _idade = int.tryParse(idade) ?? 0;
  }

  void setObjetivo(String objetivo) {
    _objetivoFitness = objetivo;
  }

  Future<bool> saveOnboardingData() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(
      const Duration(seconds: 1),
    ); // simulando tempo de resposta api
    _isLoading = false;
    notifyListeners();
    return true;
  }
}
