import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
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

  /// Reactive notifier holding today's total calories burned
  static final ValueNotifier<int> todayCaloriesBurnedNotifier =
      ValueNotifier<int>(0);

  /// Reactive notifier holding whether a workout has been completed today
  static final ValueNotifier<bool> isTodayWorkoutCompletedNotifier =
      ValueNotifier<bool>(false);

  /// Synchronous getter for today's workout completion
  static bool get isTodayWorkoutCompleted => isTodayWorkoutCompletedNotifier.value;

  static List<Map<String, dynamic>> exportStateList() {
    return recentWorkoutsNotifier.value;
  }

  static Future<void> importStateList(List<dynamic> logs) async {
    try {
      final rawList = logs
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      final uid = _client.auth.currentUser?.id;
      if (uid != null) {
        // Ignore cross-user sync broadcasts so another user's workout never wipes our list
        final hasForeign = rawList.any((w) {
          final wUid = w['user_id']?.toString();
          return wUid != null && wUid.isNotEmpty && wUid != 'guest_user' && wUid != uid;
        });
        if (hasForeign) return;
      }
      recentWorkoutsNotifier.value = rawList;
      totalWorkoutsCountNotifier.value = rawList.length;
      _recomputeBurned(rawList);
      await _saveToLocal(rawList);
    } catch (e) {
      debugPrint('WorkoutService.importStateList error: $e');
    }
  }

  /// Initialize and load cached workouts from SharedPreferences and Supabase
  static Future<void> initialize() async {
    await _loadFromLocal();
    GymSyncService.registerModule(
      key: 'workout_logs',
      exporter: () => {'items': exportStateList()},
      importer: (data) =>
          importStateList(((data as Map)['items'] as List?) ?? []),
    );
    GymSyncService.registerHandler(_loadFromLocal);
    fetchRecentWorkouts();
  }

  /// Recompute calories burned and completion state from today's completed workouts
  static void _recomputeBurned(List<Map<String, dynamic>> list) {
    final now = DateTime.now();
    int total = 0;
    bool completedToday = false;
    for (final w in list) {
      final rawDt = DateTime.tryParse(w['created_at']?.toString() ?? '');
      final calNum = w['calories_burnt'] ??
          w['calories_burned'] ??
          w['calories'] ??
          w['caloriesBurnt'];
      final cal = (calNum as num?)?.toInt() ?? 0;

      if (rawDt != null) {
        final localDt = rawDt.toLocal();
        if (localDt.year == now.year &&
            localDt.month == now.month &&
            localDt.day == now.day) {
          total += cal;
          completedToday = true;
        }
      } else {
        total += cal;
        completedToday = true;
      }
    }
    todayCaloriesBurnedNotifier.value = total;
    isTodayWorkoutCompletedNotifier.value = completedToday;
    debugPrint(
      'WorkoutService: Recomputed today calories burned: $total kcal (completed today: $completedToday) across ${list.length} workout logs',
    );
  }

  /// Clears all cached workout state on sign-out so the next user never sees another user's logs.
  static Future<void> clearForSignOut() async {
    recentWorkoutsNotifier.value = [];
    totalWorkoutsCountNotifier.value = 0;
    todayCaloriesBurnedNotifier.value = 0;
    isTodayWorkoutCompletedNotifier.value = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }

  /// Fast-load cached workouts from local SharedPreferences (scoped to current user)
  static Future<void> _loadFromLocal() async {
    try {
      final currentUid = _client.auth.currentUser?.id;
      final prefs = await SharedPreferences.getInstance();
      final cachedList = prefs.getStringList(_storageKey);
      if (cachedList != null && cachedList.isNotEmpty) {
        final rawList = cachedList
            .map((item) => jsonDecode(item) as Map<String, dynamic>)
            .toList();
        final list = currentUid == null
            ? rawList
            : rawList.where((w) => w['user_id']?.toString() == currentUid).toList();
        recentWorkoutsNotifier.value = list;
        totalWorkoutsCountNotifier.value = list.length;
        _recomputeBurned(list);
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
      _recomputeBurned(currentList);

      // 2. Persist to SharedPreferences
      await _saveToLocal(currentList);
      GymSyncService.broadcast('workout_log_saved');
      debugPrint(
        'WorkoutService: Workout saved locally ($title, $caloriesBurnt kcal)',
      );

      // 3. Resilient non-blocking background sync to Supabase (Auth metadata + workout_logs table)
      _syncWorkoutToSupabase(newEntry).catchError((e) {
        debugPrint('WorkoutService._syncWorkoutToSupabase notice: $e');
      });

      return true;
    } catch (e) {
      debugPrint('WorkoutService.saveWorkoutLog fallback error: $e');
      return true;
    }
  }

  /// Non-blocking background sync for workout logs (Auth metadata + Supabase table)
  static Future<void> _syncWorkoutToSupabase(Map<String, dynamic> entry) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return;

      // 1. Sync to Supabase Auth metadata (mirrors InBody resilience, works across devices)
      try {
        final currentMeta = List<Map<String, dynamic>>.from(
          (user.userMetadata?['recent_workouts'] as List?)
                  ?.map((e) => Map<String, dynamic>.from(e as Map))
                  .toList() ??
              [],
        );
        currentMeta.insert(0, entry);
        if (currentMeta.length > 30) {
          currentMeta.removeRange(30, currentMeta.length);
        }
        await _client.auth
            .updateUser(UserAttributes(data: {'recent_workouts': currentMeta}))
            .timeout(const Duration(seconds: 3));
        debugPrint('WorkoutService: Synced workout to Supabase Auth user metadata');
      } catch (e) {
        debugPrint('WorkoutService: Auth metadata sync notice: $e');
      }

      // 2. Sync to Supabase workout_logs table
      try {
        await _client.from('workout_logs').insert({
          'user_id': user.id,
          'title': entry['title'],
          'calories_burnt': entry['calories_burnt'],
          'duration_minutes': entry['duration_minutes'],
          'exercises_completed': entry['exercises_completed'],
          'personal_record': entry['personal_record'],
          'created_at': entry['created_at'],
        }).timeout(const Duration(seconds: 3));
        debugPrint('WorkoutService: Synced workout log to Supabase table workout_logs');
      } catch (e) {
        debugPrint(
          'WorkoutService: Supabase workout_logs table notice (data is safe in local storage & Auth metadata): $e',
        );
      }
    } catch (e) {
      debugPrint('WorkoutService._syncWorkoutToSupabase error: $e');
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
      _recomputeBurned(currentList);

      await _saveToLocal(currentList);
      GymSyncService.broadcast('workout_log_deleted');
      debugPrint('WorkoutService: Deleted workout log ($id)');

      final user = _client.auth.currentUser;
      if (user != null) {
        // Delete from Auth metadata
        try {
          final currentMeta = List<Map<String, dynamic>>.from(
            (user.userMetadata?['recent_workouts'] as List?)
                    ?.map((e) => Map<String, dynamic>.from(e as Map))
                    .toList() ??
                [],
          );
          currentMeta.removeWhere((item) => item['id']?.toString() == id);
          _client.auth.updateUser(UserAttributes(data: {'recent_workouts': currentMeta}));
        } catch (_) {}

        if (!id.startsWith('local_')) {
          _client
              .from('workout_logs')
              .delete()
              .eq('id', id)
              .timeout(const Duration(seconds: 3))
              .then((_) {
                debugPrint('WorkoutService: Deleted workout log from Supabase ($id)');
              })
              .catchError((e) {
                debugPrint('WorkoutService delete Supabase error: $e');
              });
        }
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
      todayCaloriesBurnedNotifier.value = 0;
      isTodayWorkoutCompletedNotifier.value = false;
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
        // Drop any stale in-memory logs belonging to a different authenticated user
        final ownLocal = recentWorkoutsNotifier.value.where((w) {
          final uid = w['user_id']?.toString();
          return uid == null || uid.isEmpty || uid == 'guest_user' || uid == user.id;
        }).toList();
        if (ownLocal.length != recentWorkoutsNotifier.value.length) {
          recentWorkoutsNotifier.value = ownLocal;
          totalWorkoutsCountNotifier.value = ownLocal.length;
          _recomputeBurned(ownLocal);
          _saveToLocal(ownLocal);
        }

        // 1. Check Auth user metadata cache
        final metaWorkouts = (user.userMetadata?['recent_workouts'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        if (metaWorkouts != null && metaWorkouts.isNotEmpty) {
          final mergedWithMeta = _mergeWorkouts(
            recentWorkoutsNotifier.value,
            metaWorkouts,
          );
          recentWorkoutsNotifier.value = mergedWithMeta;
          totalWorkoutsCountNotifier.value = mergedWithMeta.length;
          _recomputeBurned(mergedWithMeta);
          _saveToLocal(mergedWithMeta);
        }

        // 2. Check Supabase workout_logs table
        try {
          final data = await _client
              .from('workout_logs')
              .select()
              .eq('user_id', user.id)
              .order('created_at', ascending: false)
              .limit(limit)
              .timeout(const Duration(seconds: 3));

          final remoteList = List<Map<String, dynamic>>.from(data);
          if (remoteList.isNotEmpty) {
            final merged = _mergeWorkouts(
              recentWorkoutsNotifier.value,
              remoteList,
            );
            recentWorkoutsNotifier.value = merged;
            totalWorkoutsCountNotifier.value = merged.length;
            _recomputeBurned(merged);
            _saveToLocal(merged);
            return merged;
          }
        } catch (e) {
          debugPrint('WorkoutService remote table fetch notice (using cache): $e');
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
      final cal = r['calories_burnt'] ?? r['calories_burned'] ?? r['calories'] ?? 0;
      final key =
          '${r['title']}_${cal}_${(r['created_at'] ?? '').toString().split('.').first}';
      byKey[key] = r;
    }

    for (final l in local) {
      final cal = l['calories_burnt'] ?? l['calories_burned'] ?? l['calories'] ?? 0;
      final key =
          '${l['title']}_${cal}_${(l['created_at'] ?? '').toString().split('.').first}';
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
