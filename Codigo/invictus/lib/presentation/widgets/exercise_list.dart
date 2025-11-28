import 'package:flutter/material.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:provider/provider.dart';

class ExerciseList extends StatelessWidget {
  final List<WorkoutExerciseModel> exercises;
  final String title;
  final bool isTrainingMode;
  final bool isDashboard;
  final VoidCallback? onAddExercise;
  final Function(WorkoutExerciseModel)? onItemDetails;
  final Function(WorkoutExerciseModel)? onItemEdit;
  final Function(WorkoutExerciseModel)? onItemRemove;
  final Function(WorkoutExerciseModel, ExerciseStatus)? onStatusChanged;

  const ExerciseList({
    super.key,
    required this.exercises,
    this.isTrainingMode = false,
    this.title = 'Lista de Exercícios',
    this.onAddExercise,
    this.onItemDetails,
    this.onItemEdit,
    this.onItemRemove,
    this.onStatusChanged,
    this.isDashboard = false,
  });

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
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                !isTrainingMode && !isDashboard ? IconButton(
                  onPressed: () async {
                    await fichasViewModel.openExerciseSelector(context);
                    await fichasViewModel.fetchWorkoutExercises(
                      fichasViewModel.selectedWorkout.id,
                    );
                  },
                  icon: Icon(Icons.add, color: editButtonColor),
                ) : SizedBox.shrink(),
              ],
            ),
          ),
          exercises.isNotEmpty
              ? Divider(height: 2.0, color: Colors.grey.withAlpha(128))
              : SizedBox.shrink(),
          // Exercise items
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: exercises.length,
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return _ExerciseListItem(
                exercise: exercise,
                exerciseIndex: index,
                isTrainingMode: isTrainingMode,
                onEdit: () => onItemEdit?.call(exercise),
                onRemove: () => onItemRemove?.call(exercise),
                onDetails: () => onItemDetails?.call(exercise),
                onStatusChanged: onStatusChanged,
                isDashboard: isDashboard,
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
  final bool isTrainingMode;
  final VoidCallback? onTap;
  final VoidCallback? onDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;
  final bool isDashboard;
  final Function(WorkoutExerciseModel, ExerciseStatus)? onStatusChanged;

  const _ExerciseListItem({
    required this.exercise,
    required this.exerciseIndex,
    required this.isTrainingMode,
    this.onTap,
    this.onDetails,
    this.onStatusChanged,
    this.onEdit,
    this.onRemove,
    this.isDashboard = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget exerciseMenu = PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: Colors.grey[600]),
      color: Theme.of(context).colorScheme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      onSelected: (value) {
        if (value == 'edit') {
          onEdit?.call();
        } else if (value == 'remove') {
          onRemove?.call();
        } else if (value == 'details') {
          onDetails?.call();
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'details',
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 20),
              SizedBox(width: 10),
              Text('Detalhes'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 20),
              SizedBox(width: 10),
              Text('Editar'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'remove',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 20),
              SizedBox(width: 10),
              Text('Remover', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Left button - Click to toggle in progress
            GestureDetector(
              onTap: () {
                if (!isTrainingMode) {
                  onDetails?.call();
                  return;
                }
                ExerciseStatus newStatus;
                if (exercise.status == ExerciseStatus.completed) {
                  newStatus = ExerciseStatus.pending;
                } else {
                  newStatus = ExerciseStatus.completed;
                }
                onStatusChanged?.call(exercise, newStatus);
              },
              child: Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: _getStatusColor(exercise.status, isTrainingMode),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: _getStatusIcon(exercise.status, isTrainingMode),
                ),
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
            !isDashboard ? exerciseMenu : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ExerciseStatus status, bool isTrainingMode) {
    if (status == ExerciseStatus.completed) {
      return const Color(0xFF48BB78);
    }
    if (isTrainingMode) {
      return const Color(0xFF4299E1);
    } else {
      return Colors.grey[400]!;
    }
  }

  Widget _getStatusIcon(ExerciseStatus status, bool isTrainingMode) {
    if (status == ExerciseStatus.completed) {
      return const Icon(Icons.check, color: Colors.white, size: 20);
    }
    if (isTrainingMode) {
      return const Icon(Icons.play_arrow, color: Colors.white, size: 20);
    } else {
      return const Icon(
        Icons.radio_button_unchecked,
        color: Colors.white,
        size: 20,
      );
    }
  }
}
