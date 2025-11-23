import 'package:flutter/material.dart';
import 'package:invictus/core/models/exercise_model.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/services/fichas_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/exercise_details.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:invictus/presentation/widgets/exercise_info.dart';

class FichasViewModel with ChangeNotifier {
  final FichasService _fichasService;
  UserViewModel _userViewModel;

  FichasViewModel(this._fichasService, this._userViewModel) {
    fetchUserWorkouts();
  }

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isItemsLoading = true;
  bool get isItemsLoading => _isItemsLoading;

  WorkoutModel _selectedWorkout = WorkoutModel.defaultWorkout();
  WorkoutModel get selectedWorkout => _selectedWorkout;

  List<WorkoutModel> _userWorkouts = [WorkoutModel.defaultWorkout()];
  List<WorkoutModel> get userWorkouts => _userWorkouts;

  bool get isDailyLogMode => _selectedWorkout.id == 'daily';
  bool get isPlanMode => !isDailyLogMode;

  List<WorkoutExerciseModel> _currentWorkoutExercises = [];
  List<WorkoutExerciseModel> get currentWorkoutExercises =>
      _currentWorkoutExercises;

  void updateUserViewModel(UserViewModel newUserViewModel) {
    if (_userViewModel.user?.uid != newUserViewModel.user?.uid) {
      _userViewModel = newUserViewModel;
      fetchUserWorkouts();
    } else {
      _userViewModel = newUserViewModel;
    }
  }

