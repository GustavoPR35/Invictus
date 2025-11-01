import 'package:flutter/material.dart';
import 'package:invictus/core/models/exercise_model.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/exercise_details.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';

class FichasViewModel with ChangeNotifier {
  final FirestoreService _firestoreService;
  UserViewModel _userViewModel;

  FichasViewModel(this._firestoreService, this._userViewModel) {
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
    final workouts = await _firestoreService.getUserWorkouts(
      _userViewModel.user!.uid,
    );
    _userWorkouts = [WorkoutModel.defaultWorkout(), ...workouts];
    _selectedWorkout = _userWorkouts.first;
    _isLoading = false;
    notifyListeners();
  }
  
  Future<void> fetchWorkoutExercises(String workoutId) async {
    _currentWorkoutExercises = await _firestoreService.getWorkoutExercises(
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
    _currentWorkoutExercises = await _firestoreService.getWorkoutExercises(
      workoutId,
    );
    _isItemsLoading = false;
    notifyListeners();
  }

  Future<void> createNewWorkout(String name) async {
    if (name.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final newWorkout = await _firestoreService.createWorkout(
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
          searchLogic: (query) => _firestoreService.searchExercises(query),
          onItemSelected: (selectedItem) async {
            WorkoutExerciseModel exercise = await _firestoreService.getExerciseById(
              selectedItem.id,
            );
            Navigator.push(context, MaterialPageRoute(
              builder: (context) => ExerciseDetails(
                exerciseId: exercise.id,
                workoutId: _selectedWorkout.id,
              ),
            ));
          },
        ),
      ),
    );
    _isLoading = false;
    notifyListeners();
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
      await _firestoreService.addExerciseToWorkout(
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
