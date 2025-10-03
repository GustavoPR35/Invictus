class FoodItem {
  final String name;
  final double quantity;
  final String quantityType; // g, ml, unidade, etc.
  final double kcalPerUnit; // kcal por 1 unidade da quantidade

  const FoodItem({
    required this.name,
    required this.quantity,
    required this.quantityType,
    required this.kcalPerUnit,
  });

  // Calcula as calorias totais baseado na quantidade
  double get totalKcal => quantity * kcalPerUnit;

  // Formatação para exibição
  String get quantityDisplay =>
      '${quantity.toStringAsFixed(quantity.truncateToDouble() == quantity ? 0 : 1)} $quantityType';
  String get kcalDisplay => '${totalKcal.round()} kcal';
}
