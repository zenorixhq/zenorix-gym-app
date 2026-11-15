import 'dart:convert';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressiveOverloadService {
  static const String _storageKey = 'u45_progressive_overload_data';

  static final ValueNotifier<Map<String, ExerciseProgression>> progressionsNotifier =
      ValueNotifier<Map<String, ExerciseProgression>>(_defaultProgressions);

  /// Default baseline progression data for chest and gym workouts
  static Map<String, ExerciseProgression> get _defaultProgressions => {
        'Bench Press': ExerciseProgression(
          exerciseTitle: 'Bench Press',
          previousWeight: 42.5,
          previousReps: 12,
          currentWeight: 45.0,
          currentReps: 15,
          history: [
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 21)),
              weight: 37.5,
              reps: 10,
            ),
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 14)),
              weight: 40.0,
              reps: 12,
            ),
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 7)),
              weight: 42.5,
              reps: 12,
            ),
            ExerciseSessionRecord(
              date: DateTime.now(),
              weight: 45.0,
              reps: 15,
            ),
          ],
        ),
        'Incline Dumbbell Press': ExerciseProgression(
          exerciseTitle: 'Incline Dumbbell Press',
          previousWeight: 14.0,
          previousReps: 12,
          currentWeight: 16.0,
          currentReps: 12,
          history: [
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 14)),
              weight: 12.0,
              reps: 10,
            ),
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 7)),
              weight: 14.0,
              reps: 12,
            ),
            ExerciseSessionRecord(
              date: DateTime.now(),
              weight: 16.0,
              reps: 12,
            ),
          ],
        ),
        'Chest Fly': ExerciseProgression(
          exerciseTitle: 'Chest Fly',
          previousWeight: 10.0,
          previousReps: 15,
          currentWeight: 12.0,
          currentReps: 15,
          history: [
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 14)),
              weight: 8.0,
              reps: 12,
            ),
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 7)),
              weight: 10.0,
              reps: 15,
            ),
            ExerciseSessionRecord(
              date: DateTime.now(),
              weight: 12.0,
              reps: 15,
            ),
          ],
        ),
        'Pec Deck Fly': ExerciseProgression(
          exerciseTitle: 'Pec Deck Fly',
          previousWeight: 12.5,
          previousReps: 12,
          currentWeight: 15.0,
          currentReps: 12,
          history: [
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 14)),
              weight: 10.0,
              reps: 10,
            ),
            ExerciseSessionRecord(
              date: DateTime.now().subtract(const Duration(days: 7)),
              weight: 12.5,
              reps: 12,
            ),
            ExerciseSessionRecord(
              date: DateTime.now(),
              weight: 15.0,
              reps: 12,
            ),
          ],
        ),
      };

  /// Initialize and load cached progressions from SharedPreferences
  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(raw);
        final map = Map<String, ExerciseProgression>.from(_defaultProgressions);

        decoded.forEach((key, val) {
          if (val is Map<String, dynamic>) {
            final historyList = (val['history'] as List? ?? [])
                .map((item) =>
                    ExerciseSessionRecord.fromJson(item as Map<String, dynamic>))
                .toList();

            map[key] = ExerciseProgression(
              exerciseTitle: key,
              previousWeight: (val['prev_weight'] as num?)?.toDouble() ?? 20.0,
              previousReps: (val['prev_reps'] as num?)?.toInt() ?? 10,
              currentWeight: (val['cur_weight'] as num?)?.toDouble() ?? 22.5,
              currentReps: (val['cur_reps'] as num?)?.toInt() ?? 12,
              history: historyList.isNotEmpty
                  ? historyList
                  : (map[key]?.history ?? []),
            );
          }
        });

        progressionsNotifier.value = map;
      }
    } catch (e) {
      debugPrint('ProgressiveOverloadService.initialize error: $e');
    }
  }

  /// Get progression for a specific exercise title
  static ExerciseProgression getProgression(String title) {
    if (progressionsNotifier.value.containsKey(title)) {
      return progressionsNotifier.value[title]!;
    }

    // Dynamic fallback for unlisted exercises
    return ExerciseProgression(
      exerciseTitle: title,
      previousWeight: 20.0,
      previousReps: 10,
      currentWeight: 22.5,
      currentReps: 12,
      history: [
        ExerciseSessionRecord(
          date: DateTime.now().subtract(const Duration(days: 7)),
          weight: 20.0,
          reps: 10,
        ),
        ExerciseSessionRecord(
          date: DateTime.now(),
          weight: 22.5,
          reps: 12,
        ),
      ],
    );
  }

  /// Adjust or log set weight for an exercise (e.g. +2.5kg micro-plate)
  static Future<void> updateWeight(
    String exerciseTitle,
    double newWeight, {
    int? newReps,
  }) async {
    final current = getProgression(exerciseTitle);
    final reps = newReps ?? current.currentReps;

    final updatedHistory = List<ExerciseSessionRecord>.from(current.history);
    if (updatedHistory.isNotEmpty &&
        DateTime.now().difference(updatedHistory.last.date).inHours < 12) {
      updatedHistory[updatedHistory.length - 1] = ExerciseSessionRecord(
        date: DateTime.now(),
        weight: newWeight,
        reps: reps,
      );
    } else {
      updatedHistory.add(ExerciseSessionRecord(
        date: DateTime.now(),
        weight: newWeight,
        reps: reps,
      ));
    }

    final updated = current.copyWith(
      currentWeight: newWeight,
      currentReps: reps,
      history: updatedHistory,
    );

    final map = Map<String, ExerciseProgression>.from(progressionsNotifier.value);
    map[exerciseTitle] = updated;
    progressionsNotifier.value = map;

    // Persist to local storage
    try {
      final prefs = await SharedPreferences.getInstance();
      final exportMap = <String, dynamic>{};
      map.forEach((k, v) {
        exportMap[k] = {
          'prev_weight': v.previousWeight,
          'prev_reps': v.previousReps,
          'cur_weight': v.currentWeight,
          'cur_reps': v.currentReps,
          'history': v.history.map((h) => h.toJson()).toList(),
        };
      });
      await prefs.setString(_storageKey, jsonEncode(exportMap));
    } catch (_) {}
  }
}