  Future<void> fetchUserWorkouts() async {
    _isLoading = true;
    notifyListeners();
    final workouts = await _fichasService.getUserWorkouts(
      _userViewModel.user!.uid,
    );
    _userWorkouts = [WorkoutModel.defaultWorkout(), ...workouts];
    _selectedWorkout = _userWorkouts.first;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchWorkoutExercises(String workoutId) async {
    _currentWorkoutExercises = await _fichasService.getWorkoutExercises(
      workoutId,
    );
    _isLoading = false;
    notifyListeners();
  }

  void selectWorkout(WorkoutModel workout) {
    _selectedWorkout = workout;
    notifyListeners();
    _isItemsLoading = true;
    _currentWorkoutExercises = [];
    notifyListeners();
    _fetchWorkoutPlanExercises(workout.id);
  }

  Future<void> _fetchWorkoutPlanExercises(String workoutId) async {
    _currentWorkoutExercises = await _fichasService.getWorkoutExercises(
      workoutId,
    );
    _isItemsLoading = false;
    notifyListeners();
  }

  Future<void> updateWorkout(String workout_id, String new_name) async {
    if (workout_id.isEmpty || new_name.isEmpty) return;
    _isLoading = true;
    notifyListeners();
    try {
      await _fichasService.updateWorkout(workout_id, new_name);
      final int index = _userWorkouts.indexWhere((d) => d.id == workout_id);
      if (index != -1) {
        final oldWorkout = _userWorkouts[index];
        final updatedWorkout = WorkoutModel(
          id: oldWorkout.id,
          name: new_name,
          userId: oldWorkout.userId,
          creatorId: oldWorkout.creatorId,
          createdAt: oldWorkout.createdAt,
          exercises: oldWorkout.exercises,
        );
        _userWorkouts[index] = updatedWorkout;
        if (_selectedWorkout.id == workout_id) {
          _selectedWorkout = updatedWorkout;
        }
      }
    } catch (e) {
      print('Erro no ViewModel ao ATUALIZAR ficha: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> removeWorkout(String workout_id) async {
    if (workout_id.isEmpty) return;
    if (workout_id == 'daily') {
      print("Erro: Não se pode deletar o Diário.");
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      await _fichasService.removeWorkout(workout_id);
      _userWorkouts.removeWhere((workout) => workout.id == workout_id);
      if (_selectedWorkout.id == workout_id) {
        _selectedWorkout = _userWorkouts.first;
      }
    } catch (e) {
      print('Erro no ViewModel ao REMOVER ficha: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createNewWorkout(String name) async {
    if (name.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final newWorkout = await _fichasService.createWorkout(
        name: name,
        userId: _userViewModel.user!.uid,
        creatorId: _userViewModel.user!.uid,
      );

      _userWorkouts.insert(1, newWorkout);
      _selectedWorkout = newWorkout;
    } catch (e) {
      print('Erro no ViewModel ao criar treino: $e');
    }
  }

  void openEditWorkoutDialog(BuildContext context, WorkoutModel workout) {
    final TextEditingController nameController = TextEditingController(
      text: workout.name,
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
                "Nome da ficha",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nome da ficha',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.edit),
                ),
                autofocus: true,
              ),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      updateWorkout(workout.id, nameController.text);
                      Navigator.of(sheetContext).pop();
                    }
                  },
                  child: Text(
                    'Alterar nome',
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

  void openRemoveWorkoutDialog(BuildContext context, WorkoutModel workout) {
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
              // --- 1. TÍTULO E DETALHES ---
              Text(
                "${workout.name}",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    removeWorkout(workout.id);
                    Navigator.of(sheetContext).pop();
                  },
                  child: Text(
                    'Deseja remover essa ficha?',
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

  void _showDetailsDialog(BuildContext context, WorkoutExerciseModel item) {
    final TextEditingController repsController = TextEditingController();
    final TextEditingController setsController = TextEditingController();
    final TextEditingController weightController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Adicionar ${item.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: repsController,
              decoration: InputDecoration(labelText: 'Repetições'),
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
            TextField(
              controller: setsController,
              decoration: InputDecoration(labelText: 'Séries'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: weightController,
              decoration: InputDecoration(labelText: 'Peso (kg)'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              final reps = int.tryParse(repsController.text) ?? 0;
              final sets = int.tryParse(setsController.text) ?? 0;
              final weight = double.tryParse(weightController.text) ?? 0;

              if (reps > 0 && sets > 0 && weight > 0) {
                addExerciseToCurrentWorkout(item, reps, sets, weight);
                Navigator.of(ctx).pop();
              }
            },
            child: Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  Future<void> openExerciseSelector(BuildContext context) async {
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.exercise,
          searchLogic: (query) => _fichasService.searchExercises(query),
          onItemSelected: (selectedItem) async {
            WorkoutExerciseModel exercise = await _fichasService
                .getExerciseById(selectedItem.id);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ExerciseDetails(
                  newAddition: true,
                  workoutId: _selectedWorkout.id,
                  exerciseId: exercise.id,
                  fichasViewModel: this,
                ),
              ),
            );
          },
        ),
      ),
    );
    _isLoading = false;
    notifyListeners();
  }

  void showExerciseDetailsSheet(
    BuildContext context,
    ExerciseModel exercise,
    String fichaId,
  ) {
    final TextEditingController setsController = TextEditingController();
    final TextEditingController repsController = TextEditingController();
    final TextEditingController weightController = TextEditingController();
    final theme = Theme.of(context); // Pega o tema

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
                exercise.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text('Ajustes', style: theme.textTheme.labelMedium),
              SizedBox(height: 16),
              TextField(
                controller: setsController,
                decoration: InputDecoration(
                  labelText: 'Séries',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.format_list_numbered),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              SizedBox(height: 16),
              TextField(
                controller: repsController,
                decoration: InputDecoration(
                  labelText: 'Repetições',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.repeat),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              SizedBox(height: 16),
              TextField(
                controller: weightController,
                decoration: InputDecoration(
                  labelText: 'Peso (kg)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.scale),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    final sets = int.tryParse(setsController.text) ?? 0;
                    final reps = int.tryParse(repsController.text) ?? 0;
                    final weight = double.tryParse(weightController.text) ?? 0;
                    if (sets > 0 && reps > 0 && weight > 0) {
                      WorkoutExerciseModel workoutExercise = WorkoutExerciseModel(
                        id: exercise.id,
                        exerciseId: exercise.id,
                        title: exercise.name,
                        sets: sets,
                        reps: reps,
                        weight: weight,
                      );
                      addExerciseToCurrentWorkout(workoutExercise, reps, sets, weight);
                      Navigator.of(sheetContext).pop();
                    }
                  },
                  child: Text(
                    'Adicionar à ${selectedWorkout.name}',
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

  Future<void> addExerciseToCurrentWorkout(
    WorkoutExerciseModel exercise,
    int reps,
    int sets,
    double weight,
  ) async {
    try {
      WorkoutExerciseModel workoutExerciseModel = WorkoutExerciseModel(
        id: exercise.id,
        exerciseId: exercise.id,
        title: exercise.title,
        sets: sets,
        reps: reps,
        weight: weight,
      );
      print("!!!!!!!!!!!!! TREINO ATUAL: ${_selectedWorkout.id}");
      await _fichasService.addExerciseToWorkout(
        workoutId: _selectedWorkout.id,
        exercise: workoutExerciseModel,
      );
      await fetchWorkoutExercises(_selectedWorkout.id);
    } catch (e) {
      print("Erro ao salvar $e");
    }
    selectWorkout(_selectedWorkout);
  }
}
