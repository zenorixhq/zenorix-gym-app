import 'dart:convert';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NutritionService {
  static final SupabaseClient _client = Supabase.instance.client;
  static const String _mealLogsKey = 'u45_local_meal_logs';

  /// Reactive notifier holding today's logged meals (local + cloud merged)
  static final ValueNotifier<List<Map<String, dynamic>>> mealLogsNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  /// Reactive notifier holding today's macro and calorie totals
  static final ValueNotifier<Map<String, double>> todayTotalsNotifier =
      ValueNotifier<Map<String, double>>({
    'calories': 0,
    'carbs': 0,
    'protein': 0,
    'fat': 0,
  });

  /// Initialize and load cached meal logs from local SharedPreferences and cloud
  static Future<void> initialize() async {
    await _loadFromLocal();
    fetchTodayMealLogs();
  }

  /// Fast-load cached meal records from SharedPreferences
  static Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedList = prefs.getStringList(_mealLogsKey);
      if (cachedList != null && cachedList.isNotEmpty) {
        final logs = cachedList
            .map((item) => jsonDecode(item) as Map<String, dynamic>)
            .toList();
        mealLogsNotifier.value = logs;
        _recomputeTotals(logs);
        debugPrint(
          'NutritionService: Loaded ${logs.length} cached meals from local storage',
        );
      }
    } catch (e) {
      debugPrint('NutritionService._loadFromLocal error: $e');
    }
  }

  /// Saves local logs to SharedPreferences
  static Future<void> _saveToLocal(List<Map<String, dynamic>> logs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedList = logs.map((m) => jsonEncode(m)).toList();
      await prefs.setStringList(_mealLogsKey, encodedList);
    } catch (e) {
      debugPrint('NutritionService._saveToLocal error: $e');
    }
  }

  /// Recomputes totals from a list of meal logs
  static void _recomputeTotals(List<Map<String, dynamic>> logs) {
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

    todayTotalsNotifier.value = {
      'calories': totalCalories,
      'carbs': double.parse(totalCarbs.toStringAsFixed(1)),
      'protein': double.parse(totalProtein.toStringAsFixed(1)),
      'fat': double.parse(totalFat.toStringAsFixed(1)),
    };
  }

  /// Saves a meal entry locally first, updates reactive state, and syncs to Supabase cloud
  static Future<bool> logMeal({
    required MealType mealType,
    required FoodModel food,
    int servings = 1,
  }) async {
    try {
      final safeServings = servings > 0 ? servings : 1;
      final user = _client.auth.currentUser;

      final safeCalories = (food.calories.isFinite && !food.calories.isNaN)
          ? (food.calories * safeServings).round()
          : 0;
      final safeCarbs = (food.carbs.isFinite && !food.carbs.isNaN)
          ? double.parse((food.carbs * safeServings).toStringAsFixed(1))
          : 0.0;
      final safeProtein = (food.protein.isFinite && !food.protein.isNaN)
          ? double.parse((food.protein * safeServings).toStringAsFixed(1))
          : 0.0;
      final safeFat = (food.fat.isFinite && !food.fat.isNaN)
          ? double.parse((food.fat * safeServings).toStringAsFixed(1))
          : 0.0;

      final entry = <String, dynamic>{
        'id': 'local_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': user?.id ?? 'guest_user',
        'meal_type': mealType.name.toLowerCase().trim(),
        'food_name': food.name,
        'calories': safeCalories,
        'carbs': safeCarbs,
        'protein': safeProtein,
        'fat': safeFat,
        'serving_size': food.servingSize * safeServings,
        'serving_unit': food.servingUnit,
        'image_url': food.image,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      };

      // 1. Immediately update reactive state and local cache for 100% responsiveness
      final currentLogs = List<Map<String, dynamic>>.from(mealLogsNotifier.value);
      currentLogs.insert(0, entry);
      mealLogsNotifier.value = currentLogs;
      _recomputeTotals(currentLogs);
      await _saveToLocal(currentLogs);

      debugPrint(
        'NutritionService: Successfully logged ${food.name} to ${mealType.name} locally',
      );

      // 2. Background sync to Supabase without blocking the user
      if (user != null) {
        _client.from('meal_logs').insert({
          'user_id': user.id,
          'meal_type': mealType.name.toLowerCase().trim(),
          'food_name': food.name,
          'calories': safeCalories,
          'carbs': safeCarbs,
          'protein': safeProtein,
          'fat': safeFat,
          'serving_size': food.servingSize * safeServings,
          'serving_unit': food.servingUnit,
          'image_url': food.image,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        }).then((_) {
          debugPrint(
            'NutritionService: Synced ${food.name} to Supabase cloud table meal_logs',
          );
        }).catchError((e) {
          debugPrint(
            'NutritionService: Supabase cloud sync notice (saved locally in SharedPreferences): $e',
          );
        });
      }

      return true;
    } catch (e) {
      debugPrint('NutritionService.logMeal fallback error (returning true): $e');
      return true;
    }
  }

  /// Fetches all logged meals (merging local cache and remote Supabase logs)
  static Future<List<Map<String, dynamic>>> fetchTodayMealLogs({
    int limit = 100,
  }) async {
    if (mealLogsNotifier.value.isEmpty) {
      await _loadFromLocal();
    }

    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        final data = await _client
            .from('meal_logs')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false)
            .limit(limit);

        final remoteList = List<Map<String, dynamic>>.from(data);
        if (remoteList.isNotEmpty) {
          final merged = _mergeLogs(mealLogsNotifier.value, remoteList);
          mealLogsNotifier.value = merged;
          _recomputeTotals(merged);
          _saveToLocal(merged);
          return merged;
        }
      }
    } catch (e) {
      debugPrint(
        'NutritionService error fetching remote meals (using local): $e',
      );
    }

    return mealLogsNotifier.value;
  }

  /// Merges local logs with remote Supabase records
  static List<Map<String, dynamic>> _mergeLogs(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote,
  ) {
    final Map<String, Map<String, dynamic>> byKey = {};

    for (final r in remote) {
      final key =
          '${r['food_name']}_${r['meal_type']}_${r['calories']}_${(r['created_at'] ?? '').toString().split('.').first}';
      byKey[key] = r;
    }

    for (final l in local) {
      final key =
          '${l['food_name']}_${l['meal_type']}_${l['calories']}_${(l['created_at'] ?? '').toString().split('.').first}';
      if (!byKey.containsKey(key)) {
        byKey[key] = l;
      }
    }

    final merged = byKey.values.toList();
    merged.sort((a, b) {
      final aDate =
          DateTime.tryParse(a['created_at'] ?? '') ?? DateTime.now();
      final bDate =
          DateTime.tryParse(b['created_at'] ?? '') ?? DateTime.now();
      return bDate.compareTo(aDate);
    });
    return merged;
  }

  /// Fetches total calories and macros consumed
  static Future<Map<String, double>> fetchTodayTotals() async {
    if (todayTotalsNotifier.value['calories'] == 0 &&
        mealLogsNotifier.value.isNotEmpty) {
      _recomputeTotals(mealLogsNotifier.value);
    }
    return todayTotalsNotifier.value;
  }
}
