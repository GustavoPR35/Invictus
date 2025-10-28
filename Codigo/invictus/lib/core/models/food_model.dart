import 'package:invictus/core/models/selectable_item.dart';

class FoodModel extends SelectableItem {
  final int? calorias;
  final double? carboidratos;
  final double? proteinas;
  final double? gorduras;
  FoodModel({
    required String id,
    required String title,
    this.calorias,
    this.carboidratos,
    this.proteinas,
    this.gorduras,
  }) : super(
         id: id,
         title: title,
         subtitle:
             "${calorias!.toStringAsFixed(0)} kcal | ${proteinas!.toStringAsFixed(1)}g Prot",
       );
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'nome': title,
      'calorias': calorias,
      'carboidratos': carboidratos,
      'proteinas': proteinas,
      'gorduras': gorduras,
    };
  }

  factory FoodModel.fromMap(Map<String, dynamic> map) {
    final int numericId = map['id'] ?? 0;
    return FoodModel(
      id: numericId.toString(),
      title: map['nome'] as String,
      calorias: map['calorias'] as int?,
      carboidratos: map['carboidratos'] as double?,
      proteinas: map['proteinas'] as double?,
      gorduras: map['gorduras'] as double?,
    );
  }

  FoodModel copyWith({
    String? id,
    String? title,
    int? calorias,
    double? carboidratos,
    double? proteinas,
    double? gorduras,
  }) {
    return FoodModel(
      id: id ?? this.id,
      title: title ?? this.title,
      calorias: calorias ?? this.calorias,
      carboidratos: carboidratos ?? this.carboidratos,
      proteinas: proteinas ?? this.proteinas,
      gorduras: gorduras ?? this.gorduras,
    );
  }

  @override
  String toString() {
    return '''FoodModel(
      id: $id,
      nome: $title,
      calorias: $calorias,
      carboidratos: $carboidratos,
      proteinas: $proteinas,
      gorduras: $gorduras,
    )''';
  }
}
