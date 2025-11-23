import 'package:flutter/material.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/views/exercise_details.dart';
import 'package:provider/provider.dart';

class ExerciseList extends StatefulWidget {
  final List<WorkoutExerciseModel> exercises;
  final String title;
  final Function(WorkoutExerciseModel)? onExerciseTap;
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
    FichasViewModel fichasViewModel = Provider.of<FichasViewModel>(context);
    final editButtonColor = Theme.of(context).colorScheme.onPrimary;
    final backgroundColor = Theme.of(
      context,
    ).colorScheme.surfaceContainerHighest;
    final borderColor = Theme.of(context).colorScheme.surfaceContainerLowest;

    return Container(
      margin: const EdgeInsets.only(left: 16.0, right: 16.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        border: BoxBorder.all(
          color: borderColor,
          style: BorderStyle.solid,
          width: 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12.0),
                topRight: Radius.circular(12.0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.fitness_center),
                    SizedBox(width: 12.0),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () async {
                    await fichasViewModel.openExerciseSelector(context);
                    await fichasViewModel.fetchWorkoutExercises(
                      fichasViewModel.selectedWorkout.id,
                    );
                  },
                  icon: Icon(Icons.add, color: editButtonColor),
                ),
              ],
            ),
          ),
          widget.exercises.length > 0 ? Divider(height: 2.0, color: Colors.grey.withValues(alpha: 0.5)) : SizedBox.shrink(),
          // Exercise items
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.exercises.length,
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              final exercise = widget.exercises[index];
              return _ExerciseListItem(
                exercise: exercise,
                exerciseIndex: index,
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
  final WorkoutExerciseModel exercise;
  final int exerciseIndex;
  final VoidCallback? onTap;
  final Function(int, ExerciseStatus)? onStatusChanged;

  const _ExerciseListItem({
    required this.exercise,
    required this.exerciseIndex,
    this.onTap,
    this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fichasViewModel = context.watch<FichasViewModel>();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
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
                    ExerciseStatus.completed,
                  );
                } else if (exercise.status == ExerciseStatus.completed) {
                  onStatusChanged?.call(exerciseIndex, ExerciseStatus.pending);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(10.0),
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
                    exercise.title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${exercise.sets} x ${exercise.reps} - ${exercise.weight}kg",
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
            // Right button - Click to toggle completed
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ExerciseDetails(
                      newAddition: false,
                      fichasViewModel: fichasViewModel,
                      exerciseId: exercise.exerciseId,
                      workoutId: fichasViewModel.selectedWorkout.id,
                    ),
                  ),
                );
              },
              icon: Icon(Icons.more_vert, color: Colors.grey[600]),
            ),
          ],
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
}
