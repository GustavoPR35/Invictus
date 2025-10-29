import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/food_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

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
          doc.id: FoodModel.fromMap(doc.data() as Map<String, dynamic>),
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
