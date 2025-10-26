import 'package:flutter/material.dart';

class OnboardingViewModel extends ChangeNotifier {
  String _objetivoFitness = '';
  double _peso = 0.0;
  int _altura = 0;
  String _pronome = '';
  String _sexo = '';
  bool _isLoading = false;
  String get objetivoFitness => _objetivoFitness;
  double get peso => _peso;
  int get altura => _altura;
  String get pronome => _pronome;
  String get sexo => _sexo;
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
