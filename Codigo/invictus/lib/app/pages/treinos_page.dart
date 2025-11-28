import 'package:flutter/material.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/widgets/progress/custom_progress_bar.dart';
import 'package:invictus/presentation/widgets/exercise_list.dart';
import 'package:provider/provider.dart';

class TreinosPage extends StatefulWidget {
  @override
  const TreinosPage({super.key});

  @override
  State<TreinosPage> createState() => _TreinosPageState();
}

class _TreinosPageState extends State<TreinosPage> {
  final workoutService = FirestoreService();
  List<SelectableItem> workouts = [];

  @override
  void initState() {
    super.initState();
  }

  void _showWorkoutSelectorSheet(
    BuildContext context,
    FichasViewModel viewModel,
    UserViewModel userViewModel,
  ) async {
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
                        Widget trailingWidget;
                        Widget actionButtons = const SizedBox.shrink();
                        final bool isSelected =
                            viewModel.selectedWorkout.id == workout.id;
                        final bool isDaily = workout.id == 'daily';
                        final bool isOwner =
                            workout.creatorId == userViewModel.user!.uid;
                        if (!isDaily && isOwner) {
                          actionButtons = Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 22,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  viewModel.openEditWorkoutDialog(
                                    context,
                                    workout,
                                  );
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 22,
                                  color: colorScheme.error,
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  viewModel.openRemoveWorkoutDialog(
                                    context,
                                    workout,
                                  );
                                },
                              ),
                            ],
                          );
                        }
                        if (isSelected) {
                          trailingWidget = Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              actionButtons,
                              Icon(Icons.check, color: colorScheme.primary),
                            ],
                          );
                        } else if (!isDaily && isOwner) {
                          trailingWidget = actionButtons;
                        } else {
                          trailingWidget = const SizedBox.shrink();
                        }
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
                          trailing: trailingWidget,
                          onTap: () async {
                            await viewModel.selectWorkout(workout);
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

  void _showCreateWorkoutDialog(
    BuildContext context,
    FichasViewModel viewModel,
  ) {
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
    final userViewModel = context.watch<UserViewModel>();
    bool isExecution = workoutViewModel.isExecutionMode;
    bool isDaily = workoutViewModel.isDailyLogMode;
    final theme = Theme.of(context);

    @override
    void initState() {
      super.initState();
      workoutViewModel.calculateDurationLeft();
    }

    Widget appBarTitle = GestureDetector(
      onTap: () {
        !isExecution
            ? _showWorkoutSelectorSheet(
                context,
                workoutViewModel,
                userViewModel,
              )
            : null;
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
          !isExecution
              ? Icon(Icons.arrow_drop_down, color: theme.colorScheme.onPrimary)
              : const SizedBox.shrink(),
        ],
      ),
    );

    final int estimatedDuration = workoutViewModel
        .currentWorkoutExercises
        .fold(0, (sum, item) => sum + (item.sets * 3));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isExecution
            ? theme.colorScheme.onInverseSurface
            : null,
        title: appBarTitle,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Existing content
            _TrainingTracker(
              title: workoutViewModel.selectedWorkout.name,
              duration: estimatedDuration,
              isTraining: isExecution,
              onStartTraining: () {
                final bool success = workoutViewModel.toggleExecutionMode();
                if (!success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Adicione exercícios à ficha antes de iniciar!',
                        style: TextStyle(
                          color: theme.textTheme.bodyLarge!.color,
                        ),
                      ),
                      backgroundColor: Theme.of(
                        context,
                      ).navigationBarTheme.backgroundColor,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
                workoutViewModel.setCurrentWorkoutInSession(workoutViewModel.selectedWorkout.id);
              },
            ),
            if (!isDaily)
              _TrainingProgress(
                totalDuration: estimatedDuration,
                currentStep: workoutViewModel.selectedWorkout.id
                 == workoutViewModel.currentWorkoutInSession 
                 ? workoutViewModel.completedExercisesCount 
                 : 0,
                totalSteps: workoutViewModel.totalExercisesCount,
              ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  top: 0.0,
                  bottom: 16.0,
                ),
              ),
            ),
            SizedBox(height: 16.0),
            ExerciseList(
              title: workoutViewModel.selectedWorkout.name,
              exercises: workoutViewModel.currentWorkoutExercises,
              isTrainingMode: isExecution,
              onAddExercise: () =>
                  workoutViewModel.openExerciseSelector(context),
              onItemEdit: (item) =>
                  workoutViewModel.openEditDialog(context, item),
              onItemRemove: (item) =>
                  workoutViewModel.openRemoveDialog(context, item),
              onItemDetails: (item) =>
                  workoutViewModel.openDetailsDialog(context, item),
              onStatusChanged: (index, status) {
                workoutViewModel.toggleExerciseCheck(index);
              },
            ),
            SizedBox(height: 128.0),
          ],
        ),
      ),
    );
  }
}

// =============================== WIDGETS ===============================

class _TrainingTracker extends StatefulWidget {
  const _TrainingTracker({
    required this.title,
    this.duration,
    required this.isTraining,
    this.onStartTraining,
  });

  final String title;
  final int? duration;
  final bool isTraining;
  final VoidCallback? onStartTraining;

  @override
  State<_TrainingTracker> createState() => _TrainingTrackerState();
}

class _TrainingTrackerState extends State<_TrainingTracker> {
  @override
  Widget build(BuildContext context) {
    final gradientTop = Theme.of(context).colorScheme.surfaceBright;
    final gradientBottom = Theme.of(context).colorScheme.surfaceDim;
    final textColor = Theme.of(context).colorScheme.surface;
    final bool isDaily = widget.title == "Diário";
    final bool isTraining = widget.isTraining;

    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gradientTop, gradientBottom],
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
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
              ),
              if (!isDaily)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(51),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: widget.onStartTraining,
                    icon: isTraining
                        ? Icon(Icons.stop_rounded)
                        : Icon(Icons.play_arrow_rounded),
                    color: Colors.white,
                    iconSize: 32,
                    tooltip: isTraining ? "Parar Treino" : 'Iniciar Treino',
                  ),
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
                  if (widget.duration != null && !isDaily) ...[
                    Icon(Icons.timer, color: textColor, size: 16),
                    const SizedBox(width: 4),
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

class _TrainingProgress extends StatefulWidget {
  const _TrainingProgress({
    required this.totalDuration,
    required this.currentStep,
    required this.totalSteps,
  });

  final int totalDuration;
  final int currentStep;
  final int totalSteps;

  @override
  State<_TrainingProgress> createState() => _TrainingProgressState();
}

class _TrainingProgressState extends State<_TrainingProgress> {
  @override
  Widget build(BuildContext context) {
    final barColor = Theme.of(context).colorScheme.surfaceDim;
    final double progressValue = widget.totalSteps == 0
        ? 0
        : widget.currentStep / widget.totalSteps;
    
    final workoutViewModel = context.watch<FichasViewModel>();

    return PreferredSize(
      preferredSize: const Size.fromHeight(56.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Progresso do Treino',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  "${widget.currentStep}/${widget.totalSteps} exercícios",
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
                    workoutViewModel.estimatedDurationLeft > 0 
                      ? '${workoutViewModel.estimatedDurationLeft} min restantes' : 'Treino completo!',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  "${(progressValue * 100).toStringAsFixed(0)}% completo",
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
    );
  }
}
