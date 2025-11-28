import 'package:cloud_firestore/cloud_firestore.dart';

class MealLogItem {
  final String id;
  final String mealCategory;
  final DocumentReference foodRef;
  final String foodName;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  MealLogItem({
    required this.id,
    required this.mealCategory,
    required this.foodRef,
    required this.foodName,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  factory MealLogItem.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MealLogItem(
      id: doc.id,
      mealCategory: data['meal_category'] ?? '',
      foodRef: data['food_ref'] as DocumentReference,
      foodName: data['food_name'] ?? '',
      grams: (data['grams'] ?? 0.0).toDouble(),
      calories: (data['calories'] ?? 0.0).toDouble(),
      protein: (data['protein'] ?? 0.0).toDouble(),
      carbs: (data['carbs'] ?? 0.0).toDouble(),
      fats: (data['fats'] ?? 0.0).toDouble(),
    );
  }

  MealLogItem copyWith({
    String? id,
    String? mealCategory,
    DocumentReference? foodRef,
    String? foodName,
    double? grams,
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
  }) {
    return MealLogItem(
      id: id ?? this.id,
      mealCategory: mealCategory ?? this.mealCategory,
      foodRef: foodRef ?? this.foodRef,
      foodName: foodName ?? this.foodName,
      grams: grams ?? this.grams,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'meal_category': mealCategory,
      'food_ref': foodRef,
      'food_name': foodName,
      'grams': grams,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'created_at': FieldValue.serverTimestamp(),
    };
  }

  @override
  String toString() {
    return "Alimento: ${foodName}, Quantidade: ${grams}g, Proteina: ${protein}g, Carbs: ${carbs}g, Fats: ${fats}g\n";
  }
}
