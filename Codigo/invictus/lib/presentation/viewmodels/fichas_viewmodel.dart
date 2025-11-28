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
    _fetchDailyLogItems();
  }

  int get completedExercisesCount => _completedExercisesInSession.length;
  int get totalExercisesCount => currentWorkoutExercises.length;
  String currentWorkoutInSession = '';

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isItemsLoading = true;
  bool get isItemsLoading => _isItemsLoading;

  bool _isExecutionMode = false;
  bool get isExecutionMode => _isExecutionMode;

  Set<String> _completedExercisesInSession = {};
  bool isExerciseCompleted(String exerciseId) =>
      _completedExercisesInSession.contains(exerciseId);

  WorkoutModel _selectedWorkout = WorkoutModel.defaultWorkout();
  WorkoutModel get selectedWorkout => _selectedWorkout;

  List<WorkoutModel> _userWorkouts = [WorkoutModel.defaultWorkout()];
  List<WorkoutModel> get userWorkouts => _userWorkouts;

  bool get isDailyLogMode => _selectedWorkout.id == 'daily';
  bool get isPlanMode => !isDailyLogMode;

  List<WorkoutExerciseModel> _currentWorkoutExercises = [];
  List<WorkoutExerciseModel> get currentWorkoutExercises =>
      _currentWorkoutExercises;

  List<WorkoutExerciseModel> _plannedWorkoutExercises = [];
  List<WorkoutExerciseModel> get plannedWorkoutExercises =>
      _plannedWorkoutExercises;

  int estimatedDurationLeft = 0;

  void clearData() {
    currentWorkoutInSession = '';
    _completedExercisesInSession = {};
    _selectedWorkout = WorkoutModel.defaultWorkout();
    _userWorkouts = [WorkoutModel.defaultWorkout()];
    _currentWorkoutExercises = [];
    _plannedWorkoutExercises = [];
  }

  void calculateDurationLeft() {
    // Exercícios que não estão em _completedExercisesInSession
    List<WorkoutExerciseModel> remainingExercises = currentWorkoutExercises
        .where(
          (exercise) => !_completedExercisesInSession.contains(exercise.id),
        )
        .toList();
    estimatedDurationLeft = remainingExercises.fold(
      0,
      (sum, item) => sum + (item.sets * 3),
    );
  }

  void setCurrentWorkoutInSession(String workoutId) {
    currentWorkoutInSession = workoutId;
    notifyListeners();
  }

  double get progressPercentage {
    if (totalExercisesCount == 0) return 0.0;
    return completedExercisesCount / totalExercisesCount;
  }

  Future<void> toggleExerciseCheck(WorkoutExerciseModel exercise) async {
    final bool isCurrentlyCompleted =
        exercise.status == ExerciseStatus.completed;
    final ExerciseStatus newStatus = isCurrentlyCompleted
        ? ExerciseStatus.pending
        : ExerciseStatus.completed;
    final index = _currentWorkoutExercises.indexWhere(
      (e) => e.id == exercise.id,
    );
    if (index != -1) {
      _currentWorkoutExercises[index] = exercise.copyWith(status: newStatus);
      if (newStatus == ExerciseStatus.completed) {
        _completedExercisesInSession.add(exercise.id);
        estimatedDurationLeft -= (exercise.sets * 3);
      } else {
        _completedExercisesInSession.remove(exercise.id);
        estimatedDurationLeft += (exercise.sets * 3);
      }
      notifyListeners();
    }

    try {
      if (newStatus == ExerciseStatus.completed) {
        await _fichasService.addExerciseToDailyLog(
          userId: _userViewModel.user!.uid,
          date: _todayDate,
          exercise: exercise,
        );
      } else {
        await _fichasService.removeExerciseFromDailyLog(
          userId: _userViewModel.user!.uid,
          date: _todayDate,
          originalExerciseId: exercise.id,
        );
      }
    } catch (e) {
      print("Erro ao salvar/remover exercício: $e");
      if (index != -1) {
        _currentWorkoutExercises[index] = exercise.copyWith(
          status: exercise.status,
        );
        if (newStatus == ExerciseStatus.completed) {
          _completedExercisesInSession.remove(exercise.id);
        } else {
          _completedExercisesInSession.add(exercise.id);
        }
        notifyListeners();
      }
    }
    notifyListeners();
  }

  bool toggleExecutionMode() {
    if (currentWorkoutExercises.isEmpty) return false;
    _isExecutionMode = !_isExecutionMode;

    if (!_isExecutionMode) {
      // SE PAROU O TREINO:
      // Aqui futuramente vamos chamar o método para salvar o log no Firebase
      // saveDailyWorkoutLog(_completedExercisesInSession);

      // Limpa a sessão
      // _completedExercisesInSession.clear();
    }

    notifyListeners();
    return true;
  }

  void updateExerciseStatus(
    WorkoutExerciseModel exercise,
    ExerciseStatus newStatus,
  ) {
    final index = currentWorkoutExercises.indexWhere(
      (e) => e.id == exercise.id,
    );

    if (index != -1) {
      final updatedExercise = currentWorkoutExercises[index].copyWith(
        status: newStatus,
      );
      currentWorkoutExercises[index] = updatedExercise;
      notifyListeners();
    }
  }

  void cycleExerciseStatus(WorkoutExerciseModel exercise) {
    ExerciseStatus nextStatus;

    switch (exercise.status) {
      case ExerciseStatus.pending:
        nextStatus = ExerciseStatus.inProgress;
        break;
      case ExerciseStatus.inProgress:
        nextStatus = ExerciseStatus.completed;
        break;
      case ExerciseStatus.completed:
        nextStatus =
            ExerciseStatus.pending; // Reseta ou mantém completed? Você decide.
        break;
    }

    updateExerciseStatus(exercise, nextStatus);
  }

  String get _todayDate {
    return DateTime.now().toIso8601String().substring(0, 10);
  }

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
    _isLoading = true;
    notifyListeners();
    try {
      List<WorkoutExerciseModel> planExercises = await _fichasService
          .getWorkoutExercises(workoutId);
      List<String> completedIds = await _fichasService.getCompletedExerciseIds(
        _userViewModel.user!.uid,
        _todayDate,
      );
      _currentWorkoutExercises = planExercises.map((exercise) {
        if (completedIds.contains(exercise.id)) {
          _completedExercisesInSession.add(exercise.id);
          return exercise.copyWith(status: ExerciseStatus.completed);
        }
        return exercise;
      }).toList();
    } catch (e) {
      print("Erro ao carregar exercícios e logs: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectWorkout(WorkoutModel workout) async {
    _selectedWorkout = workout;
    _isItemsLoading = true;
    notifyListeners();

    if (workout.id == 'daily') {
      _fetchDailyLogItems();
      _plannedWorkoutExercises = [];
    } else {
      await _fetchWorkoutPlanExercises(workout.id);
    }
    notifyListeners();
    calculateDurationLeft();
    _completedExercisesInSession.clear();
    notifyListeners();
  }

  Future<void> _fetchDailyLogItems() async {
    final userId = _userViewModel.user!.uid;
    List<WorkoutExerciseModel> exercises = await _fichasService
        .getDailyLogItems(userId, _todayDate);
    print(exercises);
    _currentWorkoutExercises = exercises
        .map((e) => e.copyWith(status: ExerciseStatus.completed))
        .toList();
    _isItemsLoading = false;
    notifyListeners();
  }

  Future<void> _fetchWorkoutPlanExercises(String workoutId) async {
    _isLoading = true;
    try {
      List<WorkoutExerciseModel> planExercises = await _fichasService
          .getWorkoutExercises(workoutId);
      List<String> completedIds = await _fichasService.getCompletedExerciseIds(
        _userViewModel.user!.uid,
        _todayDate,
      );

      _currentWorkoutExercises = planExercises.map((exercise) {
        if (completedIds.contains(exercise.id)) {
          _completedExercisesInSession.add(exercise.id);
          return exercise.copyWith(status: ExerciseStatus.completed);
        }
        return exercise;
      }).toList();
    } catch (e) {
      print("Erro ao sincronizar ficha com diário: $e");
    }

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
    notifyListeners();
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
                      fetchWorkoutExercises(_selectedWorkout.id);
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
                      WorkoutExerciseModel workoutExercise =
                          WorkoutExerciseModel(
                            id: exercise.id,
                            exerciseId: exercise.id,
                            title: exercise.name,
                            sets: sets,
                            reps: reps,
                            weight: weight,
                          );
                      addExerciseToCurrentWorkout(
                        workoutExercise,
                        reps,
                        sets,
                        weight,
                      );
                      Navigator.of(sheetContext).pop();
                      Navigator.popUntil(context, (route) {
                        return route.isFirst;
                      });
                      fetchWorkoutExercises(_selectedWorkout.id);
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

  void openDetailsDialog(BuildContext context, WorkoutExerciseModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseDetails(
          newAddition: false,
          workoutId: _selectedWorkout.id,
          exerciseId: item.exerciseId,
          fichasViewModel: this,
        ),
      ),
    );
  }

  void openEditDialog(BuildContext context, WorkoutExerciseModel item) {
    final TextEditingController setsController = TextEditingController();
    final TextEditingController repsController = TextEditingController();
    final TextEditingController weightController = TextEditingController();
    setsController.text = item.sets.toString();
    repsController.text = item.reps.toString();
    weightController.text = item.weight.toStringAsFixed(2);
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
                item.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Informações do exercício',
                style: theme.textTheme.labelMedium,
              ),
              SizedBox(height: 16),
              // --- 2. LINHA DE MACROS ---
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
              SizedBox(height: 24),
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
                      updateWorkoutExerciseItem(item, reps, sets, weight);
                      Navigator.of(sheetContext).pop();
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

  void openRemoveDialog(BuildContext context, WorkoutExerciseModel item) {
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
                item.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Informações do exercício',
                style: theme.textTheme.labelMedium,
              ),
              SizedBox(height: 16),
              // --- 2. LINHA DE MACROS ---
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
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    removeWorkoutExerciseItem(item);
                    fetchWorkoutExercises(_selectedWorkout.id);
                    Navigator.of(sheetContext).pop();
                  },
                  child: Text(
                    'Deseja remover esse exercício?',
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

  Future<void> updateWorkoutExerciseItem(
    WorkoutExerciseModel oldItem,
    int newReps,
    int newSets,
    double newWeight,
  ) async {
    final Map<String, dynamic> updatedData = {
      'sets': newSets,
      'reps': newReps,
      'weight': newWeight,
    };

    String path;
    if (isDailyLogMode) {
      path =
          'usuarios/${_userViewModel.user!.uid}/daily_logs/$_todayDate/exercise_items/${oldItem.id}';
    } else {
      path = 'workouts/${_selectedWorkout.id}/exercises/${oldItem.id}';
    }

    try {
      await _fichasService.updateWorkoutExerciseItem(path, updatedData);
      await fetchWorkoutExercises(_selectedWorkout.id);
    } catch (e) {
      print("Erro ao ATUALIZAR no ViewModel: $e");
    }
  }

  void _removeWorkoutExerciseItemFromLocalState(
    WorkoutExerciseModel itemToRemove,
  ) {
    final listToUpdate = isDailyLogMode
        ? _currentWorkoutExercises
        : _plannedWorkoutExercises;
    listToUpdate.removeWhere((item) => item.id == itemToRemove.id);
    notifyListeners(); // ATUALIZA A UI
  }

  Future<void> removeWorkoutExerciseItem(
    WorkoutExerciseModel itemToRemove, {
    bool toggle = false,
  }) async {
    String path =
        'workouts/${_selectedWorkout.id}/exercises/${itemToRemove.id}';
    try {
      if (isDailyLogMode || toggle) {
        await _fichasService.removeExerciseFromDailyLog(
          userId: _userViewModel.user!.uid,
          date: _todayDate,
          originalExerciseId: itemToRemove.exerciseId,
        );
        _completedExercisesInSession.remove(itemToRemove.exerciseId);
      } else {
        await _fichasService.removeWorkoutExerciseItem(path);
      }
      _removeWorkoutExerciseItemFromLocalState(itemToRemove);
    } catch (e) {
      print("Erro ao REMOVER no ViewModel: $e");
    }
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
