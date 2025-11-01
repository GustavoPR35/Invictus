import 'package:flutter/material.dart';
import 'package:invictus/core/models/exercise_model.dart';
import 'package:invictus/core/services/firestore_service.dart';

class ExerciseDetails extends StatefulWidget {
  const ExerciseDetails({
    super.key,
    required this.workoutId,
    required this.exerciseId,
  });

  final String workoutId;
  final String exerciseId;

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
      future: _exerciseDetailsFuture, // O Future que estamos observando
      builder: (context, snapshot) {
        // 4. ESTADO DE CARREGAMENTO (Loading)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text("Carregando...")),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        // 5. ESTADO DE ERRO (Error)
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text("Erro")),
            body: Center(child: Text("Erro ao carregar: ${snapshot.error}")),
          );
        }

        // 6. ESTADO DE SUCESSO (snapshot.hasData)
        if (snapshot.hasData) {
          // AGORA SIM! Temos os dados reais.
          final ExerciseModel exerciseDetails = snapshot.data!;

          // Construa sua tela normal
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
                          // Passe o Future.value, como você estava fazendo
                          gifUrlFuture: Future.value(exerciseDetails.gifUrl),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Instruções",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),

                      // 3. A MÁGICA ACONTECE AQUI
                      // Usamos '...List.generate' para criar um widget
                      // para cada item no array 'instructions'
                      ...List.generate(exerciseDetails.instructions.length, (
                        index,
                      ) {
                        final String step = exerciseDetails.instructions[index];

                        // ListTile é ótimo para isso
                        return ListTile(
                          // 'leading' é o widget à esquerda
                          leading: _ExerciseStep(step: (index + 1).toString()),
                          // 'title' é o conteúdo principal
                          title: Text(step),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Caso não tenha dados, nem erro, nem loading (raro)
        return Scaffold(
          appBar: AppBar(title: Text("Vazio")),
          body: const Center(child: Text("Nenhum dado encontrado.")),
        );
      },
    );
  }
}

class _ExerciseGifWidget extends StatelessWidget {
  // O widget recebe o Future, não a URL direta
  final Future<String> gifUrlFuture;

  const _ExerciseGifWidget({required this.gifUrlFuture});

  @override
  Widget build(BuildContext context) {
    // FutureBuilder gerencia o estado (loading, error, data) para você
    return FutureBuilder<String>(
      future: gifUrlFuture, // 1. O Future que estamos observando
      builder: (context, snapshot) {
        // 2. Estado: Carregando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 3. Estado: Erro
        if (snapshot.hasError) {
          return const Center(
            child: Icon(Icons.error_outline, color: Colors.red, size: 50),
          );
        }

        // 4. Estado: Sucesso (temos dados)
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
        // Caso não tenha dados ou a URL esteja vazia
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
        // gradient: LinearGradient(
        //   colors: [
        //     Color(0xFFE53935), // Vermelho
        //     Color(0xFFFDD835), // Amarelo
        //   ],
        //   begin: Alignment.topCenter,
        //   end: Alignment.bottomCenter,
        // ),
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
