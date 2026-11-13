import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NutritionService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Saves a meal entry to the user's Supabase cloud account
  static Future<bool> logMeal({
    required MealType mealType,
    required FoodModel food,
    int servings = 1,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        debugPrint('NutritionService: No user logged in');
        return false;
      }

      final safeServings = servings > 0 ? servings : 1;

      await _client.from('meal_logs').insert({
        'user_id': user.id,
        'meal_type': mealType.name,
        'food_name': food.name,
        'calories': (food.calories * safeServings).round(),
        'carbs': double.parse((food.carbs * safeServings).toStringAsFixed(1)),
        'protein':
            double.parse((food.protein * safeServings).toStringAsFixed(1)),
        'fat': double.parse((food.fat * safeServings).toStringAsFixed(1)),
        'serving_size': food.servingSize * safeServings,
        'serving_unit': food.servingUnit,
        'image_url': food.image,
        'created_at': DateTime.now().toIso8601String(),
      });

      debugPrint(
        'NutritionService: Successfully logged ${food.name} to ${mealType.name}',
      );
      return true;
    } catch (e) {
      debugPrint('NutritionService error logging meal: $e');
      return false;
    }
  }

  /// Fetches all logged meals for the authenticated user for today
  static Future<List<Map<String, dynamic>>> fetchTodayMealLogs() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return [];

      final now = DateTime.now();
      final startOfDay =
          DateTime(now.year, now.month, now.day).toIso8601String();
      final endOfDay = DateTime(
        now.year,
        now.month,
        now.day,
        23,
        59,
        59,
      ).toIso8601String();

      final data = await _client
          .from('meal_logs')
          .select()
          .eq('user_id', user.id)
          .gte('created_at', startOfDay)
          .lte('created_at', endOfDay)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('NutritionService error fetching today meals: $e');
      return [];
    }
  }

  /// Fetches total calories and macros consumed today
  static Future<Map<String, double>> fetchTodayTotals() async {
    try {
      final logs = await fetchTodayMealLogs();
      double totalCalories = 0;
      double totalCarbs = 0;
      double totalProtein = 0;
      double totalFat = 0;

      for (final log in logs) {
        totalCalories += (log['calories'] as num?)?.toDouble() ?? 0;
        totalCarbs += (log['carbs'] as num?)?.toDouble() ?? 0;
        totalProtein += (log['protein'] as num?)?.toDouble() ?? 0;
        totalFat += (log['fat'] as num?)?.toDouble() ?? 0;
      }

      return {
        'calories': totalCalories,
        'carbs': double.parse(totalCarbs.toStringAsFixed(1)),
        'protein': double.parse(totalProtein.toStringAsFixed(1)),
        'fat': double.parse(totalFat.toStringAsFixed(1)),
      };
    } catch (e) {
      debugPrint('NutritionService error computing totals: $e');
      return {'calories': 0, 'carbs': 0, 'protein': 0, 'fat': 0};
    }
  }
}
