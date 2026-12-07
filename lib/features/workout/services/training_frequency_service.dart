import 'package:fitnessapp/features/workout/data/muscle_map_svg_paths.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';

enum FrequencyTimeframe { thisWeek, thisMonth }

enum MuscleReportMode { weekly, workout }

class MuscleFrequency {
  final String muscleName;
  final int sessionCount;
  final String intensity; // 'HIGH', 'MEDIUM', 'LOW'
  final Color intensityColor;

  const MuscleFrequency({
    required this.muscleName,
    required this.sessionCount,
    required this.intensity,
    required this.intensityColor,
  });
}

class MuscleActivation {
  final List<String> primary;
  final List<String> secondary;

  const MuscleActivation(this.primary, this.secondary);
}

class GranularMuscleStatus {
  final String id;
  final String label;
  final int tier; // 0 = Untargeted, 1 = Light, 2 = Moderate, 3 = Intense
  final int count;
  final String statusText;
  final String detailText;
  final String hexColor;

  const GranularMuscleStatus({
    required this.id,
    required this.label,
    required this.tier,
    required this.count,
    required this.statusText,
    required this.detailText,
    required this.hexColor,
  });

  Color get color => Color(int.parse('FF${hexColor.substring(1)}', radix: 16));
}

class TrainingFrequencyReport {
  final FrequencyTimeframe timeframe;
  final int totalSessions;
  final int uniqueDaysTrained;
  final int targetDays;
  final double frequencyPercentage;
  final List<MuscleFrequency> muscleSplits;
  final String summaryInsight;
  final Map<int, bool> weekDayTrained; // 1 (Mon) to 7 (Sun)
  final List<Map<String, dynamic>> filteredLogs;
  final MuscleReportMode mode;
  final bool includeSecondary;
  final Map<String, GranularMuscleStatus> granularMuscles;
  final Map<String, String> muscleHexColors;

  const TrainingFrequencyReport({
    required this.timeframe,
    required this.totalSessions,
    required this.uniqueDaysTrained,
    required this.targetDays,
    required this.frequencyPercentage,
    required this.muscleSplits,
    required this.summaryInsight,
    required this.weekDayTrained,
    required this.filteredLogs,
    this.mode = MuscleReportMode.weekly,
    this.includeSecondary = true,
    this.granularMuscles = const {},
    this.muscleHexColors = const {},
  });
}

class TrainingFrequencyService {
  static const Map<String, MuscleActivation> _exactExerciseMap = {
    'bench press': MuscleActivation(['chest'], ['front-delts', 'triceps']),
    'incline dumbbell press': MuscleActivation(
      ['chest', 'front-delts'],
      ['triceps'],
    ),
    'chest fly': MuscleActivation(['chest'], ['front-delts']),
    'pec deck fly': MuscleActivation(['chest'], ['front-delts']),
    'dumbbell lateral raise': MuscleActivation(
      ['front-delts', 'rear-delts'],
      ['traps'],
    ),
    'barbell deadlift': MuscleActivation(
      ['lower-back', 'glutes', 'hamstrings'],
      ['traps', 'upper-back', 'forearms', 'quads'],
    ),
    'lat pulldown': MuscleActivation(
      ['lats'],
      ['biceps', 'upper-back', 'rear-delts', 'forearms'],
    ),
    'seated cable row': MuscleActivation(
      ['upper-back', 'lats'],
      ['rear-delts', 'biceps', 'forearms'],
    ),
    'barbell back squat': MuscleActivation(
      ['quads', 'glutes'],
      ['hamstrings', 'adductors', 'lower-back', 'abs'],
    ),
    'romanian deadlift (rdl)': MuscleActivation(
      ['hamstrings', 'glutes'],
      ['lower-back', 'forearms', 'upper-back'],
    ),
    'seated leg extension': MuscleActivation(['quads'], []),
    'barbell bicep curl': MuscleActivation(['biceps'], ['forearms']),
    'cable tricep pushdown': MuscleActivation(['triceps'], []),
    'hanging leg raise': MuscleActivation(['abs'], ['obliques', 'forearms']),
    'kettlebell russian swing': MuscleActivation(
      ['glutes', 'hamstrings'],
      ['lower-back', 'abs', 'front-delts', 'forearms'],
    ),
  };

