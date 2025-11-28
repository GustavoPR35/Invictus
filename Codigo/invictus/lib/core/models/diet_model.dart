import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/food_item.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/user_model.dart';

class DietModel extends SelectableItem {
  final String userId;
  final String creatorId;
  final DateTime createdAt;
  final String name;
  final List<MealItemModel> mealItems;

  DietModel({
    required String id,
    required this.userId,
    required this.creatorId,
    required this.createdAt,
    required this.name,
    required this.mealItems,
  }) : super(
         id: id,
         title: name,
         subtitle: "Plano alimentar", // pode personalizar depois
       );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'creator_id': creatorId,
      'name': name,
      'created_at': createdAt,
      'meal_items': {for (var item in mealItems) item.id: item.toMap()},
    };
  }

  factory DietModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final mealItemsMap = data['meal_items'] as Map<String, dynamic>? ?? {};

    final userRef = data['user_id'];
    final creatorRef = data['creator_id'];

    DietModel model = DietModel(
      id: doc.id,
      userId: userRef is DocumentReference
          ? userRef.id
          : userRef?.toString() ?? '',
      creatorId: creatorRef is DocumentReference
          ? creatorRef.id
          : creatorRef?.toString() ?? '',
      name: data['name'] ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      mealItems: mealItemsMap.entries.map((e) {
        return MealItemModel.fromMap(e.key, e.value);
      }).toList(),
    );
    return model;
  }

  factory DietModel.fromMap(String id, Map<String, dynamic> map) {
    final mealItemsMap = map['meal_items'] as Map<String, dynamic>? ?? {};

    return DietModel(
      id: id,
      userId: map['user_id'].toString(),
      creatorId: map['creator_id'].toString(),
      name: map['name'] ?? '',
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      mealItems: mealItemsMap.entries.map((e) {
        return MealItemModel.fromMap(e.key, e.value);
      }).toList(),
    );
  }

  factory DietModel.defaultDiet() {
    return DietModel(
      id: 'daily',
      userId: 'default_user',
      creatorId: 'default_creator',
      name: 'Diário',
      createdAt: DateTime.now(),
      mealItems: [],
    );
  }

  factory DietModel.defaultDietFromUser(UserModel user) {
    return DietModel(
      id: 'daily',
      userId: user.uid,
      creatorId: user.uid,
      name: 'Diário',
      createdAt: DateTime.now(),
      mealItems: [],
    );
  }

  DietModel copyWith({
    String? id,
    String? userId,
    String? creatorId,
    String? name,
    List<MealItemModel>? mealItems,
  }) {
    return DietModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      creatorId: creatorId ?? this.creatorId,
      createdAt: createdAt,
      name: name ?? this.name,
      mealItems: mealItems ?? this.mealItems,
    );
  }

  @override
  String toString() {
    return '''DietModel(
      id: $id,
      user_id: $userId,
      creator_id: $creatorId,
      created_at: $createdAt,
      name: $name,
      mealItems: $mealItems,
    )''';
  }
}

class MealItemModel {
  final String id;
  final String mealTime;
  final List<FoodItem> items;

  MealItemModel({
    required this.id,
    required this.mealTime,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {'meal_time': mealTime, 'items': items};
  }

  factory MealItemModel.fromMap(String id, Map<String, dynamic> map) {
    return MealItemModel(
      id: id,
      mealTime: map['meal_time'] ?? '',
      items: List<FoodItem>.from(map['items'] ?? []),
    );
  }

  MealItemModel copyWith({
    String? id,
    String? mealTime,
    List<FoodItem>? items,
  }) {
    return MealItemModel(
      id: id ?? this.id,
      mealTime: mealTime ?? this.mealTime,
      items: items ?? this.items,
    );
  }

  @override
  String toString() {
    return '''MealItemModel(
      id: $id,
      mealTime: $mealTime,
      items: $items
    )''';
  }
}
