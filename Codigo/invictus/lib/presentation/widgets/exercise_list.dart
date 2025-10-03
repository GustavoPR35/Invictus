import 'package:flutter/material.dart';
import 'package:invictus/core/models/exercise.dart';

class ExerciseList extends StatefulWidget {
  final List<Exercise> exercises;
  final String title;
  final Function(Exercise)? onExerciseTap;
  final Function(int, ExerciseStatus)? onStatusChanged;

  const ExerciseList({
    Key? key,
    required this.exercises,
    this.title = 'Lista de Exercícios',
    this.onExerciseTap,
    this.onStatusChanged,
  }) : super(key: key);

  @override
  State<ExerciseList> createState() => _ExerciseListState();
}

class _ExerciseListState extends State<ExerciseList> {
  void _updateExerciseStatus(int index, ExerciseStatus newStatus) {
    setState(() {
      widget.exercises[index].status = newStatus;
    });
    widget.onStatusChanged?.call(index, newStatus);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final onPrimaryColor = Theme.of(context).colorScheme.onPrimary;
    final textColor = Theme.of(context).textTheme.bodyLarge!.color;
    final backgroundColor = Theme.of(context).colorScheme.surface;
    return Container(
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: backgroundColor, // Dark background like in the image
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              widget.title,
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Exercise items
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.exercises.length,
            itemBuilder: (context, index) {
              final exercise = widget.exercises[index];
              final isLast = index == widget.exercises.length - 1;
              return _ExerciseListItem(
                exercise: exercise,
                exerciseIndex: index,
                isLast: isLast,
                onTap: () => widget.onExerciseTap?.call(exercise),
                onStatusChanged: _updateExerciseStatus,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ExerciseListItem extends StatelessWidget {
  final Exercise exercise;
  final int exerciseIndex;
  final bool isLast;
  final VoidCallback? onTap;
  final Function(int, ExerciseStatus)? onStatusChanged;

  const _ExerciseListItem({
    Key? key,
    required this.exercise,
    required this.exerciseIndex,
    required this.isLast,
    this.onTap,
    this.onStatusChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isSelected = exercise.status == ExerciseStatus.inProgress;
    final primaryColor = Theme.of(context).primaryColor;
    final onPrimaryColor = Theme.of(context).colorScheme.onPrimary;
    final textColor = Theme.of(context).textTheme.bodyLarge!.color;
    final unselectedWidgetColor = Theme.of(context).unselectedWidgetColor;
    final backgroundColor = Theme.of(context).colorScheme.surface;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: isSelected
              ? Border.all(color: unselectedWidgetColor, width: 1)
              : Border.all(color: primaryColor, width: 1),
          borderRadius: isSelected
              ? BorderRadius.circular(8)
              : BorderRadius.circular(8),
        ),
        margin: isSelected
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              // Left button - Click to toggle in progress
              GestureDetector(
                onTap: () {
                  if (exercise.status == ExerciseStatus.pending) {
                    onStatusChanged?.call(
                      exerciseIndex,
                      ExerciseStatus.inProgress,
                    );
                  } else if (exercise.status == ExerciseStatus.inProgress) {
                    // Cancel in progress - return to pending
                    onStatusChanged?.call(
                      exerciseIndex,
                      ExerciseStatus.pending,
                    );
                  } else if (exercise.status == ExerciseStatus.completed) {
                    onStatusChanged?.call(
                      exerciseIndex,
                      ExerciseStatus.inProgress,
                    );
                  }
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _getStatusColor(exercise.status),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: _getStatusIcon(exercise.status)),
                ),
              ),
              const SizedBox(width: 12),
              // Exercise details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      exercise.details,
                      style: TextStyle(color: primaryColor, fontSize: 14),
                    ),
                  ],
                ),
              ),
              // Right button - Click to toggle completed
              GestureDetector(
                onTap: () {
                  if (exercise.status == ExerciseStatus.completed) {
                    // Cancel completed - return to pending
                    onStatusChanged?.call(
                      exerciseIndex,
                      ExerciseStatus.pending,
                    );
                  } else {
                    // Mark as completed
                    onStatusChanged?.call(
                      exerciseIndex,
                      ExerciseStatus.completed,
                    );
                  }
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _getActionIconColor(exercise.status),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: _getActionIcon(exercise.status)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(ExerciseStatus status) {
    switch (status) {
      case ExerciseStatus.completed:
        return const Color(0xFF48BB78); // Green
      case ExerciseStatus.inProgress:
        return const Color(0xFF4299E1); // Blue
      case ExerciseStatus.pending:
        return Colors.grey[600]!; // Gray
    }
  }

  Widget _getStatusIcon(ExerciseStatus status) {
    switch (status) {
      case ExerciseStatus.completed:
        return const Icon(Icons.check, color: Colors.white, size: 20);
      case ExerciseStatus.inProgress:
        return const Icon(Icons.play_arrow, color: Colors.white, size: 20);
      case ExerciseStatus.pending:
        return const Icon(
          Icons.radio_button_unchecked,
          color: Colors.white,
          size: 20,
        );
    }
  }

  Color _getActionIconColor(ExerciseStatus status) {
    switch (status) {
      case ExerciseStatus.completed:
        return const Color(0xFF48BB78); // Green
      case ExerciseStatus.inProgress:
        return const Color(0xFF4299E1); // Blue
      case ExerciseStatus.pending:
        return Colors.grey[600]!; // Gray
    }
  }

  Widget _getActionIcon(ExerciseStatus status) {
    switch (status) {
      case ExerciseStatus.completed:
        return const Icon(Icons.check, color: Colors.white, size: 16);
      case ExerciseStatus.inProgress:
        return const Icon(Icons.arrow_forward, color: Colors.white, size: 16);
      case ExerciseStatus.pending:
        return const Icon(Icons.circle, color: Colors.white, size: 8);
    }
  }
}