  /// Maps an exercise name to its primary and secondary anatomical muscle IDs
  /// (matching the 18 groups in Unit45-Muscle-Map.svg).
  static MuscleActivation classifyExerciseMuscles(String exerciseName) {
    final key = exerciseName.trim().toLowerCase();
    final exact = _exactExerciseMap[key];
    if (exact != null) return exact;

    final primary = <String>{};
    final secondary = <String>{};

    if (key.contains('incline') &&
        (key.contains('press') || key.contains('bench'))) {
      primary.addAll(['chest', 'front-delts']);
      secondary.add('triceps');
    } else if (key.contains('bench') ||
        key.contains('chest press') ||
        key.contains('push up') ||
        key.contains('push-up')) {
      primary.add('chest');
      secondary.addAll(['front-delts', 'triceps']);
    } else if (key.contains('fly') || key.contains('pec')) {
      primary.add('chest');
      secondary.add('front-delts');
    } else if (key.contains('romanian') || key.contains('rdl')) {
      primary.addAll(['hamstrings', 'glutes']);
      secondary.addAll(['lower-back', 'forearms', 'upper-back']);
    } else if (key.contains('deadlift')) {
      primary.addAll(['lower-back', 'glutes', 'hamstrings']);
      secondary.addAll(['traps', 'upper-back', 'forearms', 'quads']);
    } else if (key.contains('pulldown') ||
        key.contains('pull up') ||
        key.contains('pull-up') ||
        key.contains('chin up') ||
        key.contains('chin-up')) {
      primary.add('lats');
      secondary.addAll(['biceps', 'upper-back', 'rear-delts', 'forearms']);
    } else if (key.contains('row')) {
      primary.addAll(['upper-back', 'lats']);
      secondary.addAll(['rear-delts', 'biceps', 'forearms']);
    } else if (key.contains('face pull') || key.contains('rear delt')) {
      primary.add('rear-delts');
      secondary.addAll(['upper-back', 'traps']);
    } else if (key.contains('lateral raise')) {
      primary.addAll(['front-delts', 'rear-delts']);
      secondary.add('traps');
    } else if (key.contains('overhead') ||
        key.contains('shoulder press') ||
        key.contains('military')) {
      primary.add('front-delts');
      secondary.addAll(['triceps', 'traps']);
    } else if (key.contains('shrug') || key.contains('trap')) {
      primary.add('traps');
      secondary.add('forearms');
    } else if (key.contains('squat') ||
        key.contains('leg press') ||
        key.contains('lunge')) {
      primary.addAll(['quads', 'glutes']);
      secondary.addAll(['hamstrings', 'adductors', 'lower-back', 'abs']);
    } else if (key.contains('leg extension')) {
      primary.add('quads');
    } else if (key.contains('leg curl') || key.contains('hamstring')) {
      primary.add('hamstrings');
      secondary.add('calves');
    } else if (key.contains('hip thrust') || key.contains('glute')) {
      primary.add('glutes');
      secondary.add('hamstrings');
    } else if (key.contains('adductor')) {
      primary.add('adductors');
    } else if (key.contains('calf') || key.contains('calves')) {
      primary.add('calves');
    } else if (key.contains('shin') || key.contains('tibialis')) {
      primary.add('shins');
    } else if (key.contains('curl') || key.contains('bicep')) {
      primary.add('biceps');
      secondary.add('forearms');
    } else if (key.contains('tricep') || key.contains('skullcrusher')) {
      primary.add('triceps');
    } else if (key.contains('dip')) {
      primary.addAll(['triceps', 'chest']);
      secondary.add('front-delts');
    } else if (key.contains('forearm') || key.contains('wrist')) {
      primary.add('forearms');
    } else if (key.contains('oblique') || key.contains('russian twist')) {
      primary.add('obliques');
      secondary.add('abs');
    } else if (key.contains('leg raise') ||
        key.contains('crunch') ||
        key.contains('plank') ||
        key.contains('ab')) {
      primary.add('abs');
      secondary.add('obliques');
    } else if (key.contains('swing')) {
      primary.addAll(['glutes', 'hamstrings']);
      secondary.addAll(['lower-back', 'abs', 'front-delts', 'forearms']);
    } else if (key.contains('hiit') ||
        key.contains('cardio') ||
        key.contains('run') ||
        key.contains('cycle') ||
        key.contains('treadmill')) {
      primary.addAll(['quads', 'calves']);
      secondary.addAll(['hamstrings', 'glutes', 'shins', 'abs']);
    } else if (key.contains('chest')) {
      primary.add('chest');
      secondary.addAll(['front-delts', 'triceps']);
    } else if (key.contains('back')) {
      primary.addAll(['lats', 'upper-back']);
      secondary.addAll(['lower-back', 'biceps', 'rear-delts']);
    } else if (key.contains('shoulder') || key.contains('delt')) {
      primary.addAll(['front-delts', 'rear-delts']);
      secondary.add('traps');
    } else if (key.contains('leg')) {
      primary.addAll(['quads', 'hamstrings', 'glutes']);
      secondary.add('calves');
    } else if (key.contains('arm')) {
      primary.addAll(['biceps', 'triceps']);
      secondary.add('forearms');
    } else if (key.contains('core')) {
      primary.addAll(['abs', 'obliques']);
      secondary.add('lower-back');
    }

    secondary.removeAll(primary);
    return MuscleActivation(primary.toList(), secondary.toList());
  }

