import 'package:flutter/material.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/services/firestore_service.dart';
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
  late List<Exercise> exercises;

  final workoutService = FirestoreService();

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

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context, listen: true);
    final treino = (
      title: 'Treino de Força',
      focus: 'Membros Superiores',
      duration: 45, // in minutes
      calories: 320, // estimated calories burned
      streak: 2,
    );

    List<SelectableItem> workouts = [];

    final int step = 3;
    final int totalSteps = 5;
    final double progressValue = step / totalSteps;
    final int duration = treino.duration;

    final String stepText = '$step/$totalSteps exercícios';
    final String percentText = '${(progressValue * 100).round()}% completo';

    final barColor = Theme.of(context).colorScheme.surfaceDim;

    return Scaffold(
      
      appBar: AppBar(centerTitle: true, title: const Text("Treinos")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Existing content
            _TrainingTrackerState(
              title: treino.title,
              focus: treino.focus,
              duration: treino.duration,
              calories: treino.calories,
              streak: treino.streak,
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
            // FilledButton(
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //         builder: (context) {
            //           return AddExercisePage();
            //         },
            //       ),
            //     );
            //   },
            //   child: Text("Adicionar exercícios"),
            // ),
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
                print(workouts);
              },
              child: Text("Get treinos"),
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

class _TrainingTrackerState extends StatefulWidget {
  const _TrainingTrackerState({
    required this.title,
    required this.focus,
    this.duration,
    this.calories,
    this.streak,
  });

  final String title;
  final String focus;
  final int? duration;
  final int? calories;
  final int? streak;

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
                  Text(
                    "Foco em ${widget.focus}",
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),

              // Streak
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Semana ${widget.streak ?? 0}/12",
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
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
              Row(
                children: [
                  if (widget.calories != null) ...[
                    Icon(
                      Icons.local_fire_department,
                      color: textColor,
                      size: 16,
                    ),
                    Text(
                      '${widget.calories} kcal',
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
