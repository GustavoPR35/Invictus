import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/selectable_item.dart';

class WorkoutModel extends SelectableItem {
  final String userId;
  final String creatorId;
  final DateTime createdAt;
  final String name;
  final List<WorkoutExerciseModel> exercises; // subcoleção wo_exercises

  WorkoutModel({
    required String id,
    required this.userId,
    required this.creatorId,
    required this.createdAt,
    required this.name,
    required this.exercises,
  }) : super(
          id: id,
          title: name,
          subtitle: "Treino",
        );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'creator_id': creatorId,
      'name': name,
      'created_at': createdAt,
      // NÃO envia exercises, pois ficam em subcoleção
    };
  }


  factory WorkoutModel.fromSnapshot(DocumentSnapshot doc, List<WorkoutExerciseModel> exercises) { // <-- Parâmetro adicionado
    final data = doc.data() as Map<String, dynamic>;
  
    final userRef = data['user_id'];
    final creatorRef = data['creator_id'];
  
    return WorkoutModel(
      id: doc.id,
      userId: userRef is DocumentReference ? userRef.id : userRef?.toString() ?? '',
      creatorId: creatorRef is DocumentReference ? creatorRef.id : creatorRef?.toString() ?? '',
      name: data['name'] ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      exercises: exercises, // <-- Usa a lista de exercícios carregada
    );
  }

  /// Factory para map (útil para local cache ou cloud functions)
  factory WorkoutModel.fromMap(String id, Map<String, dynamic> map) {
    return WorkoutModel(
      id: id,
      userId: map['user_id'].toString(),
      creatorId: map['creator_id'].toString(),
      name: map['name'] ?? '',
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      exercises: [],
    );
  }

  factory WorkoutModel.defaultWorkout() {
    return WorkoutModel(
      id: 'default_workout',
      userId: 'default_user',
      creatorId: 'default_creator',
      createdAt: DateTime.now(),
      name: 'Treino Padrão',
      exercises: [],
    );
  }

  WorkoutModel copyWith({
    String? id,
    String? userId,
    String? creatorId,
    DateTime? createdAt,
    String? name,
    List<WorkoutExerciseModel>? exercises,
  }) {
    return WorkoutModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      creatorId: creatorId ?? this.creatorId,
      createdAt: createdAt ?? this.createdAt,
      name: name ?? this.name,
      exercises: exercises ?? this.exercises,
    );
  }

  @override
  String toString() {
    return '''WorkoutModel(
      id: $id,
      user_id: $userId,
      creator_id: $creatorId,
      createdAt: $createdAt,
      name: $name,
      exercises: $exercises,
    )''';
  }
}

enum ExerciseStatus {
  completed, // Green checkmark
  inProgress, // Blue arrow
  pending, // Gray circle
}

class WorkoutExerciseModel extends SelectableItem {
  final String exerciseId;
  final int sets;
  final int reps;
  final double weight;
  ExerciseStatus status;

  WorkoutExerciseModel({
    required super.id,
    required super.title,
    this.status = ExerciseStatus.pending,
    required this.exerciseId,
    required this.sets,
    required this.reps,
    required this.weight,
  });

  Map<String, dynamic> toMap() {
    return {
      'exercise_id': exerciseId,
      'name': title,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'status': status.index,
    };
  }

  factory WorkoutExerciseModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return WorkoutExerciseModel(
      id: doc.id,
      title: data['name'] ?? 'uai',
      exerciseId: data['exercise_id'] ?? '',
      sets: data['sets'] ?? 0,
      reps: data['reps'] ?? 0,
      weight: (data['weight'] as num?)?.toDouble() ?? 0.0,
      status: ExerciseStatus.pending,
    );
  }

  factory WorkoutExerciseModel.fromMap(String id, Map<String, dynamic> map) {
    return WorkoutExerciseModel(
      id: id,
      title: map['name'] ?? 'uai',
      exerciseId: map['exercise_id'] ?? '',
      sets: map['sets'] ?? 0,
      reps: map['reps'] ?? 0,
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      status: ExerciseStatus.pending,
    );
  }

  WorkoutExerciseModel copyWith({
    String? id,
    String? title,
    String? exerciseId,
    int? sets,
    int? reps,
    double? weight,
    ExerciseStatus? status,
  }) {
    return WorkoutExerciseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return '''WorkoutExerciseModel(
      id: $id,
      exercise_id: $exerciseId,
      name: $title,
      sets: $sets,
      reps: $reps,
      weight: $weight,
      status: $status,
    )''';
  }
}
