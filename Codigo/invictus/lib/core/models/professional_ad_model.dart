import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo para anúncios de profissionais no marketplace
class ProfessionalAdModel {
  final String id;
  final String professionalId;
  final String professionalName;
  final String professionalPhoto;
  final String title;
  final String specialty; // "personal" | "nutritionist" | "both"
  final List<String> categories;
  final String description;
  final double pricePerSession;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProfessionalAdModel({
    required this.id,
    required this.professionalId,
    required this.professionalName,
    required this.professionalPhoto,
    required this.title,
    required this.specialty,
    required this.categories,
    required this.description,
    required this.pricePerSession,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'professionalId': professionalId,
      'professionalName': professionalName,
      'professionalPhoto': professionalPhoto,
      'title': title,
      'specialty': specialty,
      'categories': categories,
      'description': description,
      'pricePerSession': pricePerSession,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ProfessionalAdModel.fromMap(Map<String, dynamic> map) {
    return ProfessionalAdModel(
      id: map['id'] as String,
      professionalId: map['professionalId'] as String,
      professionalName: map['professionalName'] as String,
      professionalPhoto: map['professionalPhoto'] as String? ?? '',
      title: map['title'] as String,
      specialty: map['specialty'] as String,
      categories: List<String>.from(map['categories'] ?? []),
      description: map['description'] as String,
      pricePerSession: (map['pricePerSession'] as num).toDouble(),
      isActive: map['isActive'] as bool? ?? true,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  ProfessionalAdModel copyWith({
    String? id,
    String? professionalId,
    String? professionalName,
    String? professionalPhoto,
    String? title,
    String? specialty,
    List<String>? categories,
    String? description,
    double? pricePerSession,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfessionalAdModel(
      id: id ?? this.id,
      professionalId: professionalId ?? this.professionalId,
      professionalName: professionalName ?? this.professionalName,
      professionalPhoto: professionalPhoto ?? this.professionalPhoto,
      title: title ?? this.title,
      specialty: specialty ?? this.specialty,
      categories: categories ?? this.categories,
      description: description ?? this.description,
      pricePerSession: pricePerSession ?? this.pricePerSession,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get specialtyDisplay {
    switch (specialty) {
      case 'personal':
        return 'Personal Trainer';
      case 'nutritionist':
        return 'Nutricionista';
      case 'both':
        return 'Personal & Nutricionista';
      default:
        return specialty;
    }
  }

  String get priceDisplay => 'R\$ ${pricePerSession.toStringAsFixed(2)}/sessão';
}
