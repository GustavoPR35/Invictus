import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/food_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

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
