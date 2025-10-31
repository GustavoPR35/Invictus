class Exercise {
  final String name;
  final String exerciseId;
  final int sets;
  final int reps;
  final double weight;
  ExerciseStatus status;

  Exercise({required this.name, required this.exerciseId, required this.sets, required this.reps, required this.weight, required this.status});

  // Copy constructor for immutable updates
  Exercise copyWith({String? name, String? exerciseId, int? sets, int? reps, double? weight, ExerciseStatus? status}) {
    return Exercise(
      name: name ?? this.name,
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      status: status ?? this.status,
    );
  }
}

enum ExerciseStatus {
  completed, // Green checkmark
  inProgress, // Blue arrow
  pending, // Gray circle
}
