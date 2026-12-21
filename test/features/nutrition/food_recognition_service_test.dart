import 'package:fitnessapp/features/nutrition/services/food_recognition_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FoodRecognitionResult', () {
    test('parses single-item meal JSON accurately', () {
      final result = FoodRecognitionResult.fromJson({
        'isFood': true,
        'mealName': 'Masala Dosa',
        'confidence': 'high',
        'notes': 'Estimated 1 medium dosa with potato filling',
        'items': [
          {
            'name': 'Masala Dosa',
            'servingSize': 180,
            'servingUnit': 'g',
            'calories': 320,
            'protein': 7.5,
            'carbs': 48,
            'fat': 11,
          },
        ],
      });

      expect(result.isFood, isTrue);
      expect(result.mealName, 'Masala Dosa');
      expect(result.confidence, 'high');
      expect(result.items, hasLength(1));

      final combined = result.toCombinedFoodModel(idPrefix: 'test');
      expect(combined.id, 'test_0');
      expect(combined.name, 'Masala Dosa');
      expect(combined.servingSize, 180);
      expect(combined.servingUnit, 'g');
      expect(combined.calories, 320);
      expect(combined.protein, 7.5);
    });

    test('combines multi-item plate totals accurately', () {
      final result = FoodRecognitionResult.fromJson({
        'isFood': true,
        'mealName': 'Chicken Rice Bowl',
        'confidence': 'medium',
        'notes': 'Estimated 150g chicken and 1 cup rice',
        'items': [
          {
            'name': 'Grilled Chicken',
            'servingSize': 150,
            'servingUnit': 'g',
            'calories': 248,
            'protein': 46.5,
            'carbs': 0,
            'fat': 5.4,
          },
          {
            'name': 'Cooked Rice',
            'servingSize': 180,
            'servingUnit': 'g',
            'calories': 234,
            'protein': 4.3,
            'carbs': 50.8,
            'fat': 0.5,
          },
        ],
      });

      expect(result.isFood, isTrue);
      expect(result.items, hasLength(2));

      final combined = result.toCombinedFoodModel(idPrefix: 'plate');
      expect(combined.name, 'Chicken Rice Bowl');
      expect(combined.servingSize, 1);
      expect(combined.servingUnit, 'plate');
      expect(combined.calories, closeTo(482, 0.01));
      expect(combined.protein, closeTo(50.8, 0.01));
      expect(combined.carbs, closeTo(50.8, 0.01));
      expect(combined.fat, closeTo(5.9, 0.01));
    });

    test('handles non-food and malformed payloads safely', () {
      final nonFood = FoodRecognitionResult.fromJson({
        'isFood': false,
        'mealName': '',
        'confidence': 'low',
        'items': [],
      });
      expect(nonFood.isFood, isFalse);
      expect(nonFood.items, isEmpty);

      final malformed = FoodRecognitionResult.fromJson({
        'isFood': true,
        'confidence': 'unknown_value',
        'items': [
          {
            'name': '',
            'servingSize': 'not-a-number',
            'calories': '-50',
            'protein': '12.5',
            'carbs': null,
            'fat': 3,
          },
        ],
      });
      expect(malformed.isFood, isTrue);
      expect(malformed.confidence, 'medium');
      expect(malformed.items.first.name, 'Food item');
      expect(malformed.items.first.servingSize, 100);
      expect(malformed.items.first.calories, 0);
      expect(malformed.items.first.protein, 12.5);
      expect(malformed.items.first.carbs, 0);
      expect(malformed.items.first.fat, 3);
    });
  });
}
