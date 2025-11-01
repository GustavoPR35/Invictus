import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserViewModel extends ChangeNotifier {
  UserModel? _user;
  UserModel? get user => _user;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadUserData() async {
    _isLoading = true;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print("achou nada");
      _isLoading = false;
      notifyListeners();
      return;
    } // Não há usuário para carregar

    try {
      print("encontrei pegando");
      final docSnap = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();

      if (docSnap.exists) {
        print("existe sim");
        _user = UserModel.fromMap(docSnap.data() as Map<String, dynamic>);
        notifyListeners();
      }
    } catch (e) {
      print("Erro ao carregar dados do usuário: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearUserData() async {
    try {
      _user = null;
      notifyListeners();
    } catch (e) {
      print("Erro ao fazer logout: $e");
    }
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('rememberMe');
      _user = null;
      notifyListeners();
    } catch (e) {
      print("Erro ao fazer logout: $e");
    }
  }
}
