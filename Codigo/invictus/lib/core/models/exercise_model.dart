import 'package:cloud_firestore/cloud_firestore.dart';

class ExerciseModel {
  final String id;
  final String name;
  final String gifUrl;
  final List<String> bodyParts;
  final List<String> targetMuscles;
  final List<String> secondaryMuscles;
  final List<String> equipments;
  final List<String> instructions;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.gifUrl,
    required this.bodyParts,
    required this.targetMuscles,
    required this.secondaryMuscles,
    required this.equipments,
    required this.instructions,
  });

  factory ExerciseModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ExerciseModel(
      id: doc.id,
      name: data['name'] ?? 'no-name',
      gifUrl: data['gifUrl'] ?? '',
      bodyParts: List<String>.from(data['bodyParts'] ?? []),
      targetMuscles: List<String>.from(data['targetMuscles'] ?? []),
      secondaryMuscles: List<String>.from(data['secondaryMuscles'] ?? []),
      equipments: List<String>.from(data['equipments'] ?? []),
      instructions: List<String>.from(data['instructions'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'gifUrl': gifUrl,
      'bodyParts': bodyParts,
      'targetMuscles': targetMuscles,
      'secondaryMuscles': secondaryMuscles,
      'equipments': equipments,
      'instructions': instructions,
    };
  }

  ExerciseModel copyWith({
    String? id,
    String? exerciseId,
    String? name,
    String? gifUrl,
    List<String>? bodyParts,
    List<String>? targetMuscles,
    List<String>? secondaryMuscles,
    List<String>? equipments,
    List<String>? instructions,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      gifUrl: gifUrl ?? this.gifUrl,
      bodyParts: bodyParts ?? this.bodyParts,
      targetMuscles: targetMuscles ?? this.targetMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      equipments: equipments ?? this.equipments,
      instructions: instructions ?? this.instructions,
    );
  }

  @override
  String toString() {
    return 'ExerciseModel(id: $id, name: $name)';
  }
}
