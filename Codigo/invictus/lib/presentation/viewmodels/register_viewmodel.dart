import 'package:flutter/material.dart';
import 'package:invictus/auth_wrapper.dart';

class RegisterViewModel extends ChangeNotifier {
  String _nome = '';
  String _email = '';
  String _senha = '';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  void setNome(String nome) => _nome = nome;
  void setEmail(String email) => _email = email;
  void setSenha(String senha) => _senha = senha;

  Future<bool> register() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    const bool registrationSuccessful = true;
    _isLoading = false;
    notifyListeners();
    return registrationSuccessful;
  }
}
