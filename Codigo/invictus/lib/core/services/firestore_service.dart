import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/food_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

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

      List<DietModel> diets = snapshot.docs.map((doc) => DietModel.fromSnapshot(doc)).toList();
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

  Future<MealItemModel> addMealItemToDiet({
    required String dietId,
    required MealItemModel mealItem,
  }) async {
    try {
      final dietRef = _db.collection('diets').doc(dietId);
      final mealItemRef = dietRef.collection('meal_items').doc(mealItem.id);

      final mealItemMap = mealItem.toMap();

      await mealItemRef.set(mealItemMap);

      return mealItem;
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

  Future<List<FoodModel>> getFoodsByIds(List<String> ids) async {
    if (ids.isEmpty) {
      return [];
    }
    try {
      final snapshot = await _db
          .collection('alimentos_pt')
          .where(FieldPath.documentId, whereIn: ids)
          .get();
      final Map<String, FoodModel> foodMap = {
        for (var doc in snapshot.docs)
          doc.id: FoodModel.fromMap(doc.data()),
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
}