  /// Resolves the list of exercise names for a workout log entry.
  static List<String> resolveExercisesForLog(Map<String, dynamic> log) {
    final rawExercises = log['exercises'];
    if (rawExercises is List && rawExercises.isNotEmpty) {
      final names = <String>[];
      for (final item in rawExercises) {
        if (item is String && item.trim().isNotEmpty) {
          names.add(item.trim());
        } else if (item is Map) {
          final n = (item['title'] ?? item['name'])?.toString().trim();
          if (n != null && n.isNotEmpty) names.add(n);
        }
      }
      if (names.isNotEmpty) return names;
    }

    final title = (log['title']?.toString() ?? '').trim();
    if (title.isEmpty) return const [];
    final lower = title.toLowerCase();

    for (final program in WorkoutLibraryService.programs) {
      final pTitle = program.title.toLowerCase();
      if (pTitle == lower ||
          pTitle.contains(lower) ||
          lower.contains(pTitle) ||
          program.id.toLowerCase() == lower) {
        return program.exercises.map((e) => e.title).toList();
      }
    }

    if (lower.contains('push')) {
      return const ['Bench Press', 'Incline Dumbbell Press', 'Dumbbell Lateral Raise', 'Cable Tricep Pushdown'];
    }
    if (lower.contains('pull')) {
      return const ['Barbell Deadlift', 'Lat Pulldown', 'Seated Cable Row', 'Barbell Bicep Curl'];
    }
    if (lower.contains('full body')) {
      return const [
        'Barbell Back Squat',
        'Bench Press',
        'Seated Cable Row',
        'Dumbbell Lateral Raise',
        'Hanging Leg Raise',
      ];
    }

    return [title];
  }

  /// Generates a structured training frequency report from raw workout logs.
  static TrainingFrequencyReport generateReport(
    List<Map<String, dynamic>> rawLogs, {
    FrequencyTimeframe timeframe = FrequencyTimeframe.thisWeek,
    MuscleReportMode mode = MuscleReportMode.weekly,
    bool includeSecondary = true,
    int selectedWorkoutIndex = 0,
  }) {
    final now = DateTime.now();
    DateTime startRange;
    DateTime endRange;
    int targetDays;

    if (timeframe == FrequencyTimeframe.thisWeek) {
      final currentWeekday = now.weekday; // 1 = Mon, 7 = Sun
      final monday = now.subtract(Duration(days: currentWeekday - 1));
      startRange = DateTime(monday.year, monday.month, monday.day);
      final sunday = startRange.add(const Duration(days: 6));
      endRange = DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59);
      targetDays = 5;
    } else {
      startRange = DateTime(now.year, now.month, 1);
      final nextMonth = (now.month == 12)
          ? DateTime(now.year + 1, 1, 1)
          : DateTime(now.year, now.month + 1, 1);
      endRange = nextMonth.subtract(const Duration(seconds: 1));
      targetDays = 20;
    }

    final filtered = <Map<String, dynamic>>[];
    final uniqueDayKeys = <String>{};
    final weekDayTrained = <int, bool>{
      1: false,
      2: false,
      3: false,
      4: false,
      5: false,
      6: false,
      7: false,
    };

    final muscleCounts = <String, int>{
      'Chest': 0,
      'Back': 0,
      'Legs': 0,
      'Shoulders': 0,
      'Arms': 0,
      'Core': 0,
    };

