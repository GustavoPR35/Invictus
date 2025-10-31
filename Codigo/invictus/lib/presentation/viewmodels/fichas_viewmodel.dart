import 'package:flutter/material.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';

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
  List<WorkoutExerciseModel> get currentWorkoutExercises => _selectedWorkout.exercises;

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

  void selectWorkout(WorkoutModel workout) {
    _selectedWorkout = workout;
    notifyListeners();
    _isItemsLoading = true;
    _currentWorkoutExercises = [];
    notifyListeners();
    _fetchWorkoutPlanExercises(workout.id);
  }

  Future<void> _fetchWorkoutPlanExercises(String workoutId) async {
    _currentWorkoutExercises = await _firestoreService.getWorkoutExercises(workoutId);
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

    _isLoading = false;
    notifyListeners();
  }
}
