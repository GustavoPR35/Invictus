import 'package:flutter/material.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/widgets/progress/custom_progress_bar.dart';
import 'package:invictus/presentation/widgets/exercise_list.dart';
import 'package:invictus/core/models/exercise.dart';
import 'package:provider/provider.dart';

class TreinosPage extends StatefulWidget {
  @override
  const TreinosPage({super.key});

  @override
  State<TreinosPage> createState() => _TreinosPageState();
}

class _TreinosPageState extends State<TreinosPage> {

  final workoutService = FirestoreService();

  late List<Exercise> exercises;
  List<SelectableItem> workouts = [];

  @override
  void initState() {
    super.initState();
    exercises = [
      Exercise(
        name: 'Aquecimento',
        details: '5 min - Esteira',
        status: ExerciseStatus.completed,
      ),
      Exercise(
        name: 'Supino Reto',
        details: '3 x 12 - 60kg',
        status: ExerciseStatus.completed,
      ),
      Exercise(
        name: 'Supino Inclinado',
        details: '3 x 10 - 50kg',
        status: ExerciseStatus.completed,
      ),
      Exercise(
        name: 'Flexão de Braço',
        details: '3 x 15 - Peso corporal',
        status: ExerciseStatus.inProgress,
      ),
      Exercise(
        name: 'Tríceps Pulley',
        details: '3 x 12 - 30kg',
        status: ExerciseStatus.pending,
      ),
    ];
  }

  void _handleExerciseStatusChanged(int index, ExerciseStatus newStatus) {
    setState(() {
      exercises[index].status = newStatus;
    });
  }

