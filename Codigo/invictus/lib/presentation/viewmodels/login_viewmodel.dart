import 'package:flutter/material.dart';
import 'package:invictus/auth_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  Future<bool> login() async {
    _isLoading = true;
    notifyListeners();
    var userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: _emailDigitado,
      password: _senhaDigitada,
    );
    print(userCredential);
    _isLoading = false;
    final success = userCredential.user != null;
    if (success) {
      setEmail("");
      setSenha("");
      isAuthenticated.value = true;
    }
    notifyListeners();
    return success;
  }
}
