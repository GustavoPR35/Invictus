class Exercise {
  final String name;
  final String details; // e.g., "3x12 • 60kg" or "5 min • Esteira"
  ExerciseStatus status;

  Exercise({required this.name, required this.details, required this.status});

  // Copy constructor for immutable updates
  Exercise copyWith({String? name, String? details, ExerciseStatus? status}) {
    return Exercise(
      name: name ?? this.name,
      details: details ?? this.details,
      status: status ?? this.status,
    );
  }
}

enum ExerciseStatus {
  completed, // Green checkmark
  inProgress, // Blue arrow
  pending, // Gray circle
}
