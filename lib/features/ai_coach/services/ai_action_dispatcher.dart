import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/services/custom_routine_service.dart';

class AiActionResult {
  final String receiptTitle;
  final String receiptSubtitle;
  final String? targetRoute;

  const AiActionResult({
    required this.receiptTitle,
    required this.receiptSubtitle,
    this.targetRoute,
  });
}

class AiActionDispatcher {
  static MealType _parseMealType(String? raw) {
    switch ((raw ?? '').toLowerCase()) {
      case 'breakfast':
        return MealType.breakfast;
      case 'lunch':
        return MealType.lunch;
      case 'dinner':
        return MealType.dinner;
      default:
        return MealType.snacks;
    }
  }

  static Future<AiActionResult?> execute(Map<String, dynamic>? action) async {
    if (action == null) return null;
    final type = action['type']?.toString() ?? 'none';

    if (type == 'create_routine') {
      final title = action['title']?.toString().trim();
      final rawList = action['exercises'] as List? ?? const [];
      final exercises = rawList.map((e) {
        final m = e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{};
        return WorkoutExercise(
          title: m['title']?.toString() ?? 'Exercise',
          image: 'assets/images/workout/chest.png',
          sets: m['sets']?.toString() ?? '3',
          reps: m['reps']?.toString() ?? '10',
          recommendedWeight: m['weight']?.toString() ?? 'Moderate',
          primaryMuscle: m['muscle']?.toString() ?? 'Full Body',
        );
      }).toList();

      if (exercises.isEmpty) return null;
      final created = await CustomRoutineService.createRoutine(
        title: (title != null && title.isNotEmpty) ? title : 'AI Custom Split',
        exercises: exercises,
        category: 'AI Coach',
      );
      return AiActionResult(
        receiptTitle: 'Added "${created.title}"',
        receiptSubtitle: '${exercises.length} exercises saved to My Routines',
      );
    }

    if (type == 'log_meal') {
      final name = action['title']?.toString().trim() ?? 'Logged Meal';
      final cal = (action['calories'] as num?)?.toDouble() ?? 150;
      final protein = (action['protein'] as num?)?.toDouble() ?? 10;
      final carbs = (action['carbs'] as num?)?.toDouble() ?? 5;
      final fat = (action['fat'] as num?)?.toDouble() ?? 5;
      final mealType = _parseMealType(action['mealType']?.toString());

      final ok = await NutritionService.logMeal(
        mealType: mealType,
        food: FoodModel(
          id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          servingSize: 1,
          servingUnit: 'serving',
          calories: cal,
          carbs: carbs,
          protein: protein,
          fat: fat,
        ),
      );
      if (!ok) return null;
      return AiActionResult(
        receiptTitle: 'Logged "$name"',
        receiptSubtitle:
            '${cal.round()} kcal · ${protein.round()}g P · ${mealType.name}',
      );
    }

    return null;
  }
}
