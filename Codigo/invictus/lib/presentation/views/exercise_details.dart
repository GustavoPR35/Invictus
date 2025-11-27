import 'package:flutter/material.dart';
import 'package:invictus/core/models/exercise_model.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';

class ExerciseDetails extends StatefulWidget {
  const ExerciseDetails({
    super.key,
    required this.workoutId,
    required this.exerciseId,
    required this.fichasViewModel,
    required this.newAddition,
  });

  final String workoutId;
  final String exerciseId;
  final FichasViewModel fichasViewModel;
  final bool newAddition;
  @override
  State<ExerciseDetails> createState() => _ExerciseDetailsState();
}

class _ExerciseDetailsState extends State<ExerciseDetails> {
  final workoutService = FirestoreService();

  late final Future<ExerciseModel> _exerciseDetailsFuture;

  @override
  void initState() {
    super.initState();
    _exerciseDetailsFuture = workoutService.getExerciseDetailsById(
      widget.exerciseId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ExerciseModel>(
      future: _exerciseDetailsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text("Carregando...")),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text("Erro")),
            body: Center(child: Text("Erro ao carregar: ${snapshot.error}")),
          );
        }

        if (snapshot.hasData) {
          final ExerciseModel exerciseDetails = snapshot.data!;

          return Scaffold(
            appBar: AppBar(title: Text(exerciseDetails.name)),
            body: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 300,
                        child: _ExerciseGifWidget(
                          gifUrlFuture: Future.value(exerciseDetails.gifUrl),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Instruções",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(exerciseDetails.instructions.length, (
                        index,
                      ) {
                        final String step = exerciseDetails.instructions[index];

                        // return ListTile(
                        //   leading: _ExerciseStep(step: (index + 1).toString()),
                        //   title: Text(step),
                        // );
                        return Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(4.0),
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              children: [
                                _ExerciseStep(step: (index + 1).toString()),
                                SizedBox(width: 16,),
                                Expanded(child: Text(step)),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                      this.widget.newAddition
                          ? ElevatedButton(
                              onPressed: () {
                                widget.fichasViewModel.showExerciseDetailsSheet(
                                  context,
                                  exerciseDetails,
                                  widget.workoutId,
                                );
                              },
                              child: Text("Adicionar à ficha"),
                            )
                          : SizedBox.shrink(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text("Vazio")),
          body: const Center(child: Text("Nenhum dado encontrado.")),
        );
      },
    );
  }
}

class _ExerciseGifWidget extends StatelessWidget {
  final Future<String> gifUrlFuture;

  const _ExerciseGifWidget({required this.gifUrlFuture});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: gifUrlFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(
            child: Icon(Icons.error_outline, color: Colors.red, size: 50),
          );
        }

        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final gifUrl = snapshot.data!;
          return Image.network(
            width: MediaQuery.of(context).size.width,
            gifUrl,
            fit: BoxFit.cover,
            loadingBuilder:
                (
                  BuildContext context,
                  Widget child,
                  ImageChunkEvent? loadingProgress,
                ) {
                  if (loadingProgress == null) {
                    return child; // GIF carregado, mostra o GIF
                  }
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
          );
        }
        return const Center(child: Text("GIF não encontrado"));
      },
    );
  }
}

class _ExerciseStep extends StatelessWidget {
  const _ExerciseStep({required this.step});

  final String step;

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).colorScheme.surfaceDim;
    final fontColor = Theme.of(context).colorScheme.surface;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: BoxBorder.all(color: bgColor, width: 1.5),
      ),
      padding: const EdgeInsets.all(2.5),
      child: CircleAvatar(
        backgroundColor: bgColor,
        child: Text(
          step,
          style: TextStyle(fontWeight: FontWeight.bold, color: fontColor),
        ),
      ),
    );
  }
}
