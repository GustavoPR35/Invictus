import 'package:flutter/material.dart';
import 'package:invictus/auth_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Email {
  String username;
  String domain;
  Email(this.username, this.domain);

  bool validDomain() {
    switch (domain) {
      case "gmail.com":
        return true;
      case "outlook.com":
        return true;
      case "hotmail.com":
        return true;
      default:
        return false;
    }
  }

  String toString() {
    return "$username@$domain";
  }
}

class RegisterViewModel extends ChangeNotifier {
  String _nome = '';
  String _email = '';
  String _senha = '';
  String _data = '';
  String _errorMessage = '';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  void setNome(String nome) => _nome = nome;
  void setEmail(String email) => _email = email;
  void setSenha(String senha) => _senha = senha;
  void setData(String data) => _data = data;

  Future<bool> register() async {
    _isLoading = true;
    notifyListeners();
    try {
      _isLoading = false;
      List<String> partes = _email.split("@");
      if (partes.length != 2) {
        throw FirebaseAuthException(code: 'invalid-email');
      }
      Email email = Email(partes[0], partes[1]);
      if (!email.validDomain()) {
        throw FirebaseAuthException(code: 'invalid-email');
      }
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.toString(),
        password: _senha,
      );
      const bool registrationSuccessful = true;
      notifyListeners();
      return registrationSuccessful;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      if (e.code == 'weak-password') {
        _errorMessage = "A senha é muito fraca. Tente uma mais forte.";
      } else if (e.code == 'email-already-in-use') {
        _errorMessage = "Este email já foi cadastrado.";
      } else if (e.code == 'invalid-email') {
        _errorMessage = "O email fornecido não é válido.";
      } else {
        _errorMessage = "Ocorreu um erro. Tente novamente.";
      }
      notifyListeners();
      return false;
    }
  }
}
