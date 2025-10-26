import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserViewModel extends ChangeNotifier {
  String? _nome;
  String? _email;
  String? _objetivo;
  double? _peso;
  int? _altura;
  String? _pronome;
  String? _sexo;
  Set<String>? _diasAtividade;
  String? _atividadeFavorita;
  DateTime? _dataNascimento;
  String? get nome => _nome;
  String? get email => _email;
  String? get objetivo => _objetivo;
  double? get peso => _peso;
  int? get altura => _altura;
  String? get pronome => _pronome;
  String? get sexo => _sexo;
  Set<String>? get diasAtividade => _diasAtividade;
  String? get atividadeFavorita => _atividadeFavorita;
  DateTime? get dataNascimento => _dataNascimento;

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return; // Não há usuário para carregar

    try {
      final docSnap = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();

      if (docSnap.exists) {
        final data = docSnap.data() as Map<String, dynamic>;
        _nome = data['nome'];
        _email = data['email'];
        _objetivo = data['objetivo'];
        _peso = data['peso'];
        _altura = data['altura'];
        _pronome = data['pronome'];
        _sexo = data['sexo'];
        final List<dynamic>? diasDoBanco =
            data['diasAtividade'] as List<dynamic>?;
        if (diasDoBanco != null) {
          _diasAtividade = Set<String>.from(diasDoBanco);
        } else {
          _diasAtividade = {};
        }
        final Timestamp dataDoBanco = data['dataNasc'];
        _atividadeFavorita = data['atividadeFavorita'];
        _dataNascimento = dataDoBanco.toDate();
        notifyListeners();
      }
    } catch (e) {
      print("Erro ao carregar dados do usuário: $e");
    }
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('rememberMe');
      _nome = null;
      _email = null;
      _objetivo = null;
      _peso = null;
      _altura = null;
      _pronome = null;
      _sexo = null;
      _diasAtividade = null;
      _atividadeFavorita = null;
      _dataNascimento = null;
      notifyListeners();
    } catch (e) {
      print("Erro ao fazer logout: $e");
    }
  }
}
