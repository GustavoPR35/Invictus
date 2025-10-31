import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/selectable_item.dart';

class ExerciseModel extends SelectableItem{
  final String exerciseId;
  final String name;
  final String gifUrl;

  final List<String> bodyParts;
  final List<String> targetMuscles;
  final List<String> secondaryMuscles;
  final List<String> equipments;
  final List<String> instructions;

  ExerciseModel({
    required String id,
    required this.exerciseId,
    required this.name,
    required this.gifUrl,
    required this.bodyParts,
    required this.targetMuscles,
    required this.secondaryMuscles,
    required this.equipments,
    required this.instructions,
  }) : super(id: id, title: name);

  /// Convert Firestore -> Model
  factory ExerciseModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ExerciseModel(
      id: doc.id,
      exerciseId: data['exerciseId'] ?? '',
      name: data['name'] ?? '',
      gifUrl: data['gifUrl'] ?? '',
      bodyParts: List<String>.from(data['bodyParts'] ?? []),
      targetMuscles: List<String>.from(data['targetMuscles'] ?? []),
      secondaryMuscles: List<String>.from(data['secondaryMuscles'] ?? []),
      equipments: List<String>.from(data['equipments'] ?? []),
      instructions: List<String>.from(data['instructions'] ?? []),
    );
  }

  /// Convert Model -> Firestore
  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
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
      exerciseId: exerciseId ?? this.exerciseId,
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
    return 'ExerciseModel(id: $id, exerciseId: $exerciseId, name: $name)';
  }
}
