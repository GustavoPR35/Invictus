import 'package:cloud_firestore/cloud_firestore.dart';

enum FriendshipStatus { pending, accepted, rejected }

class FriendshipModel {
  final String id;
  final String senderId;
  final String receiverId;
  final FriendshipStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  FriendshipModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'status': status.name,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory FriendshipModel.fromMap(Map<String, dynamic> map) {
    DateTime? createdAt;
    if (map['createdAt'] != null) {
      createdAt = (map['createdAt'] as Timestamp).toDate();
    }
    DateTime? updatedAt;
    if (map['updatedAt'] != null) {
      updatedAt = (map['updatedAt'] as Timestamp).toDate();
    }

    return FriendshipModel(
      id: map['id'] as String,
      senderId: map['senderId'] as String,
      receiverId: map['receiverId'] as String,
      status: FriendshipStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => FriendshipStatus.pending,
      ),
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt,
    );
  }

  FriendshipModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    FriendshipStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FriendshipModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Retorna o ID do outro usuário na amizade
  String getOtherUserId(String currentUserId) {
    return senderId == currentUserId ? receiverId : senderId;
  }

  @override
  String toString() {
    return 'FriendshipModel(id: $id, senderId: $senderId, receiverId: $receiverId, status: $status)';
  }
}
