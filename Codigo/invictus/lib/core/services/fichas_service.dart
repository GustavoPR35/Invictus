import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/exercise_model.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/services/daily_service.dart';
import 'package:invictus/core/utils/string_format.dart';

class FichasService {
  final DailyService _dailyService;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  FichasService(this._dailyService);

  //========================= INÍCIO FICHAS =========================//

  Future<void> addExerciseToDailyLog({
    required String userId,
    required String date,
    required WorkoutExerciseModel exercise,
  }) async {
    return await _dailyService.addExerciseToDailyLog(
      userId: userId,
      date: date,
      exercise: exercise,
    );
  }

  Future<void> removeExerciseFromDailyLog({
    required String userId,
    required String date,
    required String originalExerciseId,
  }) async {
    return await _dailyService.removeExerciseFromDailyLog(
      userId: userId,
      date: date,
      originalExerciseId: originalExerciseId,
    );
  }

  Future<List<WorkoutModel>> getUserWorkouts(String userId) async {
    try {
      final userRef = _db.collection('usuarios').doc(userId);

      final snapshot = await _db
          .collection('workouts')
          .where('user_id', isEqualTo: userRef) // <-- string
          .get();

      // print(
      //   'getUserWorkouts: found ${snapshot.docs.length} workout(s) for user $userId',
      // );

      // 2. Cria uma lista de Futures para buscar as subcoleções em paralelo
      List<Future<WorkoutModel>> workoutFutures = snapshot.docs.map((
        doc,
      ) async {
        // 2a. Busca a subcoleção 'exercises' PARA ESTE DOCUMENTO
        // (Assumindo que sua subcoleção se chama 'exercises')
        final exercisesSnapshot = await doc.reference
            .collection('exercises')
            .get();

        // 2b. Mapeia os documentos da subcoleção para os seus models
        final exercises = exercisesSnapshot.docs.map((exerciseDoc) {
          return WorkoutExerciseModel.fromSnapshot(
            exerciseDoc,
          ); // Precisamos criar este factory
        }).toList();

        // 2c. Cria o WorkoutModel principal, passando os exercícios
        return WorkoutModel.fromSnapshot(
          doc,
          exercises,
        ); // Precisamos atualizar este factory
      }).toList();

      List<WorkoutModel> workouts = await Future.wait(workoutFutures);
      // print(workouts);
      return workouts;
    } catch (e) {
      print('Erro ao buscar treinos: $e');
      return [];
    }
  }

  Future<List<WorkoutExerciseModel>> getWorkoutExercises(
    String workoutId,
  ) async {
    try {
      final snapshot = await _db
          .collection('workouts')
          .doc(workoutId)
          .collection('exercises')
          .get();

      List<WorkoutExerciseModel> workoutExercises = snapshot.docs
          .map((doc) => WorkoutExerciseModel.fromSnapshot(doc))
          .toList();
      for (var exercise in workoutExercises) {
        print(
          'Exercício: ${exercise.exerciseId}, Sets: ${exercise.sets}, Reps: ${exercise.reps}, Weight: ${exercise.weight}',
        );
      }
      return workoutExercises;
    } catch (e) {
      print('Erro ao buscar exercícios do treino: $e');
      return [];
    }
  }

  Future<void> updateWorkout(String workoutId, String newName) async {
    try {
      await _db.collection('workouts').doc(workoutId).update({'name': newName});
    } catch (e) {
      print('Erro ao atualizar nome da ficha: $e');
      rethrow;
    }
  }

  Future<void> removeWorkout(String workoutId) async {
    try {
      await _db.collection('workouts').doc(workoutId).delete();
      await _removeWorkoutSubcollection(workoutId);
    } catch (e) {
      print('Erro ao remover ficha: $e');
      rethrow;
    }
  }

