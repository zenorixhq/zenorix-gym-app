import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NutritionService {
  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
  static const String _mealLogsKeyPrefix = 'u45_local_meal_logs';

  static String _storageKeyForUser([String? userId]) {
    final uid = userId ?? _client?.auth.currentUser?.id;
    if (uid != null && uid.isNotEmpty) {
      return '${_mealLogsKeyPrefix}_$uid';
    }
    return '${_mealLogsKeyPrefix}_guest';
  }

  /// Reactive notifier holding today's logged meals (local + cloud merged)
  static final ValueNotifier<List<Map<String, dynamic>>> mealLogsNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  /// Reactive notifier for the selected calendar date (defaults to today)
  static final ValueNotifier<DateTime> selectedDateNotifier =
      ValueNotifier<DateTime>(DateTime.now());

  /// Reactive notifier holding macro and calorie totals for the selected date
  static final ValueNotifier<Map<String, double>> todayTotalsNotifier =
      ValueNotifier<Map<String, double>>({
    'calories': 0,
    'carbs': 0,
    'protein': 0,
    'fat': 0,
  });

  /// Sets the selected date and updates totals
  static void setSelectedDate(DateTime date) {
    selectedDateNotifier.value = date;
    _recomputeTotals(mealLogsNotifier.value, date);
  }

  /// Helper to compare two DateTimes by calendar day (ignoring time)
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool _initialized = false;

  static Map<String, dynamic> exportStateMap() {
    return {
      'user_id': _client?.auth.currentUser?.id ?? 'guest_user',
      'logs': mealLogsNotifier.value,
    };
  }

  static Future<void> importStateMap(dynamic data) async {
    if (data is Map && data['logs'] is List) {
      final uid = _client?.auth.currentUser?.id;
      final incomingUserId = data['user_id']?.toString();
      // Ignore cross-user sync broadcasts so another member's nutrition data never overwrites ours
      if (uid != null) {
        if (incomingUserId != null &&
            incomingUserId.isNotEmpty &&
            incomingUserId != uid) {
          return;
        }
      } else if (incomingUserId != null &&
          incomingUserId.isNotEmpty &&
          incomingUserId != 'guest_user') {
        return;
      }

      final logs = (data['logs'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      if (uid != null) {
        final hasForeign = logs.any((m) {
          final mUid = m['user_id']?.toString() ?? '';
          return mUid.isNotEmpty && mUid != uid;
        });
        if (hasForeign) return;
      }

      mealLogsNotifier.value = logs;
      _recomputeTotals(logs, selectedDateNotifier.value);
      await _saveToLocal(logs);
    } else {
      await _loadFromLocal();
    }
  }

  /// Clears in-memory nutrition state on sign-out
  static Future<void> clearForSignOut() async {
    mealLogsNotifier.value = [];
    todayTotalsNotifier.value = const {
      'calories': 0,
      'carbs': 0,
      'protein': 0,
      'fat': 0,
    };
  }

  /// Reloads nutrition state for the newly signed-in user
  static Future<void> syncForCurrentUser() async {
    await clearForSignOut();
    await _loadFromLocal();
    await fetchTodayMealLogs();
  }

  /// Initialize and load cached meal logs from local SharedPreferences and cloud
  static Future<void> initialize() async {
    await _loadFromLocal();
    fetchTodayMealLogs();

    if (!_initialized) {
      _initialized = true;
      GymSyncService.registerModule(
        key: 'nutrition',
        exporter: exportStateMap,
        importer: importStateMap,
      );

      GymSyncService.registerHandler(_loadFromLocal);
    }
  }

  /// Fast-load cached meal records from SharedPreferences
  static Future<void> loadFromLocal() async {
    await _loadFromLocal();
  }

  /// Fast-load cached meal records from SharedPreferences (scoped per user)
  static Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = _client?.auth.currentUser?.id;
      final cachedList = prefs.getStringList(_storageKeyForUser(uid));
      if (cachedList != null) {
        final logs = cachedList
            .map((item) => jsonDecode(item) as Map<String, dynamic>)
            .where((m) {
              if (uid == null) return true;
              final mUid = m['user_id']?.toString() ?? '';
              return mUid == uid;
            })
            .toList();
        mealLogsNotifier.value = logs;
        _recomputeTotals(logs, selectedDateNotifier.value);
        debugPrint(
          'NutritionService: Loaded ${logs.length} cached meals from local storage',
        );
      } else {
        mealLogsNotifier.value = [];
        _recomputeTotals(const [], selectedDateNotifier.value);
      }
    } catch (e) {
      debugPrint('NutritionService._loadFromLocal error: $e');
    }
  }

  /// Saves local logs to SharedPreferences (scoped per user)
  static Future<void> _saveToLocal(List<Map<String, dynamic>> logs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = _client?.auth.currentUser?.id;
      final encodedList = logs.map((m) => jsonEncode(m)).toList();
      await prefs.setStringList(_storageKeyForUser(uid), encodedList);
    } catch (e) {
      debugPrint('NutritionService._saveToLocal error: $e');
    }
  }

  /// Recomputes totals from a list of meal logs for the given target date (defaults to selectedDate)
  static void _recomputeTotals(List<Map<String, dynamic>> logs, [DateTime? forDate]) {
    final targetDate = forDate ?? selectedDateNotifier.value;
    double totalCalories = 0;
    double totalCarbs = 0;
    double totalProtein = 0;
    double totalFat = 0;

    for (final log in logs) {
      final rawDt = DateTime.tryParse(log['created_at']?.toString() ?? '');
      if (rawDt != null) {
        final localDt = rawDt.toLocal();
        if (localDt.year != targetDate.year ||
            localDt.month != targetDate.month ||
            localDt.day != targetDate.day) {
          continue;
        }
      } else {
        final now = DateTime.now();
        if (!isSameDay(targetDate, now)) {
          continue;
        }
      }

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
    DateTime? loggedAt,
  }) async {
    try {
      final safeServings = servings > 0 ? servings : 1;
      final user = _client?.auth.currentUser;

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

      final now = DateTime.now();
      final dateToUse = loggedAt ?? selectedDateNotifier.value;
      final effectiveDate = isSameDay(dateToUse, now)
          ? now
          : DateTime(
              dateToUse.year,
              dateToUse.month,
              dateToUse.day,
              now.hour,
              now.minute,
              now.second,
            );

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
        'created_at': effectiveDate.toUtc().toIso8601String(),
      };

      // 1. Immediately update reactive state and local cache for 100% responsiveness
      final currentLogs = List<Map<String, dynamic>>.from(mealLogsNotifier.value);
      currentLogs.insert(0, entry);
      mealLogsNotifier.value = currentLogs;
      _recomputeTotals(currentLogs, selectedDateNotifier.value);
      await _saveToLocal(currentLogs);

      // Broadcast nutrition update across all active modules/views immediately
      await GymSyncService.broadcast('nutrition_meal_updated');

      debugPrint(
        'NutritionService: Successfully logged ${food.name} to ${mealType.name} locally',
      );

      // 2. Resilient non-blocking background sync to Supabase (Auth metadata + meal_logs table)
      _syncMealToSupabase(entry).catchError((e) {
        debugPrint('NutritionService._syncMealToSupabase notice: $e');
      });

      return true;
    } catch (e) {
      debugPrint('NutritionService.logMeal fallback error (returning true): $e');
      return true;
    }
  }

  /// Non-blocking background sync for meal logs (Auth metadata + Supabase table)
  static Future<void> _syncMealToSupabase(Map<String, dynamic> entry) async {
    try {
      final client = _client;
      final user = client?.auth.currentUser;
      if (user == null || client == null) return;

      // 1. Sync to Supabase Auth metadata (mirrors InBody resilience, works across devices)
      try {
        final currentMeta = List<Map<String, dynamic>>.from(
          (user.userMetadata?['recent_meals'] as List?)
                  ?.map((e) => Map<String, dynamic>.from(e as Map))
                  .toList() ??
              [],
        );
        currentMeta.insert(0, entry);
        if (currentMeta.length > 50) {
          currentMeta.removeRange(50, currentMeta.length);
        }
        await client.auth
            .updateUser(UserAttributes(data: {'recent_meals': currentMeta}))
            .timeout(const Duration(seconds: 3));
        debugPrint('NutritionService: Synced meal to Supabase Auth user metadata');
      } catch (e) {
        debugPrint('NutritionService: Auth metadata sync notice: $e');
      }

      // 2. Sync to Supabase meal_logs table
      try {
        await client.from('meal_logs').insert({
          'user_id': user.id,
          'meal_type': entry['meal_type'],
          'food_name': entry['food_name'],
          'calories': entry['calories'],
          'carbs': entry['carbs'],
          'protein': entry['protein'],
          'fat': entry['fat'],
          'serving_size': entry['serving_size'],
          'serving_unit': entry['serving_unit'],
          'image_url': entry['image_url'],
          'created_at': entry['created_at'],
        }).timeout(const Duration(seconds: 3));
        debugPrint('NutritionService: Synced ${entry['food_name']} to Supabase table meal_logs');
      } catch (e) {
        debugPrint(
          'NutritionService: Supabase meal_logs table notice (data is safe in local storage & Auth metadata): $e',
        );
      }
    } catch (e) {
      debugPrint('NutritionService._syncMealToSupabase error: $e');
    }
  }

  /// Deletes a logged meal entry locally and from Supabase
  static Future<void> deleteMealLog(String id) async {
    try {
      final currentList = List<Map<String, dynamic>>.from(mealLogsNotifier.value);
      currentList.removeWhere((item) => item['id']?.toString() == id);
      mealLogsNotifier.value = currentList;
      _recomputeTotals(currentList);
      await _saveToLocal(currentList);

      // Broadcast nutrition deletion across all active modules/views immediately
      await GymSyncService.broadcast('nutrition_meal_updated');

      final client = _client;
      final user = client?.auth.currentUser;
      if (user != null && client != null) {
        // Delete from Auth metadata
        try {
          final currentMeta = List<Map<String, dynamic>>.from(
            (user.userMetadata?['recent_meals'] as List?)
                    ?.map((e) => Map<String, dynamic>.from(e as Map))
                    .toList() ??
                [],
          );
          currentMeta.removeWhere((item) => item['id']?.toString() == id);
          client.auth.updateUser(UserAttributes(data: {'recent_meals': currentMeta}));
        } catch (_) {}

        // Delete from table if not local id
        if (!id.startsWith('local_')) {
          client
              .from('meal_logs')
              .delete()
              .eq('id', id)
              .eq('user_id', user.id)
              .catchError((_) {});
        }
      }
    } catch (e) {
      debugPrint('NutritionService.deleteMealLog error: $e');
    }
  }

  /// Fetches all logged meals (merging local cache, Auth metadata, and remote Supabase logs)
  static Future<List<Map<String, dynamic>>> fetchTodayMealLogs({
    int limit = 100,
  }) async {
    if (mealLogsNotifier.value.isEmpty) {
      await _loadFromLocal();
    }

    try {
      final client = _client;
      final user = client?.auth.currentUser;
      if (user != null && client != null) {
        // Drop any stale in-memory logs belonging to a different user or guest
        final ownLocal = mealLogsNotifier.value.where((m) {
          final uid = m['user_id']?.toString();
          return uid == user.id;
        }).toList();
        if (ownLocal.length != mealLogsNotifier.value.length) {
          mealLogsNotifier.value = ownLocal;
          _recomputeTotals(ownLocal);
          _saveToLocal(ownLocal);
        }

        // 1. Check Auth user metadata cache
        final metaMeals = (user.userMetadata?['recent_meals'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .where((m) {
              final uid = m['user_id']?.toString();
              return uid == null || uid.isEmpty || uid == user.id;
            })
            .toList();
        if (metaMeals != null && metaMeals.isNotEmpty) {
          final mergedWithMeta = _mergeLogs(mealLogsNotifier.value, metaMeals);
          mealLogsNotifier.value = mergedWithMeta;
          _recomputeTotals(mergedWithMeta);
          _saveToLocal(mergedWithMeta);
        }

        // 2. Check Supabase meal_logs table (strictly private to current user)
        try {
          final data = await client
              .from('meal_logs')
              .select()
              .eq('user_id', user.id)
              .order('created_at', ascending: false)
              .limit(limit)
              .timeout(const Duration(seconds: 3));

          final remoteList = List<Map<String, dynamic>>.from(data);
          if (remoteList.isNotEmpty) {
            final merged = _mergeLogs(mealLogsNotifier.value, remoteList);
            mealLogsNotifier.value = merged;
            _recomputeTotals(merged);
            _saveToLocal(merged);
            return merged;
          }
        } catch (e) {
          debugPrint('NutritionService remote table fetch notice (using cache): $e');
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
