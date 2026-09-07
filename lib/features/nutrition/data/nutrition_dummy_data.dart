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
          'https://images.pexels.com/photos/4715674/pexels-photo-4715674.jpeg',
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
      image: 'https://images.pexels.com/photos/12263087/pexels-photo-12263087.jpeg',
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
      image: 'https://images.pexels.com/photos/34035529/pexels-photo-34035529.jpeg',
    ),
  ];
}
