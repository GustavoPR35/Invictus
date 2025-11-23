import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/models/workout_model.dart';

class DailyService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> _updateDailyStatus(
    String userId,
    String date, {
    bool? hasDiet,
    bool? hasWorkout,
  }) async {
    final docRef = _db
        .collection('usuarios')
        .doc(userId)
        .collection('daily_logs')
        .doc(date);

    Map<String, dynamic> data = {};
    if (hasDiet != null) data['hasDiet'] = hasDiet;
    if (hasWorkout != null) data['hasWorkout'] = hasWorkout;

    if (data.isNotEmpty) {
      await docRef.set(data, SetOptions(merge: true));
    }
  }

  Future<void> removeMealItemFromLog({
    required String userId,
    required String date,
    required String itemId,
  }) async {
    final docRef = _db
        .collection('usuarios')
        .doc(userId)
        .collection('daily_logs')
        .doc(date)
        .collection('meal_items')
        .doc(itemId);
    await docRef.delete();
    final snapshot = await _db
        .collection('usuarios')
        .doc(userId)
        .collection('daily_logs')
        .doc(date)
        .collection('meal_items')
        .limit(1)
        .get();
    bool stillHasDiet = snapshot.docs.isNotEmpty;
    await _updateDailyStatus(userId, date, hasDiet: stillHasDiet);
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
      await _updateDailyStatus(userId, date, hasDiet: true);
      return mealItem.copyWith(id: docRef.id);
    } catch (e) {
      print('Erro ao adicionar item de refeição: $e');
      rethrow;
    }
  }

  Future<void> removeExerciseFromDailyLog({
    required String userId,
    required String date,
    required String originalExerciseId,
  }) async {
    try {
      final snapshot = await _db
          .collection('usuarios')
          .doc(userId)
          .collection('daily_logs')
          .doc(date)
          .collection('exercise_items')
          .where('exercise_id', isEqualTo: originalExerciseId)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      final remainingSnapshot = await _db
          .collection('usuarios')
          .doc(userId)
          .collection('daily_logs')
          .doc(date)
          .collection('exercise_items')
          .limit(1)
          .get();

      bool stillHasWorkout = remainingSnapshot.docs.isNotEmpty;
      await _updateDailyStatus(userId, date, hasWorkout: stillHasWorkout);
    } catch (e) {
      print('Erro ao remover exercício do log: $e');
      rethrow;
    }
  }

  Future<Map<String, Map<String, bool>>> getMonthStreaks(String userId) async {
    // Pega todos os logs (você pode filtrar por mês aqui com .where se quiser otimizar)
    final snapshot = await _db
        .collection('usuarios')
        .doc(userId)
        .collection('daily_logs')
        .get();

    Map<String, Map<String, bool>> streaks = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      print(data);
      streaks[doc.id] = {
        'hasDiet': data['hasDiet'] ?? false,
        'hasWorkout': data['hasWorkout'] ?? false,
      };
    }
    return streaks;
  }

  // --------------------  FICHAS --------------------

  Future<void> addExerciseToDailyLog({
    required String userId,
    required String date,
    required WorkoutExerciseModel exercise,
  }) async {
    final exerciseMap = exercise.toMap();
    exerciseMap['completed_at'] = FieldValue.serverTimestamp();
    await _db
        .collection('usuarios')
        .doc(userId)
        .collection('daily_logs')
        .doc(date)
        .collection('exercise_items')
        .add(exerciseMap);

    await _updateDailyStatus(userId, date, hasWorkout: true);
  }
}
