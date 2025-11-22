import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:diacritic/diacritic.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/food_model.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/services/daily_service.dart';

class DietasService {
  final DailyService _dailyService;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  DietasService(this._dailyService);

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

  Future<void> removeMealItemFromLog({
    required String userId,
    required String date,
    required String itemId,
  }) async {
    await _dailyService.removeMealItemFromLog(
      userId: userId,
      date: date,
      itemId: itemId,
    );
  }

  Future<List<DietModel>> getUserDiets(String userId) async {
    try {
      final userRef = _db.collection('users').doc(userId);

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
        'user_id': _db.collection('users').doc(userId),
        'creator_id': _db.collection('users').doc(creatorId),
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
    return await _dailyService.addMealItemToDailyLog(
      userId: userId,
      mealItem: mealItem,
      date: date,
    );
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
      String searchQuery = _normalizeText(query);

      if (query.isEmpty) {
        querySnapshot = _db.collection('alimentos_pt').limit(20);
      } else {
        String firstWord = searchQuery.split(' ')[0];
        querySnapshot = _db
            .collection('alimentos_pt')
            .where('keywords', arrayContains: firstWord)
            .limit(20);
      }

      final snapshot = await querySnapshot.get();

      final list = snapshot.docs.map((doc) {
        return FoodModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
      return list;
    } catch (e) {
      print('!!!!!!!!!!!!!! ERRO NO DIETAS SERVICE !!!!!!!!!!!!!!');
      print(e.toString());
      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
      return [];
    }
  }

  String _normalizeText(String text) {
    String textWithoutDiacritics = removeDiacritics(text);
    String lowerText = textWithoutDiacritics.toLowerCase();
    String cleanedText = lowerText.replaceAll(RegExp(r'[^a-z\s-]'), '');
    return cleanedText.trim();
  }
}
