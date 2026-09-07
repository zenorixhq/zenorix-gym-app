import 'package:fitnessapp/features/nutrition/models/meal_type.dart';

class MealTypeConfig {
  final String title;
  final String icon;

  const MealTypeConfig({required this.title, required this.icon});
}

final Map<MealType, MealTypeConfig> mealTypeConfigs = {
  MealType.breakfast: MealTypeConfig(
    title: 'Breakfast',
    icon: "assets/icons/coffee.svg",
  ),

  MealType.lunch: MealTypeConfig(
    title: 'Lunch',
    icon: "assets/icons/rice_bowl.svg",
  ),

  MealType.dinner: MealTypeConfig(
    title: 'Dinner',
    icon: "assets/icons/dish.svg",
  ),

  MealType.snacks: MealTypeConfig(
    title: 'Snacks',
    icon: "assets/icons/apple.svg",
  ),
};