    for (final log in rawLogs) {
      final rawDt = DateTime.tryParse(log['created_at']?.toString() ?? '');
      if (rawDt == null) continue;
      final localDt = rawDt.toLocal();

      if (localDt.isAfter(startRange.subtract(const Duration(seconds: 1))) &&
          localDt.isBefore(endRange.add(const Duration(seconds: 1)))) {
        filtered.add(log);

        final dayKey = '${localDt.year}-${localDt.month}-${localDt.day}';
        uniqueDayKeys.add(dayKey);

        if (timeframe == FrequencyTimeframe.thisWeek) {
          weekDayTrained[localDt.weekday] = true;
        }

        final title = (log['title']?.toString() ?? '').toLowerCase();
        _classifyMuscleGroups(title, muscleCounts);
      }
    }

    if (filtered.isEmpty && rawLogs.isNotEmpty) {
      for (final log in rawLogs) {
        final title = (log['title']?.toString() ?? '').toLowerCase();
        _classifyMuscleGroups(title, muscleCounts);
      }
    }

    final totalSessions = filtered.length;
    final daysTrained = uniqueDayKeys.length;
    final percentage = (daysTrained / targetDays).clamp(0.0, 1.0);

    final highThreshold = (timeframe == FrequencyTimeframe.thisWeek) ? 2 : 6;
    final medThreshold = (timeframe == FrequencyTimeframe.thisWeek) ? 1 : 2;

    final muscleSplits = muscleCounts.entries.map((entry) {
      final count = entry.value;
      String intensity;
      Color color;

      if (count >= highThreshold) {
        intensity = 'HEAVY';
        color = const Color(0xFFEF4444);
      } else if (count >= medThreshold) {
        intensity = 'MEDIUM';
        color = const Color(0xFFFB923C);
      } else if (count > 0) {
        intensity = 'LIGHT';
        color = const Color(0xFFFACC15);
      } else {
        intensity = 'NONE';
        color = const Color(0xFFD9D9DD);
      }

      return MuscleFrequency(
        muscleName: entry.key,
        sessionCount: count,
        intensity: intensity,
        intensityColor: color,
      );
    }).toList();

    final granularMuscles = _computeGranularMuscles(
      filtered,
      mode: mode,
      includeSecondary: includeSecondary,
      selectedWorkoutIndex: selectedWorkoutIndex,
    );
    final muscleHexColors = {
      for (final e in granularMuscles.entries) e.key: e.value.hexColor,
    };

    String insight;
    if (daysTrained >= targetDays) {
      insight = '🔥 Peak consistency! Optimal hypertrophy volume achieved.';
    } else if (daysTrained >= (targetDays * 0.6).round()) {
      insight = '⚡ On track! Good training frequency with balanced rest.';
    } else if (daysTrained > 0) {
      insight = '🌱 Active progress. Aim for 2 more sessions to hit weekly target.';
    } else {
      insight = '💤 Rest period detected. Ready for your next training session!';
    }

