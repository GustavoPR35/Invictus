import 'package:flutter/material.dart';
import 'package:invictus/auth_wrapper.dart';

class LoginViewModel extends ChangeNotifier {
  String _emailDigitado = "";
  String _senhaDigitada = "";
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  void setEmail(String email) {
    _emailDigitado = email;
  }

  void setSenha(String senha) {
    _senhaDigitada = senha;
  }

  bool verificarCredenciais() {
    return _emailDigitado == "admin@admin.com" && _senhaDigitada == "12345";
  }

  Future<bool> login() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800));
    _isLoading = false;
    final success = verificarCredenciais();
    if (success) {
      setEmail("");
      setSenha("");
      isAuthenticated.value = true;
    }
    notifyListeners();
    return success;
  }
}