    void _showWorkoutSelectorSheet(BuildContext context, FichasViewModel viewModel, UserViewModel userViewModel) async{
      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) {
          return FractionallySizedBox(
            heightFactor: 0.5,
            child: Container(
              padding: const EdgeInsets.only(top: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Center(
                      child: Text(
                        'Selecionar Ficha',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      children: [
                        ...viewModel.userWorkouts.map((workout) {
                          return ListTile(
                            title: Text(
                              workout.name,
                              style: TextStyle(
                                fontWeight:
                                    viewModel.selectedWorkout.id == workout.id
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            trailing: viewModel.selectedWorkout.id == workout.id
                                ? Icon(Icons.check, color: colorScheme.primary)
                                : null,
                            onTap: () async {
                              viewModel.selectWorkout(workout);
                              workouts = await workoutService.getUserWorkouts(userViewModel.user!.uid);
                              Navigator.of(context).pop();
                            },
                          );
                        }),
                        const Divider(),
                        ListTile(
                          leading: Icon(Icons.add, color: colorScheme.primary),
                          title: Text(
                            'Criar Nova Ficha',
                            style: TextStyle(color: colorScheme.primary),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            _showCreateWorkoutDialog(context, viewModel);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    void _showCreateWorkoutDialog(BuildContext context, FichasViewModel viewModel) {
      final TextEditingController nameController = TextEditingController();
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Criar Nova Ficha'),
            backgroundColor: Theme.of(context).colorScheme.surface,
            content: TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(hintText: 'Nome da ficha'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    viewModel.createNewWorkout(nameController.text);
                    Navigator.of(context).pop();
                  }
                },
                child: Text('Salvar'),
              ),
            ],
          );
        },
      );
    }

  @override
  Widget build(BuildContext context) {
    final workoutViewModel = context.watch<FichasViewModel>();
    final userViewModel = Provider.of<UserViewModel>(context, listen: true);
    final theme = Theme.of(context);

    final treino = (
      title: 'Treino de Força',
      focus: 'Membros Superiores',
      duration: 45, // in minutes
      calories: 320, // estimated calories burned
      streak: 2,
    );

    Widget appBarTitle = GestureDetector(
      onTap: () {
        _showWorkoutSelectorSheet(context, workoutViewModel, userViewModel);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              workoutViewModel.selectedWorkout.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.arrow_drop_down, color: theme.colorScheme.onPrimary),
        ],
      ),
    );

    final int step = 3;
    final int totalSteps = 5;
    final double progressValue = step / totalSteps;
    final int duration = treino.duration;

    final String stepText = '$step/$totalSteps exercícios';
    final String percentText = '${(progressValue * 100).round()}% completo';

    final barColor = Theme.of(context).colorScheme.surfaceDim;

    return Scaffold(
      appBar: AppBar(title: appBarTitle, centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Existing content
            _TrainingTrackerState(
              title: workoutViewModel.selectedWorkout.name,
              duration: treino.duration,
            ),
            PreferredSize(
              preferredSize: const Size.fromHeight(56.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Progresso de hoje',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          stepText,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // barra de progresso customizada:
                    CustomProgressBar(
                      value: progressValue,
                      height: 6,
                      backgroundColor: Colors.grey.shade700,
                      fillColor: barColor,
                      borderRadius: 6,
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$duration min restantes',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          percentText,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            FilledButton(
              onPressed: () {
                workoutService.createWorkout(
                  userId: userViewModel.user!.uid,
                  creatorId: userViewModel.user!.uid,
                  name: "Treino Exemplo",
                );
                print("Criado treino");
              },
              child: Text("Adicionar treino"),
            ),
            FilledButton(
              onPressed: () async {
                workouts = await workoutService.getUserWorkouts(userViewModel.user!.uid);
                print("oi");
                print(workouts);
              },
              child: Text("Get treinos"),
            ),
            FilledButton(
              onPressed: () async {
                for (WorkoutExerciseModel wem in workouts.exercises) {
                 print("Treino: ${workoutViewModel.selectedWorkout.name}, Exercise_ID: ${wem.exerciseId}, Sets: ${wem.sets}, Reps: ${wem.reps}, Weight: ${wem.weight}");
                }
              },
              child: Text("Get treinos exercises"),
            ),
            FilledButton(
              onPressed: () {
                workoutService.addExerciseToWorkout(
                  workoutId: "lurZjTNs1hDxO9cgzElw",
                  exercise: WorkoutExerciseModel(
                    exerciseId: "03lzqwk",
                    sets: 3,
                    reps: 12,
                    weight: 50.0,
                  ),
                );
                print("Adicionado exercício ao treino");
              },
              child: Text("Adicionar exercício ao treino"),
            ),
            SizedBox(height: 16.0),
            // Exercise List
            ExerciseList(
              title: 'Treino de Força',
              exercises: exercises,
              onExerciseTap: (exercise) {
                // Handle exercise tap
              },
              onStatusChanged: _handleExerciseStatusChanged,
            ),
          ],
        ),
      ),
    );
  }
}

extension on List<SelectableItem> {
  get exercises => map((item) => item as WorkoutExerciseModel).toList();
}

class _TrainingTrackerState extends StatefulWidget {
  const _TrainingTrackerState({
    required this.title,
    this.duration,
  });

  final String title;
  final int? duration;

  @override
  State<_TrainingTrackerState> createState() => __TrainingTrackerStateState();
}

class __TrainingTrackerStateState extends State<_TrainingTrackerState> {
  
  @override
  Widget build(BuildContext context) {
    final gradientTop = Theme.of(context).colorScheme.surfaceBright;
    final gradientBottom = Theme.of(context).colorScheme.surfaceDim;
    final textColor = Theme.of(context).colorScheme.surface;

    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            gradientTop,
            gradientBottom,
          ],
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        children: [
          // Total Calories
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Plano Atual',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),

          const SizedBox(height: 16),
          // Macronutrient breakdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (widget.duration != null) ...[
                    Icon(Icons.timer, color: textColor, size: 16),
                    const SizedBox(
                      width: 4,
                    ), // Um pequeno espaço entre o ícone e o texto
                    Text(
                      '${widget.duration} min',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