    return TrainingFrequencyReport(
      timeframe: timeframe,
      totalSessions: totalSessions,
      uniqueDaysTrained: daysTrained,
      targetDays: targetDays,
      frequencyPercentage: percentage,
      muscleSplits: muscleSplits,
      summaryInsight: insight,
      weekDayTrained: weekDayTrained,
      filteredLogs: filtered,
      mode: mode,
      includeSecondary: includeSecondary,
      granularMuscles: granularMuscles,
      muscleHexColors: muscleHexColors,
    );
  }

  /// Exact Unit 45 muscle targeting & 4-tier coloring logic from Unit45-Muscle-Report.html.
  static Map<String, GranularMuscleStatus> _computeGranularMuscles(
    List<Map<String, dynamic>> sessions, {
    required MuscleReportMode mode,
    required bool includeSecondary,
    required int selectedWorkoutIndex,
  }) {
    final result = <String, GranularMuscleStatus>{};

    if (mode == MuscleReportMode.workout && sessions.isNotEmpty) {
      final safeIndex = selectedWorkoutIndex.clamp(0, sessions.length - 1);
      final session = sessions[safeIndex];
      final exercises = resolveExercisesForLog(session);
      final activations =
          exercises.map((e) => (name: e, act: classifyExerciseMuscles(e))).toList();

      for (final id in MuscleMapSvgPaths.svgGroups.keys) {
        final primaryCount =
            activations.where((e) => e.act.primary.contains(id)).length;
        final matches = activations
            .where(
              (e) =>
                  e.act.primary.contains(id) ||
                  (includeSecondary && e.act.secondary.contains(id)),
            )
            .toList();

        final tier = primaryCount >= 2
            ? 3
            : primaryCount == 1
                ? 2
                : matches.isNotEmpty
                    ? 1
                    : 0;
        const statusLabels = ['Untargeted', 'Light', 'Moderate', 'Intense'];

        result[id] = GranularMuscleStatus(
          id: id,
          label: MuscleMapSvgPaths.labels[id] ?? id,
          tier: tier,
          count: matches.length,
          statusText: statusLabels[tier],
          detailText: matches.isEmpty
              ? 'Not targeted in this workout'
              : matches.map((e) => e.name).join(' · '),
          hexColor: MuscleMapSvgPaths.paletteHex[tier],
        );
      }
      return result;
    }

    // Weekly / Timeframe mode
    final sessionActivations = sessions.map((s) {
      final title = (s['title']?.toString() ?? 'Workout').trim();
      final exercises = resolveExercisesForLog(s);
      final acts = exercises.map(classifyExerciseMuscles).toList();
      return (title: title, acts: acts);
    }).toList();

    for (final id in MuscleMapSvgPaths.svgGroups.keys) {
      final matchedTitles = <String>[];
      for (final s in sessionActivations) {
        final hit = s.acts.any(
          (a) =>
              a.primary.contains(id) ||
              (includeSecondary && a.secondary.contains(id)),
        );
        if (hit) matchedTitles.add(s.title);
      }

      final count = matchedTitles.length;
      final tier = count >= 3 ? 3 : count;

      result[id] = GranularMuscleStatus(
        id: id,
        label: MuscleMapSvgPaths.labels[id] ?? id,
        tier: tier,
        count: count,
        statusText: '$count workout${count == 1 ? '' : 's'}',
        detailText: matchedTitles.isEmpty
            ? 'Not trained in this period'
            : matchedTitles.join(' · '),
        hexColor: MuscleMapSvgPaths.paletteHex[tier],
      );
    }

    return result;
  }

  /// Categorizes a workout title into coarse muscle groups for backward compatibility.
  static void _classifyMuscleGroups(String title, Map<String, int> counts) {
    final t = title.toLowerCase();
    bool matched = false;

    if (t.contains('leg') ||
        t.contains('squat') ||
        t.contains('quad') ||
        t.contains('hamstring') ||
        t.contains('calf') ||
        t.contains('calves') ||
        t.contains('glute') ||
        t.contains('lunge') ||
        t.contains('rdl') ||
        t.contains('lower') ||
        t.contains('deadlift') ||
        t.contains('leg extension') ||
        t.contains('leg press') ||
        t.contains('cardio') ||
        t.contains('run') ||
        t.contains('cycle') ||
        t.contains('treadmill') ||
        t.contains('hiit')) {
      counts['Legs'] = (counts['Legs'] ?? 0) + 1;
      matched = true;
    }

    if (t.contains('chest') ||
        t.contains('bench') ||
        t.contains('pec') ||
        t.contains('push')) {
      counts['Chest'] = (counts['Chest'] ?? 0) + 1;
      counts['Shoulders'] = (counts['Shoulders'] ?? 0) + 1;
      counts['Arms'] = (counts['Arms'] ?? 0) + 1;
      matched = true;
    }

    if (t.contains('back') ||
        t.contains('pull') ||
        t.contains('row') ||
        t.contains('lat') ||
        t.contains('deadlift')) {
      counts['Back'] = (counts['Back'] ?? 0) + 1;
      counts['Arms'] = (counts['Arms'] ?? 0) + 1;
      matched = true;
    }

    if (t.contains('shoulder') ||
        t.contains('delt') ||
        t.contains('overhead') ||
        t.contains('military')) {
      counts['Shoulders'] = (counts['Shoulders'] ?? 0) + 1;
      matched = true;
    }

    if (t.contains('arm') ||
        t.contains('bicep') ||
        t.contains('tricep') ||
        t.contains('curl') ||
        t.contains('dip')) {
      counts['Arms'] = (counts['Arms'] ?? 0) + 1;
      matched = true;
    }

    if (t.contains('core') ||
        t.contains('ab') ||
        t.contains('plank') ||
        t.contains('crunch')) {
      counts['Core'] = (counts['Core'] ?? 0) + 1;
      matched = true;
    }

    if (!matched) {
      counts['Chest'] = (counts['Chest'] ?? 0) + 1;
      counts['Back'] = (counts['Back'] ?? 0) + 1;
      counts['Legs'] = (counts['Legs'] ?? 0) + 1;
    }
  }
}
