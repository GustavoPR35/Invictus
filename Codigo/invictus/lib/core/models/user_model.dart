import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/enums/user_role.dart';

const String DEFAULT_PROFILE_URL =
    "https://firebasestorage.googleapis.com/v0/b/invictus-app-ti4.firebasestorage.app/o/placeholders%2Fdefault_avatar.png?alt=media&token=9374ee50-b366-4e91-a38f-cb443e08bc57";

class UserModel {
  final String uid;
  final String email;
  final String nome;
  final String? objetivo;
  final double? peso;
  final int? altura;
  final String? pronome;
  final String? sexo;
  final Set<String>? diasAtividade;
  final String? atividadeFavorita;
  final bool onboardingComplete;
  final DateTime? dataNasc;
  final double? tmb;
  final int? metaCalorica;
  final DateTime? dataCriacao;
  final String profilePicUrl;
  final UserRole role;

  UserModel({
    required this.uid,
    required this.email,
    required this.nome,
    this.onboardingComplete = false,
    this.objetivo,
    this.peso,
    this.altura,
    this.pronome,
    this.sexo,
    this.diasAtividade,
    this.atividadeFavorita,
    this.dataNasc,
    this.tmb,
    this.metaCalorica,
    this.dataCriacao,
    this.profilePicUrl = DEFAULT_PROFILE_URL,
    this.role = UserRole.common,
  });

  bool get isProfessional => role != UserRole.common;

  bool get isPersonalTrainer =>
      role == UserRole.personal || role == UserRole.all;

  bool get isNutritionist =>
      role == UserRole.nutritionist || role == UserRole.all;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'email': email,
      'nome': nome,
      'objetivo': objetivo,
      'peso': peso,
      'altura': altura,
      'pronome': pronome,
      'sexo': sexo,
      'diasAtividade': diasAtividade?.toList(),
      'atividadeFavorita': atividadeFavorita,
      'onboardingComplete': onboardingComplete,
      'dataNasc': dataNasc,
      'tmb': tmb,
      'metaCalorica': metaCalorica,
      'dataCriacao': dataCriacao != null
          ? Timestamp.fromDate(dataCriacao!)
          : FieldValue.serverTimestamp(),
      'profilePicUrl': profilePicUrl,
      'role': role.id,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    Set<String>? dias;
    if (map['diasAtividade'] != null) {
      dias = Set<String>.from(map['diasAtividade'] as List<dynamic>);
    }
    DateTime? dataNasc;
    if (map['dataNasc'] != null) {
      dataNasc = (map['dataNasc'] as Timestamp).toDate();
    }
    DateTime? dataCriacao;
    if (map['dataCriacao'] != null) {
      dataCriacao = (map['dataCriacao'] as Timestamp).toDate();
    }
    return UserModel(
      uid: map['uid'] as String,
      email: map['email'] as String,
      nome: map['nome'] as String,
      objetivo: map['objetivo'] as String?,
      peso: (map['peso'] as num?)?.toDouble(),
      altura: (map['altura'] as num?)?.toInt(),
      pronome: map['pronome'] as String?,
      sexo: map['sexo'] as String?,
      diasAtividade: dias,
      atividadeFavorita: map['atividadeFavorita'] as String?,
      onboardingComplete: map['onboardingComplete'] as bool? ?? false,
      dataNasc: dataNasc,
      tmb: (map['tmb'] as num?)?.toDouble(),
      metaCalorica: (map['metaCalorica'] as num?)?.toInt(),
      dataCriacao: dataCriacao,
      profilePicUrl: map['profilePicUrl'] as String,
      role: UserRole.fromId(map['role'] ?? 0),
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? nome,
    String? objetivo,
    double? peso,
    int? altura,
    String? pronome,
    String? sexo,
    Set<String>? diasAtividade,
    String? atividadeFavorita,
    bool? onboardingComplete,
    DateTime? dataNasc,
    double? tmb,
    int? metaCalorica,
    DateTime? dataCriacao,
    String? profilePicUrl,
    UserRole? role,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      nome: nome ?? this.nome,
      objetivo: objetivo ?? this.objetivo,
      peso: peso ?? this.peso,
      altura: altura ?? this.altura,
      pronome: pronome ?? this.pronome,
      sexo: sexo ?? this.sexo,
      diasAtividade: diasAtividade ?? this.diasAtividade,
      atividadeFavorita: atividadeFavorita ?? this.atividadeFavorita,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      dataNasc: dataNasc ?? this.dataNasc,
      tmb: tmb ?? this.tmb,
      metaCalorica: metaCalorica ?? this.metaCalorica,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      role: role ?? this.role,
    );
  }

  @override
  String toString() {
    return '''UserModel(
      uid: $uid,
      email: $email,
      nome: $nome,
      objetivo: $objetivo,
      peso: $peso,
      altura: $altura,
      pronome: $pronome,
      sexo: $sexo,
      diasAtividade: $diasAtividade,
      atividadeFavorita: $atividadeFavorita,
      onboardingComplete: $onboardingComplete,
      dataNasc: $dataNasc,
      dataCriacao: $dataCriacao,
      profilePicUrl: $profilePicUrl,
      role: $role
    )''';
  }
}
