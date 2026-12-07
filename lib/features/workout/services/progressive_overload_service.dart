import 'dart:convert';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressiveOverloadService {
  static const String _storageKey = 'u45_progressive_overload_data';

  static final ValueNotifier<Map<String, ExerciseProgression>> progressionsNotifier =
      ValueNotifier<Map<String, ExerciseProgression>>({});

  static ExerciseProgression? _findExisting(String title) {
    final direct = progressionsNotifier.value[title];
    if (direct != null) return direct;
    final clean = title.trim().toLowerCase();
    for (final entry in progressionsNotifier.value.entries) {
      if (entry.key.trim().toLowerCase() == clean) return entry.value;
    }
    return null;
  }

  /// Returns true if the user or coach has saved an explicit target or log for [title]
  static bool hasCustomTarget(String title) {
    return _findExisting(title) != null;
  }

  /// Initialize and load cached progressions from SharedPreferences
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(raw);
        final map = <String, ExerciseProgression>{};

        decoded.forEach((key, val) {
          if (val is Map<String, dynamic>) {
            final historyList = (val['history'] as List? ?? [])
                .map((item) =>
                    ExerciseSessionRecord.fromJson(item as Map<String, dynamic>))
                .toList();

            map[key] = ExerciseProgression(
              exerciseTitle: key,
              previousWeight: (val['prev_weight'] as num?)?.toDouble() ?? 0.0,
              previousReps: (val['prev_reps'] as num?)?.toInt() ?? 0,
              currentWeight: (val['cur_weight'] as num?)?.toDouble() ?? 0.0,
              currentReps: (val['cur_reps'] as num?)?.toInt() ?? 10,
              currentSets: (val['cur_sets'] as num?)?.toInt() ?? 3,
              history: historyList,
            );
          }
        });

        progressionsNotifier.value = map;
      }
    } catch (e) {
      debugPrint('ProgressiveOverloadService.initialize error: $e');
    }
  }

  /// Get progression for a specific exercise title.
  /// When [preferExisting] is true, user-edited weight/sets/reps stored in
  /// [progressionsNotifier] take priority over static library defaults ([targetWeight]).
  static ExerciseProgression getProgression(
    String title, {
    double? targetWeight,
    int? targetReps,
    int? targetSets,
    bool preferExisting = false,
  }) {
    final existing = _findExisting(title);
    if (existing != null) {
      if (!preferExisting &&
          targetWeight != null &&
          targetWeight > 0 &&
          (targetWeight != existing.currentWeight ||
              (targetReps != null && targetReps != existing.currentReps) ||
              (targetSets != null && targetSets != existing.currentSets))) {
        final prevW = existing.history.isNotEmpty
            ? existing.history.last.weight
            : existing.previousWeight;
        final prevR = existing.history.isNotEmpty
            ? existing.history.last.reps
            : existing.previousReps;
        return existing.copyWith(
          previousWeight: prevW,
          previousReps: prevR,
          currentWeight: targetWeight,
          currentReps: targetReps ?? existing.currentReps,
          currentSets: targetSets ?? existing.currentSets,
        );
      }
      return existing;
    }

    // First-time exercise / client: baseline session (previousWeight = 0, history = empty).
    // No progressive overload badge is displayed until a baseline session is completed.
    return ExerciseProgression(
      exerciseTitle: title,
      previousWeight: 0.0,
      previousReps: 0,
      currentWeight: targetWeight ?? 0.0,
      currentReps: targetReps ?? 10,
      currentSets: targetSets ?? 3,
      history: const [],
    );
  }

  /// Adjust or set weight, reps, and sets for an exercise
  static Future<void> updateWeight(
    String exerciseTitle,
    double newWeight, {
    int? newReps,
    int? newSets,
    bool recordTodayHistory = true,
  }) async {
    final current = getProgression(exerciseTitle);
    final reps = newReps ?? (current.currentReps > 0 ? current.currentReps : 10);
    final sets = newSets ?? (current.currentSets > 0 ? current.currentSets : 3);

    final updatedHistory = List<ExerciseSessionRecord>.from(current.history);
    double prevWeight = current.previousWeight;
    int prevReps = current.previousReps;

    if (recordTodayHistory) {
      if (updatedHistory.isEmpty) {
        // First session ever recorded
        updatedHistory.add(ExerciseSessionRecord(
          date: DateTime.now(),
          weight: newWeight,
          reps: reps,
          sets: sets,
        ));
      } else if (DateTime.now().difference(updatedHistory.last.date).inHours < 12) {
        // Modifying today's active session
        if (updatedHistory.length >= 2) {
          prevWeight = updatedHistory[updatedHistory.length - 2].weight;
          prevReps = updatedHistory[updatedHistory.length - 2].reps;
        }
        updatedHistory[updatedHistory.length - 1] = ExerciseSessionRecord(
          date: DateTime.now(),
          weight: newWeight,
          reps: reps,
          sets: sets,
        );
      } else {
        // New session on a subsequent date: prior becomes previousWeight
        prevWeight = updatedHistory.last.weight;
        prevReps = updatedHistory.last.reps;
        updatedHistory.add(ExerciseSessionRecord(
          date: DateTime.now(),
          weight: newWeight,
          reps: reps,
          sets: sets,
        ));
      }
    }

    final updated = ExerciseProgression(
      exerciseTitle: exerciseTitle,
      previousWeight: prevWeight,
      previousReps: prevReps,
      currentWeight: newWeight,
      currentReps: reps,
      currentSets: sets,
      history: updatedHistory,
    );

    final map = Map<String, ExerciseProgression>.from(progressionsNotifier.value);
    map[exerciseTitle] = updated;
    progressionsNotifier.value = map;
    await _persist(map);
  }

  /// Record completed exercise session (called when completing/logging a workout).
  /// If it is the 1st session, it establishes the baseline (no progressive overload yet).
  /// If it is the 2nd+ session, progressive overload delta is calculated against the previous session.
  static Future<void> recordCompletedSession(
    String exerciseTitle, {
    required double weight,
    required int reps,
    int sets = 3,
    List<({double weight, int reps})> setLogs = const [],
  }) async {
    final current = getProgression(exerciseTitle);
    final history = List<ExerciseSessionRecord>.from(current.history);

    double prevWeight = 0.0;
    int prevReps = 0;

    if (history.isNotEmpty) {
      // Prior session exists in history!
      prevWeight = history.last.weight;
      prevReps = history.last.reps;
    }

    history.add(ExerciseSessionRecord(
      date: DateTime.now(),
      weight: weight,
      reps: reps,
      sets: sets,
      setLogs: setLogs,
    ));

    final updated = ExerciseProgression(
      exerciseTitle: exerciseTitle,
      previousWeight: prevWeight,
      previousReps: prevReps,
      currentWeight: weight,
      currentReps: reps,
      currentSets: sets,
      history: history,
    );

    final map = Map<String, ExerciseProgression>.from(progressionsNotifier.value);
    map[exerciseTitle] = updated;
    progressionsNotifier.value = map;
    await _persist(map);
  }

  /// Clear progression data (useful for testing or profile reset)
  static Future<void> clearAll() async {
    progressionsNotifier.value = {};
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }

  static Future<void> _persist(Map<String, ExerciseProgression> map) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final exportMap = <String, dynamic>{};
      map.forEach((k, v) {
        exportMap[k] = {
          'prev_weight': v.previousWeight,
          'prev_reps': v.previousReps,
          'cur_weight': v.currentWeight,
          'cur_reps': v.currentReps,
          'cur_sets': v.currentSets,
          'history': v.history.map((h) => h.toJson()).toList(),
        };
      });
      await prefs.setString(_storageKey, jsonEncode(exportMap));
    } catch (_) {}
  }
}
