import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:invictus/core/models/user_model.dart';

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
  DateTime? _data;
  String _errorMessage = '';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  void setNome(String nome) => _nome = nome;
  void setEmail(String email) => _email = email;
  void setSenha(String senha) => _senha = senha;
  void setData(DateTime data) => _data = data;

  Future<bool> register() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      List<String> partes = _email.split("@");
      if (partes.length != 2) {
        throw FirebaseAuthException(code: 'invalid-email');
      }
      Email email = Email(partes[0], partes[1]);
      if (!email.validDomain()) {
        throw FirebaseAuthException(code: 'invalid-email');
      }
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.toString(),
            password: _senha,
          );
      User? user = userCredential.user;
      if (user != null) {
        UserModel newUser = UserModel(
          uid: user.uid,
          email: _email,
          nome: _nome,
          dataNasc: _data,
        );
        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(user.uid)
            .set(newUser.toMap());
      }
      return true;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'weak-password':
          _errorMessage = "A senha é muito fraca. Tente uma mais forte.";
        case 'email-already-in-use':
          _errorMessage = "Este email já foi cadastrado.";
        case 'invalid-email':
          _errorMessage = "O email fornecido não é válido.";
        default:
          _errorMessage = "Ocorreu um erro. Tente novamente.";
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
