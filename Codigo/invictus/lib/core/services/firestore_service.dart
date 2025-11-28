import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/exercise_model.dart';
import 'package:invictus/core/models/food_model.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/models/workout_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //========================= INÍCIO FICHAS =========================//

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
      await _removeDietSubcollection(workoutId);
    } catch (e) {
      print('Erro ao remover ficha: $e');
      rethrow;
    }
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
      String searchQuery = query.toLowerCase();

      if (query.isEmpty) {
        querySnapshot = _db.collection('exercises_pt').limit(20);
      } else {
        querySnapshot = _db
            .collection('exercises_pt')
            .where('name', isGreaterThanOrEqualTo: searchQuery)
            .where('name', isLessThanOrEqualTo: searchQuery + '\uf8ff')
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

  //========================= FIM FICHAS =========================//

  //========================= INÍCIO DIETAS =========================//

  Future<void> updateDiet(String dietId, String newName) async {
    try {
      await _db.collection('diets').doc(dietId).update({'name': newName});
    } catch (e) {
      print('Erro ao atualizar nome da dieta: $e');
      rethrow;
    }
  }

  Future<void> removeDiet(String dietId) async {
    try {
      await _db.collection('diets').doc(dietId).delete();
      await _removeDietSubcollection(dietId);
    } catch (e) {
      print('Erro ao remover dieta: $e');
      rethrow;
    }
  }

  Future<void> _removeDietSubcollection(String dietId) async {
    final snapshot = await _db
        .collection('diets')
        .doc(dietId)
        .collection('meal_items')
        .get();
    final WriteBatch batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> updateMealItem(String path, Map<String, dynamic> data) async {
    try {
      await _db.doc(path).update(data);
    } catch (e) {
      print('Erro ao ATUALIZAR item: $e');
      rethrow;
    }
  }

  Future<void> removeMealItem(String path) async {
    try {
      await _db.doc(path).delete();
    } catch (e) {
      print('Erro ao REMOVER item: $e');
      rethrow;
    }
  }

  Future<List<MealLogItem>> getDailyLogItems(String userId, String date) async {
    try {
      final snapshot = await _db
          .collection('usuarios')
          .doc(userId)
          .collection('daily_logs')
          .doc(date)
          .collection('meal_items')
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs.map((doc) => MealLogItem.fromSnapshot(doc)).toList();
    } catch (e) {
      print('Erro ao buscar log diário: $e');
      return []; // Retorna lista vazia em caso de erro
    }
  }

  Future<List<MealLogItem>> getDietPlanItems(String dietId) async {
    try {
      final snapshot = await _db
          .collection('diets')
          .doc(dietId)
          .collection('meal_items')
          .orderBy('created_at', descending: false)
          .get();

      return snapshot.docs.map((doc) => MealLogItem.fromSnapshot(doc)).toList();
    } catch (e) {
      print('Erro ao buscar itens do plano de dieta: $e');
      return [];
    }
  }

  Future<List<DietModel>> getUserDiets(String userId) async {
    try {
      final userRef = _db.collection('usuarios').doc(userId);

      final snapshot = await _db
          .collection('diets')
          .where('user_id', isEqualTo: userRef) // <-- string
          .get();

      print(
        'getUserDiets: found ${snapshot.docs.length} diet(s) for user $userId',
      );

      snapshot.docs.map((doc) => print(doc.data())).toList();

      List<DietModel> diets = snapshot.docs
          .map((doc) => DietModel.fromSnapshot(doc))
          .toList();
      print("!!!!!!!!!!!!DESGÇRA!!!!!!!!!!!!!!!!!!!!!");
      print(diets);
      return diets;
    } catch (e) {
      print('Erro ao buscar dietas: $e');
      return [];
    }
  }

  Future<DietModel> createDiet({
    required String name,
    required String userId,
    required String creatorId,
  }) async {
    try {
      final newDietMap = {
        'name': name,
        'user_id': _db.collection('usuarios').doc(userId),
        'creator_id': _db.collection('usuarios').doc(creatorId),
        'created_at': FieldValue.serverTimestamp(),
      };

      final docRef = await _db.collection('diets').add(newDietMap);

      return DietModel(
        id: docRef.id,
        name: name,
        userId: userId,
        creatorId: creatorId,
        createdAt: DateTime.now(),
        mealItems: [],
      );
    } catch (e) {
      print('Erro ao criar dieta: $e');
      rethrow;
    }
  }

  Future<MealLogItem> addMealItemToDailyLog({
    required String userId,
    required MealLogItem mealItem,
    required String date,
  }) async {
    try {
      final mealItemMap = mealItem.toMap();
      final collectionRef = _db
          .collection('usuarios')
          .doc(userId)
          .collection('daily_logs')
          .doc(date)
          .collection('meal_items');

      final docRef = await collectionRef.add(mealItemMap);
      return mealItem.copyWith(id: docRef.id);
    } catch (e) {
      print('Erro ao adicionar item de refeição: $e');
      rethrow;
    }
  }

  Future<MealLogItem> addMealItemToDiet({
    required String dietId,
    required MealLogItem mealItem,
  }) async {
    try {
      final mealItemMap = mealItem.toMap();
      final collectionRef = _db
          .collection('diets')
          .doc(dietId)
          .collection('meal_items');
      final docRef = await collectionRef.add(mealItemMap);
      return mealItem.copyWith(id: docRef.id);
    } catch (e) {
      print('Erro ao adicionar item de refeição: $e');
      rethrow;
    }
  }

  Future<List<MealItemModel>> getMealItemsForDiet(String dietId) async {
    try {
      final dietRef = _db.collection('diets').doc(dietId);
      final snapshot = await dietRef.collection('meal_items').get();

      return snapshot.docs
          .map((doc) => MealItemModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      print('Erro ao buscar itens de refeição: $e');
      return [];
    }
  }

  //========================= FIM DIETAS =========================//

  //========================= INÍCIO ALIMENTOS =========================//

  Future<FoodModel> getFoodById(String id) async {
    try {
      final docSnapshot = await _db.collection('alimentos_pt').doc(id).get();
      if (docSnapshot.exists) {
        return FoodModel.fromMap(docSnapshot.data() as Map<String, dynamic>);
      } else {
        throw Exception('Alimento com ID $id não encontrado.');
      }
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO getFoodById !!!!!!!!!!!!!!');
      print(e.toString());
      rethrow;
    }
  }

  Future<List<FoodModel>> getFoodsByIds(List<String> ids) async {
    if (ids.isEmpty) {
      return [];
    }
    try {
      final snapshot = await _db
          .collection('alimentos_pt')
          .where('', whereIn: ids)
          .get();
      final Map<String, FoodModel> foodMap = {
        for (var doc in snapshot.docs) doc.id: FoodModel.fromMap(doc.data()),
      };
      List<FoodModel> orderedList = [];
      for (String id in ids) {
        if (foodMap.containsKey(id)) {
          orderedList.add(foodMap[id]!);
        }
      }
      return orderedList;
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO getFoodsByIds !!!!!!!!!!!!!!');
      print(e.toString());
      return [];
    }
  }

  Future<List<FoodModel>> searchFoods(String query) async {
    try {
      Query querySnapshot;
      String searchQuery = query.toLowerCase();

      if (query.isEmpty) {
        querySnapshot = _db.collection('alimentos_pt').limit(20);
      } else {
        querySnapshot = _db
            .collection('alimentos_pt')
            .where('nome_lower', isGreaterThanOrEqualTo: searchQuery)
            .where('nome_lower', isLessThanOrEqualTo: searchQuery + '\uf8ff')
            .limit(20);
      }

      final snapshot = await querySnapshot.get();

      final list = snapshot.docs.map((doc) {
        return FoodModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
      return list;
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO FIRESTORE SERVICE !!!!!!!!!!!!!!');
      print(e.toString());
      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
      return [];
    }
  }

  //========================= FIM ALIMENTOS =========================//
}
