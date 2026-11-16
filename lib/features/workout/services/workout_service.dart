import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WorkoutService {
  static final SupabaseClient _client = Supabase.instance.client;
  static const String _storageKey = 'u45_local_workout_logs';

  /// Reactive notifier holding the list of recent workout logs (local + remote)
  static final ValueNotifier<List<Map<String, dynamic>>>
  recentWorkoutsNotifier = ValueNotifier<List<Map<String, dynamic>>>([]);

  /// Reactive notifier holding the total completed workout count
  static final ValueNotifier<int> totalWorkoutsCountNotifier =
      ValueNotifier<int>(0);

  /// Initialize and load cached workouts from SharedPreferences and Supabase
  static Future<void> initialize() async {
    await _loadFromLocal();
    fetchRecentWorkouts();
  }

  /// Fast-load cached workouts from local SharedPreferences
  static Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedList = prefs.getStringList(_storageKey);
      if (cachedList != null && cachedList.isNotEmpty) {
        final list = cachedList
            .map((item) => jsonDecode(item) as Map<String, dynamic>)
            .toList();
        recentWorkoutsNotifier.value = list;
        totalWorkoutsCountNotifier.value = list.length;
        debugPrint(
          'WorkoutService: Loaded ${list.length} cached workouts from local storage',
        );
      }
    } catch (e) {
      debugPrint('WorkoutService._loadFromLocal error: $e');
    }
  }

  /// Save workout list to local SharedPreferences
  static Future<void> _saveToLocal(List<Map<String, dynamic>> logs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = logs.map((m) => jsonEncode(m)).toList();
      await prefs.setStringList(_storageKey, encoded);
    } catch (e) {
      debugPrint('WorkoutService._saveToLocal error: $e');
    }
  }

  /// Saves a completed workout session to local storage and syncs to Supabase cloud
  static Future<bool> saveWorkoutLog({
    required String title,
    required int caloriesBurnt,
    required int durationMinutes,
    required int exercisesCompleted,
    String? personalRecord,
  }) async {
    try {
      final user = _client.auth.currentUser;

      final newEntry = <String, dynamic>{
        'id': 'local_${DateTime.now().millisecondsSinceEpoch}',
        'user_id': user?.id ?? 'guest_user',
        'title': title,
        'calories_burnt': caloriesBurnt,
        'duration_minutes': durationMinutes,
        'exercises_completed': exercisesCompleted,
        'personal_record': personalRecord,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      };

      // 1. Immediately update local reactive state for 100% responsiveness
      final currentList = List<Map<String, dynamic>>.from(
        recentWorkoutsNotifier.value,
      );
      currentList.insert(0, newEntry);
      recentWorkoutsNotifier.value = currentList;
      totalWorkoutsCountNotifier.value = currentList.length;

      // 2. Persist to SharedPreferences
      await _saveToLocal(currentList);
      debugPrint(
        'WorkoutService: Workout saved locally ($title, $caloriesBurnt kcal)',
      );

      // 3. Background sync to Supabase without blocking the user
      if (user != null) {
        _client.from('workout_logs').insert({
          'user_id': user.id,
          'title': title,
          'calories_burnt': caloriesBurnt,
          'duration_minutes': durationMinutes,
          'exercises_completed': exercisesCompleted,
          'personal_record': personalRecord,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        }).then((_) {
          debugPrint(
            'WorkoutService: Synced workout log to Supabase table workout_logs',
          );
        }).catchError((e) {
          debugPrint(
            'WorkoutService: Supabase cloud sync notice (saved locally in SharedPreferences): $e',
          );
        });
      }

      return true;
    } catch (e) {
      debugPrint('WorkoutService.saveWorkoutLog fallback error: $e');
      return true;
    }
  }

  /// Deletes a workout log entry locally and in Supabase
  static Future<void> deleteWorkoutLog(String id) async {
    try {
      final currentList = List<Map<String, dynamic>>.from(
        recentWorkoutsNotifier.value,
      );
      currentList.removeWhere((item) => item['id']?.toString() == id);
      recentWorkoutsNotifier.value = currentList;
      totalWorkoutsCountNotifier.value = currentList.length;

      await _saveToLocal(currentList);
      debugPrint('WorkoutService: Deleted workout log ($id)');

      final user = _client.auth.currentUser;
      if (user != null && !id.startsWith('local_')) {
        _client
            .from('workout_logs')
            .delete()
            .eq('id', id)
            .then((_) {
              debugPrint('WorkoutService: Deleted workout log from Supabase ($id)');
            })
            .catchError((e) {
              debugPrint('WorkoutService delete Supabase error: $e');
            });
      }
    } catch (e) {
      debugPrint('WorkoutService.deleteWorkoutLog error: $e');
    }
  }

  /// Clears all local workout logs for a fresh testing state
  static Future<void> clearAllLogs() async {
    try {
      recentWorkoutsNotifier.value = [];
      totalWorkoutsCountNotifier.value = 0;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      debugPrint('WorkoutService: Cleared all local workout logs');
    } catch (e) {
      debugPrint('WorkoutService.clearAllLogs error: $e');
    }
  }

  /// Fetches recent workout logs for the authenticated user (merging local & cloud)
  static Future<List<Map<String, dynamic>>> fetchRecentWorkouts({
    int limit = 10,
  }) async {
    if (recentWorkoutsNotifier.value.isEmpty) {
      await _loadFromLocal();
    }

    try {
      final user = _client.auth.currentUser;
      if (user != null) {
        final data = await _client
            .from('workout_logs')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false)
            .limit(limit);

        final remoteList = List<Map<String, dynamic>>.from(data);
        if (remoteList.isNotEmpty) {
          final merged = _mergeWorkouts(
            recentWorkoutsNotifier.value,
            remoteList,
          );
          recentWorkoutsNotifier.value = merged;
          totalWorkoutsCountNotifier.value = merged.length;
          _saveToLocal(merged);
          return merged;
        }
      }
    } catch (e) {
      debugPrint(
        'WorkoutService error fetching workouts from cloud (using local): $e',
      );
    }

    return recentWorkoutsNotifier.value;
  }

  /// Merges local workouts with remote records
  static List<Map<String, dynamic>> _mergeWorkouts(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote,
  ) {
    final Map<String, Map<String, dynamic>> byKey = {};

    for (final r in remote) {
      final key =
          '${r['title']}_${r['calories_burnt']}_${(r['created_at'] ?? '').toString().split('.').first}';
      byKey[key] = r;
    }

    for (final l in local) {
      final key =
          '${l['title']}_${l['calories_burnt']}_${(l['created_at'] ?? '').toString().split('.').first}';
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

  /// Returns total count of completed workouts for the user
  static Future<int> fetchTotalWorkoutsCount() async {
    if (totalWorkoutsCountNotifier.value == 0) {
      await fetchRecentWorkouts();
    }
    return totalWorkoutsCountNotifier.value;
  }
}
