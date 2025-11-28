import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LoginResult { success, needsOnboarding, failed }

class LoginViewModel extends ChangeNotifier {
  String _emailDigitado = "";
  String _senhaDigitada = "";
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  void clearData() {
    setEmail("");
    setSenha("");
  }

  void setEmail(String email) {
    _emailDigitado = email;
  }

  void setSenha(String senha) {
    _senhaDigitada = senha;
  }

  Future<LoginResult> login(bool rememberMe) async {
    _isLoading = true;
    notifyListeners();
    try {
      var userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: _emailDigitado,
            password: _senhaDigitada,
          );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('rememberMe', rememberMe);
      final user = userCredential.user;
      _isLoading = false;
      bool onboardingCompleto = false;
      if (user != null) {
        final docRef = FirebaseFirestore.instance
            .collection('usuarios')
            .doc(user.uid);
        final docSnap = await docRef.get();
        if (docSnap.exists) {
          final data = docSnap.data();
          if (data != null) {
            onboardingCompleto = data['onboardingComplete'];
          }
        }
        setEmail("");
        setSenha("");
      }
      notifyListeners();
      return onboardingCompleto
          ? LoginResult.success
          : LoginResult.needsOnboarding;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      print("Erro no auth: ${e}");
      notifyListeners();
      return LoginResult.failed;
    }
  }
}
