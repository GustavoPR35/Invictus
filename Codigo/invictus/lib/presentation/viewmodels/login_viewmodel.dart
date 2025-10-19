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
    try {
      var userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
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
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      print("Erro no auth: ${e}");
      notifyListeners();
      return false;
    }
  }
}
