import 'package:flutter/material.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/services/fichas_service.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:invictus/presentation/widgets/exercise_info.dart';
import 'package:invictus/presentation/widgets/exercise_list.dart';
import 'package:provider/provider.dart';

/// Tela para o profissional editar os exercícios de um treino criado para o cliente.
class ClientWorkoutEditorPage extends StatefulWidget {
  final WorkoutModel workout;
  final String clientName;
  final String professionalId;

  const ClientWorkoutEditorPage({
    super.key,
    required this.workout,
    required this.clientName,
    required this.professionalId,
  });

  @override
  State<ClientWorkoutEditorPage> createState() =>
      _ClientWorkoutEditorPageState();
}

class _ClientWorkoutEditorPageState extends State<ClientWorkoutEditorPage> {
  late final FichasService _fichasService;
  List<WorkoutExerciseModel> _exercises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fichasService = context.read<FichasService>();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    setState(() => _isLoading = true);
    try {
      final exercises = await _fichasService.getWorkoutExercises(
        widget.workout.id,
      );
      setState(() {
        _exercises = exercises;
        _isLoading = false;
      });
    } catch (e) {
      print('Erro ao carregar exercícios: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _openExerciseSelector() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.exercise,
          searchLogic: (query) => _fichasService.searchExercises(query),
          onItemSelected: (selectedItem) async {
            WorkoutExerciseModel exercise = await _fichasService
                .getExerciseById(selectedItem.id);
            _showExerciseDetailsSheet(exercise);
          },
        ),
      ),
    );
  }

  void _showExerciseDetailsSheet(WorkoutExerciseModel exercise) {
    final TextEditingController setsController = TextEditingController();
    final TextEditingController repsController = TextEditingController();
    final TextEditingController weightController = TextEditingController();
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('Ajustes', style: theme.textTheme.labelMedium),
              const SizedBox(height: 16),
              TextField(
                controller: setsController,
                decoration: InputDecoration(
                  labelText: 'Séries',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.format_list_numbered),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: false),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: repsController,
                decoration: InputDecoration(
                  labelText: 'Repetições',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.repeat),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: false),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: weightController,
                decoration: InputDecoration(
                  labelText: 'Peso (kg)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.scale),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    final sets = int.tryParse(setsController.text) ?? 0;
                    final reps = int.tryParse(repsController.text) ?? 0;
                    final weight = double.tryParse(weightController.text) ?? 0;

                    if (sets > 0 && reps > 0 && weight > 0) {
                      Navigator.of(sheetContext).pop();

                      final workoutExercise = WorkoutExerciseModel(
                        id: exercise.id,
                        exerciseId: exercise.id,
                        title: exercise.title,
                        sets: sets,
                        reps: reps,
                        weight: weight,
                      );

                      await _addExerciseToWorkout(workoutExercise);

                      // Retorna até a tela do editor
                      if (mounted) {
                        Navigator.popUntil(context, (route) {
                          return route.settings.name ==
                                  'client_workout_editor' ||
                              route.isFirst;
                        });
                      }
                    }
                  },
                  child: Text(
                    'Adicionar ao treino de ${widget.clientName}',
                    style: TextStyle(color: theme.colorScheme.surface),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addExerciseToWorkout(WorkoutExerciseModel exercise) async {
    try {
      await _fichasService.addExerciseToWorkout(
        workoutId: widget.workout.id,
        exercise: exercise,
      );
      await _loadExercises();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exercício adicionado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Erro ao adicionar exercício: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao adicionar exercício: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openEditExerciseDialog(WorkoutExerciseModel item) {
    final TextEditingController setsController = TextEditingController(
      text: item.sets.toString(),
    );
    final TextEditingController repsController = TextEditingController(
      text: item.reps.toString(),
    );
    final TextEditingController weightController = TextEditingController(
      text: item.weight.toStringAsFixed(2),
    );
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Informações do exercício',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ExerciseInfo(
                    label: 'Séries',
                    value: item.sets.toString(),
                    unit: 'sets',
                  ),
                  ExerciseInfo(
                    label: 'Repetições',
                    value: item.reps.toString(),
                    unit: 'reps',
                  ),
                  ExerciseInfo(
                    label: 'Peso',
                    value: item.weight.toStringAsFixed(2),
                    unit: 'kg',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: setsController,
                decoration: InputDecoration(
                  labelText: 'Séries',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.format_list_numbered),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: repsController,
                decoration: InputDecoration(
                  labelText: 'Repetições',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.repeat),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: weightController,
                decoration: InputDecoration(
                  labelText: 'Peso (kg)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.scale),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    final sets = int.tryParse(setsController.text) ?? 0;
                    final reps = int.tryParse(repsController.text) ?? 0;
                    final weight = double.tryParse(weightController.text) ?? 0;

                    if (sets > 0 && reps > 0 && weight > 0) {
                      Navigator.of(sheetContext).pop();
                      await _updateExercise(item.id, sets, reps, weight);
                    }
                  },
                  child: Text(
                    'Ajustar exercício',
                    style: TextStyle(color: theme.colorScheme.surface),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openRemoveExerciseDialog(WorkoutExerciseModel item) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Informações do exercício',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ExerciseInfo(
                    label: 'Séries',
                    value: item.sets.toString(),
                    unit: 'sets',
                  ),
                  ExerciseInfo(
                    label: 'Repetições',
                    value: item.reps.toString(),
                    unit: 'reps',
                  ),
                  ExerciseInfo(
                    label: 'Peso',
                    value: item.weight.toStringAsFixed(2),
                    unit: 'kg',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    await _removeExercise(item);
                  },
                  child: Text(
                    'Remover exercício',
                    style: TextStyle(color: theme.colorScheme.onError),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateExercise(
    String exerciseId,
    int sets,
    int reps,
    double weight,
  ) async {
    try {
      final path = 'workouts/${widget.workout.id}/exercises/$exerciseId';
      await _fichasService.updateWorkoutExerciseItem(path, {
        'sets': sets,
        'reps': reps,
        'weight': weight,
      });
      await _loadExercises();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exercício atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Erro ao atualizar exercício: $e');
    }
  }

  Future<void> _removeExercise(WorkoutExerciseModel item) async {
    try {
      final path = 'workouts/${widget.workout.id}/exercises/${item.id}';
      await _fichasService.removeWorkoutExerciseItem(path);
      await _loadExercises();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exercício removido!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('Erro ao remover exercício: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.workout.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Treino para ${widget.clientName}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header informativo
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.primaryContainer,
                        colorScheme.primary.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.fitness_center,
                            color: colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.workout.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_exercises.length} exercício(s) adicionado(s)',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer.withOpacity(
                            0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Lista de exercícios
                Expanded(
                  child: SingleChildScrollView(
                    child: ExerciseList(
                      title: 'Exercícios do Treino',
                      exercises: _exercises,
                      isTrainingMode: false,
                      onAddExercise: _openExerciseSelector,
                      onItemEdit: _openEditExerciseDialog,
                      onItemRemove: _openRemoveExerciseDialog,
                      onItemDetails: null,
                      onStatusChanged: null,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
