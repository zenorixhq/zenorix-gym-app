import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/food_details_screen.dart';

class FoodDetailsArgs {
  final FoodModel food;
  final FoodDetailsMode mode;
  final String? dateText;
  final MealType? mealType;

  const FoodDetailsArgs({
    required this.food,
    required this.mode,
    this.dateText,
    this.mealType,
  });
}
