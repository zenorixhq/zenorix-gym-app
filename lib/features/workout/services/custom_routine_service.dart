import 'dart:convert';
import 'package:fitnessapp/core/auth/user_scope.dart';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomRoutineService {
  static const String _routinesKey = 'u45_custom_routines_v1';
  static const String _favoritesKey = 'u45_favorite_programs_v1';
  static bool _initialized = false;

  static final ValueNotifier<List<WorkoutProgram>> customRoutinesNotifier =
      ValueNotifier<List<WorkoutProgram>>([]);

  static final ValueNotifier<Set<String>> favoriteProgramIdsNotifier =
      ValueNotifier<Set<String>>({});

  /// Returns all unique exercises from [WorkoutLibraryService.programs].
  static List<WorkoutExercise> get allLibraryExercises {
    final seen = <String>{};
    final list = <WorkoutExercise>[];
    for (final program in WorkoutLibraryService.programs) {
      for (final ex in program.exercises) {
        final key = ex.title.trim().toLowerCase();
        if (seen.add(key)) {
          list.add(ex);
        }
      }
    }
    return list;
  }

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await _loadFromLocal();
    GymSyncService.registerHandler(_loadFromLocal);
  }

  static Future<void> reloadForCurrentUser() async {
    customRoutinesNotifier.value = [];
    favoriteProgramIdsNotifier.value = {};
    await _loadFromLocal();
  }

  static Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawRoutines = prefs.getString(UserScope.scopedKey(_routinesKey));
      if (rawRoutines != null && rawRoutines.isNotEmpty) {
        final decoded = jsonDecode(rawRoutines);
        if (decoded is List) {
          customRoutinesNotifier.value = decoded
              .whereType<Map>()
              .map((m) => _programFromJson(Map<String, dynamic>.from(m)))
              .toList();
        }
      }
      final rawFavs = prefs.getStringList(UserScope.scopedKey(_favoritesKey));
      if (rawFavs != null) {
        favoriteProgramIdsNotifier.value = rawFavs.toSet();
      }
    } catch (e) {
      debugPrint('CustomRoutineService._loadFromLocal error: $e');
    }
  }

  static Future<void> _saveRoutines() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        customRoutinesNotifier.value.map(_programToJson).toList(),
      );
      await prefs.setString(UserScope.scopedKey(_routinesKey), encoded);
      await GymSyncService.broadcast('custom_routines_updated');
    } catch (e) {
      debugPrint('CustomRoutineService._saveRoutines error: $e');
    }
  }

  static Future<WorkoutProgram> createRoutine({
    required String title,
    required List<WorkoutExercise> exercises,
    String category = 'Custom',
  }) async {
    final cleanTitle = title.trim().isEmpty ? 'My Custom Routine' : title.trim();
    final routine = WorkoutProgram(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: cleanTitle,
      subtitle: '${exercises.length} exercises · Custom routine',
      category: category,
      difficulty: 'Custom',
      durationMinutes: (exercises.length * 8).clamp(15, 90),
      estimatedCalories: (exercises.length * 55).clamp(100, 600),
      imageBanner: 'assets/images/workout/workout_detail_screen_banner.png',
      description: 'Custom client routine created in Unit 45 Workout Library.',
      tags: ['Custom', category],
      exercises: exercises,
    );

    customRoutinesNotifier.value = [routine, ...customRoutinesNotifier.value];
    await _saveRoutines();
    return routine;
  }

  static Future<void> deleteRoutine(String id) async {
    customRoutinesNotifier.value =
        customRoutinesNotifier.value.where((r) => r.id != id).toList();
    await _saveRoutines();
  }

  static Future<void> toggleFavorite(String programId) async {
    final next = Set<String>.from(favoriteProgramIdsNotifier.value);
    if (!next.add(programId)) {
      next.remove(programId);
    }
    favoriteProgramIdsNotifier.value = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        UserScope.scopedKey(_favoritesKey),
        next.toList(),
      );
    } catch (e) {
      debugPrint('CustomRoutineService.toggleFavorite error: $e');
    }
  }

  static bool isFavorite(String programId) =>
      favoriteProgramIdsNotifier.value.contains(programId);

  static Map<String, dynamic> _programToJson(WorkoutProgram p) => {
        'id': p.id,
        'title': p.title,
        'subtitle': p.subtitle,
        'category': p.category,
        'difficulty': p.difficulty,
        'durationMinutes': p.durationMinutes,
        'estimatedCalories': p.estimatedCalories,
        'imageBanner': p.imageBanner,
        'description': p.description,
        'tags': p.tags,
        'exercises': p.exercises
            .map((e) => {
                  'title': e.title,
                  'image': e.image,
                  'sets': e.sets,
                  'reps': e.reps,
                  'recommendedWeight': e.recommendedWeight,
                  'primaryMuscle': e.primaryMuscle,
                  'secondaryMuscles': e.secondaryMuscles,
                  'equipment': e.equipment,
                  'difficulty': e.difficulty,
                  'category': e.category,
                })
            .toList(),
      };

  static WorkoutProgram _programFromJson(Map<String, dynamic> m) {
    final rawEx = (m['exercises'] as List?) ?? const [];
    final exercises = rawEx.whereType<Map>().map((e) {
      final ex = Map<String, dynamic>.from(e);
      return WorkoutExercise(
        title: ex['title']?.toString() ?? 'Exercise',
        image: ex['image']?.toString() ?? 'assets/images/workout/bench_press.png',
        sets: ex['sets']?.toString() ?? '3',
        reps: ex['reps']?.toString() ?? '10',
        recommendedWeight: ex['recommendedWeight']?.toString() ?? '20 kg',
        primaryMuscle: ex['primaryMuscle']?.toString() ?? 'Chest',
        secondaryMuscles:
            List<String>.from((ex['secondaryMuscles'] as List?) ?? const []),
        equipment: ex['equipment']?.toString() ?? 'Barbell',
        difficulty: ex['difficulty']?.toString() ?? 'Intermediate',
        category: ex['category']?.toString() ?? 'Upper Body',
      );
    }).toList();

    return WorkoutProgram(
      id: m['id']?.toString() ?? 'custom_0',
      title: m['title']?.toString() ?? 'Custom Routine',
      subtitle: m['subtitle']?.toString() ?? '${exercises.length} exercises',
      category: m['category']?.toString() ?? 'Custom',
      difficulty: m['difficulty']?.toString() ?? 'Custom',
      durationMinutes: (m['durationMinutes'] as num?)?.toInt() ?? 30,
      estimatedCalories: (m['estimatedCalories'] as num?)?.toInt() ?? 200,
      imageBanner: m['imageBanner']?.toString() ??
          'assets/images/workout/workout_detail_screen_banner.png',
      description: m['description']?.toString() ?? '',
      tags: List<String>.from((m['tags'] as List?) ?? const ['Custom']),
      exercises: exercises,
    );
  }
}
