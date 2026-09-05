import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:hugeicons/hugeicons.dart';

class MealTypeConfig {
  final String title;

  final List<List<dynamic>> icon;

  const MealTypeConfig({required this.title, required this.icon});
}

final Map<MealType, MealTypeConfig> mealTypeConfigs = {
  MealType.breakfast: MealTypeConfig(
    title: 'Breakfast',
    icon: HugeIcons.strokeRoundedCoffee03,
  ),

  MealType.lunch: MealTypeConfig(
    title: 'Lunch',
    icon: HugeIcons.strokeRoundedRiceBowl01,
  ),

  MealType.dinner: MealTypeConfig(
    title: 'Dinner',
    icon: HugeIcons.strokeRoundedDish01,
  ),

  MealType.snacks: MealTypeConfig(
    title: 'Snacks',
    icon: HugeIcons.strokeRoundedApple01,
  ),
};