  Future<void> _removeWorkoutSubcollection(String workoutId) async {
    final snapshot = await _db
        .collection('workouts')
        .doc(workoutId)
        .collection('exercises')
        .get();
    final WriteBatch batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<WorkoutModel> createWorkout({
    required String name,
    required String userId,
    required String creatorId,
  }) async {
    try {
      final newWorkoutMap = {
        'name': name,
        'user_id': _db.collection('usuarios').doc(userId),
        'creator_id': _db.collection('usuarios').doc(creatorId),
        'created_at': FieldValue.serverTimestamp(),
      };

      final docRef = await _db.collection('workouts').add(newWorkoutMap);

      return WorkoutModel(
        id: docRef.id,
        name: name,
        userId: userId,
        creatorId: creatorId,
        createdAt: DateTime.now(),
        exercises: [],
      );
    } catch (e) {
      print('Erro ao criar treino: $e');
      rethrow;
    }
  }

  Future<WorkoutExerciseModel> addExerciseToWorkout({
    required String workoutId,
    required WorkoutExerciseModel exercise,
  }) async {
    try {
      // 1. BUSCAR O NOME DO EXERCÍCIO
      String exerciseName = 'Exercício'; // Nome padrão caso falhe
      try {
        final nameDoc = await _db
            .collection('exercises_pt')
            .doc(exercise.exerciseId)
            .get();

        if (nameDoc.exists && nameDoc.data() != null) {
          // Assumindo que o campo do nome é 'name'
          exerciseName = (nameDoc.data()!)['name'] ?? exerciseName;
        }
      } catch (e) {
        print("Erro ao buscar nome do exercício: $e. Usando nome padrão.");
      }

      // 2. CRIAR O OBJETO COMPLETO COM O NOME
      // Nós usamos o 'copyWith' corrigido para criar uma nova instância
      // com os dados originais + o nome que acabamos de buscar.
      final completeExercise = exercise.copyWith(title: exerciseName);

      // 3. PREPARAR AS REFERÊNCIAS
      final workoutRef = _db.collection('workouts').doc(workoutId);

      // Se exercise.id for nulo, doc() gera um ID.
      // Se não for nulo, ele usa o ID existente (bom para atualizações).
      final exerciseRef = workoutRef.collection('exercises').doc(exercise.id);

      // 4. USAR O .toMap() DO OBJETO COMPLETO
      // O 'completeExercise.toMap()' agora contém o nome
      final exerciseMap = completeExercise.toMap();

      // 5. SALVAR NO FIRESTORE
      await exerciseRef.set(exerciseMap);

      // 6. RETORNAR O OBJETO COMPLETO
      // É uma boa prática retornar o objeto final,
      // incluindo o 'id' que pode ter sido recém-gerado.
      return completeExercise.copyWith(id: exerciseRef.id);
    } catch (e) {
      print('Erro ao adicionar exercício ao treino: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getExercicios() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('exercises_pt')
        .limit(5)
        .get();
    return snapshot.docs
        .map((doc) => doc.data() as Map<String, dynamic>)
        .toList();
  }

  Future<List<WorkoutExerciseModel>> searchExercises(String query) async {
    try {
      Query querySnapshot;
      String searchQuery = normalizeText(query);

      if (query.isEmpty) {
        querySnapshot = _db.collection('exercises_pt').limit(20);
      } else {
        String firstWord = searchQuery.split(' ')[0];
        querySnapshot = _db
            .collection('exercises_pt')
            .where('keywords', arrayContains: firstWord)
            .limit(20);
      }

      final snapshot = await querySnapshot.get();

      final list = snapshot.docs.map((doc) {
        return WorkoutExerciseModel.fromSnapshot(doc);
      }).toList();
      return list;
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO FIRESTORE SERVICE !!!!!!!!!!!!!!');
      print(e.toString());
      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
      return [];
    }
  }

  Future<WorkoutExerciseModel> getExerciseById(String id) async {
    try {
      final doc = await _db.collection('exercises_pt').doc(id).get();

      if (doc.exists) {
        return WorkoutExerciseModel.fromSnapshot(doc);
      } else {
        throw Exception('Exercício com ID $id não encontrado.');
      }
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO FIRESTORE SERVICE !!!!!!!!!!!!!!');
      print('Erro ao buscar exercício pelo ID: $id');
      print(e.toString());
      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
      rethrow;
    }
  }

  Future<ExerciseModel> getExerciseDetailsById(String id) async {
    try {
      final doc = await _db.collection('exercises_pt').doc(id).get();

      if (doc.exists) {
        return ExerciseModel.fromSnapshot(doc);
      } else {
        throw Exception('Exercício com ID $id não encontrado.');
      }
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO FIRESTORE SERVICE !!!!!!!!!!!!!!');
      print('Erro ao buscar detalhes do exercício pelo ID: $id');
      print(e.toString());
      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
      rethrow;
    }
  }

  Future<List<String>> getCompletedExerciseIds(
    String userId,
    String date,
  ) async {
    try {
      final snapshot = await _db
          .collection('usuarios')
          .doc(userId)
          .collection('daily_logs')
          .doc(date)
          .collection('exercise_items')
          .get();
      return snapshot.docs
          .map((doc) => doc.data()['exercise_id'] as String)
          .toList();
    } catch (e) {
      print("Erro ao buscar exercícios completados: $e");
      return [];
    }
  }

  Future<List<WorkoutExerciseModel>> getDailyLogItems(
    String userId,
    String date,
  ) async {
    try {
      final snapshot = await _db
          .collection('usuarios')
          .doc(userId)
          .collection('daily_logs')
          .doc(date)
          .collection('exercise_items')
          // .orderBy('completed_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => WorkoutExerciseModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('Erro ao buscar log diário: $e');
      return []; // Retorna lista vazia em caso de erro
    }
  }

  Future<void> removeWorkoutExerciseItem(String path) async {
    try {
      await _db.doc(path).delete();
    } catch (e) {
      print('Erro ao REMOVER item: $e');
      rethrow;
    }
  }

  Future<void> updateWorkoutExerciseItem(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      await _db.doc(path).update(data);
    } catch (e) {
      print('Erro ao ATUALIZAR exercício: $e');
      rethrow;
    }
  }

  //========================= FIM FICHAS =========================//
}
