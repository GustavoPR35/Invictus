class FoodModel {
  final int id;
  final String? nome;
  final int? calorias;
  final double? carboidratos;
  final double? proteinas;
  final double? gorduras;
  FoodModel({
    required this.id,
    this.nome,
    this.calorias,
    this.carboidratos,
    this.proteinas,
    this.gorduras,
  });
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'nome': nome,
      'calorias': calorias,
      'carboidratos': carboidratos,
      'proteinas': proteinas,
      'gorduras': gorduras,
    };
  }

  factory FoodModel.fromMap(Map<String, dynamic> map) {
    return FoodModel(
      id: map['id'] as int,
      nome: map['nome'] as String?,
      calorias: map['calorias'] as int?,
      carboidratos: map['carboidratos'] as double?,
      proteinas: map['proteinas'] as double?,
      gorduras: map['gorduras'] as double?,
    );
  }

  FoodModel copyWith({
    int? id,
    String? nome,
    int? calorias,
    double? carboidratos,
    double? proteinas,
    double? gorduras,
  }) {
    return FoodModel(
      id: id ?? this.id,
      nome: nome ?? this.nome,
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
      nome: $nome,
      calorias: $calorias,
      carboidratos: $carboidratos,
      proteinas: $proteinas,
      gorduras: $gorduras,
    )''';
  }
}
