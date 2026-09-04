import 'package:fitnessapp/features/nutrition/models/food_model.dart';

class NutritionDummyData {
  static const foods = [
    FoodModel(
      id: 'food_1',
      name: 'Low-Carb Fat Burner',
      calories: 320,
      protein: 28,
      carbs: 18,
      fat: 14,
      servingSize: 100,
      servingUnit: 'g',
      image:
          'https://foodish-api.com/images/butter-chicken/butter-chicken18.jpg',
    ),
    FoodModel(
      id: 'food_2',
      name: 'Protein Power Bowl',
      calories: 450,
      protein: 35,
      carbs: 42,
      fat: 12,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://foodish-api.com/images/pizza/pizza32.jpg',
    ),
    FoodModel(
      id: 'food_3',
      name: 'Protein Power Bowl',
      calories: 450,
      protein: 35,
      carbs: 42,
      fat: 12,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://foodish-api.com/images/dessert/dessert27.jpg',
    ),
  ];
}
