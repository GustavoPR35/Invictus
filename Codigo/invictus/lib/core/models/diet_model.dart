import 'package:cloud_firestore/cloud_firestore.dart';

class DietModel {
  final String id;
  final String name;
  final String userId;
  final String creatorId;

  DietModel({
    required this.id,
    required this.name,
    required this.userId,
    required this.creatorId,
  });

  factory DietModel.defaultDiet() {
    return DietModel(
      id: 'daily_default',
      name: 'Diário',
      userId: '',
      creatorId: '',
    );
  }

  factory DietModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DietModel(
      id: doc.id,
      name: data['name'] ?? '',
      userId: (data['user_id'] as DocumentReference).id,
      creatorId: (data['creator_id'] as DocumentReference).id,
    );
  }

  Map<String, dynamic> toMap(FirebaseFirestore db) {
    return {
      'name': name,
      'user_id': db.collection('users').doc(userId),
      'creator_id': db.collection('users').doc(creatorId),
      'created_at': FieldValue.serverTimestamp(),
    };
  }
}
