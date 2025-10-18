import 'package:flutter/material.dart';
import 'package:invictus/auth_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterViewModel extends ChangeNotifier {
  String _nome = '';
  String _email = '';
  String _senha = '';
  String _data = '';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  void setNome(String nome) => _nome = nome;
  void setEmail(String email) => _email = email;
  void setSenha(String senha) => _senha = senha;
  void setData(String data) => _data = data;

  Future<bool> register() async {
    _isLoading = true;
    notifyListeners();
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: _email,
      password: _senha,
    );
    const bool registrationSuccessful = true;
    _isLoading = false;
    notifyListeners();
    return registrationSuccessful;
  }
}
