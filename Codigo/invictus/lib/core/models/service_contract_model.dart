import 'package:cloud_firestore/cloud_firestore.dart';

/// Status possíveis para um contrato de serviço
enum ContractStatus {
  pending,
  accepted,
  rejected,
  completed,
  cancelled;

  String get displayName {
    switch (this) {
      case ContractStatus.pending:
        return 'Pendente';
      case ContractStatus.accepted:
        return 'Aceito';
      case ContractStatus.rejected:
        return 'Recusado';
      case ContractStatus.completed:
        return 'Concluído';
      case ContractStatus.cancelled:
        return 'Cancelado';
    }
  }

  static ContractStatus fromString(String value) {
    return ContractStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ContractStatus.pending,
    );
  }
}

/// Modelo para contratos de serviço entre profissional e cliente
class ServiceContractModel {
  final String id;
  final String adId;
  final String professionalId;
  final String clientId;
  final String professionalName;
  final String professionalPhoto;
  final String clientName;
  final String clientPhoto;
  final String specialty;
  final String adTitle;
  final double priceAgreed;
  final ContractStatus status;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final DateTime? completedAt;

  ServiceContractModel({
    required this.id,
    required this.adId,
    required this.professionalId,
    required this.clientId,
    required this.professionalName,
    required this.professionalPhoto,
    required this.clientName,
    required this.clientPhoto,
    required this.specialty,
    required this.adTitle,
    required this.priceAgreed,
    required this.status,
    required this.createdAt,
    this.respondedAt,
    this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'adId': adId,
      'professionalId': professionalId,
      'clientId': clientId,
      'professionalName': professionalName,
      'professionalPhoto': professionalPhoto,
      'clientName': clientName,
      'clientPhoto': clientPhoto,
      'specialty': specialty,
      'adTitle': adTitle,
      'priceAgreed': priceAgreed,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'respondedAt': respondedAt != null
          ? Timestamp.fromDate(respondedAt!)
          : null,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }

  factory ServiceContractModel.fromMap(Map<String, dynamic> map) {
    return ServiceContractModel(
      id: map['id'] as String,
      adId: map['adId'] as String,
      professionalId: map['professionalId'] as String,
      clientId: map['clientId'] as String,
      professionalName: map['professionalName'] as String,
      professionalPhoto: map['professionalPhoto'] as String? ?? '',
      clientName: map['clientName'] as String,
      clientPhoto: map['clientPhoto'] as String? ?? '',
      specialty: map['specialty'] as String,
      adTitle: map['adTitle'] as String? ?? '',
      priceAgreed: (map['priceAgreed'] as num).toDouble(),
      status: ContractStatus.fromString(map['status'] as String),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      respondedAt: map['respondedAt'] != null
          ? (map['respondedAt'] as Timestamp).toDate()
          : null,
      completedAt: map['completedAt'] != null
          ? (map['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  ServiceContractModel copyWith({
    String? id,
    String? adId,
    String? professionalId,
    String? clientId,
    String? professionalName,
    String? professionalPhoto,
    String? clientName,
    String? clientPhoto,
    String? specialty,
    String? adTitle,
    double? priceAgreed,
    ContractStatus? status,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? completedAt,
  }) {
    return ServiceContractModel(
      id: id ?? this.id,
      adId: adId ?? this.adId,
      professionalId: professionalId ?? this.professionalId,
      clientId: clientId ?? this.clientId,
      professionalName: professionalName ?? this.professionalName,
      professionalPhoto: professionalPhoto ?? this.professionalPhoto,
      clientName: clientName ?? this.clientName,
      clientPhoto: clientPhoto ?? this.clientPhoto,
      specialty: specialty ?? this.specialty,
      adTitle: adTitle ?? this.adTitle,
      priceAgreed: priceAgreed ?? this.priceAgreed,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      completedAt: completedAt ?? this.completedAt,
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
}
