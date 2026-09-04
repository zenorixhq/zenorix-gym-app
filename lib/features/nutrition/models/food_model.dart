class FoodModel {
  final String id;
  final String name;
  final String? image;
  final double servingSize;
  final String servingUnit;
  final double calories;
  final double carbs;
  final double protein;
  final double fat;

  const FoodModel({
    required this.id,
    required this.name,
    this.image,
    required this.servingSize,
    required this.servingUnit,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
  });
}
