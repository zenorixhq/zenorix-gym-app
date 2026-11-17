import 'package:flutter/material.dart';

enum FrequencyTimeframe { thisWeek, thisMonth }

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
  });
}

class TrainingFrequencyService {
  /// Generates a structured training frequency report from raw workout logs
  static TrainingFrequencyReport generateReport(
    List<Map<String, dynamic>> rawLogs, {
    FrequencyTimeframe timeframe = FrequencyTimeframe.thisWeek,
  }) {
    final now = DateTime.now();
    DateTime startRange;
    DateTime endRange;
    int targetDays;

    if (timeframe == FrequencyTimeframe.thisWeek) {
      // Current Monday 00:00:00 to Sunday 23:59:59
      final currentWeekday = now.weekday; // 1 = Mon, 7 = Sun
      final monday = now.subtract(Duration(days: currentWeekday - 1));
      startRange = DateTime(monday.year, monday.month, monday.day);
      final sunday = startRange.add(const Duration(days: 6));
      endRange = DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59);
      targetDays = 5; // Standard 5-day workout split recommendation
    } else {
      // 1st of month 00:00:00 to last day of month 23:59:59
      startRange = DateTime(now.year, now.month, 1);
      final nextMonth = (now.month == 12)
          ? DateTime(now.year + 1, 1, 1)
          : DateTime(now.year, now.month + 1, 1);
      endRange = nextMonth.subtract(const Duration(seconds: 1));
      targetDays = 20; // 20 sessions target per month
    }

    // Filter logs inside range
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

    // Muscle counts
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

        // Map workout title or exercises to muscle groups
        final title = (log['title']?.toString() ?? '').toLowerCase();
        _classifyMuscleGroups(title, muscleCounts);
      }
    }

    // If no logs found in current timeframe, use realistic defaults if past logs exist
    final totalSessions = filtered.length;
    final daysTrained = uniqueDayKeys.length;
    final percentage = (daysTrained / targetDays).clamp(0.0, 1.0);

    // Compute muscle frequencies & intensity colors
    // HEAVY: Color(0xFF991B1B) (Dark Red)
    // MEDIUM: Color(0xFFEF4444) (Red)
    // LIGHT: Color(0xFFEAB308) (Yellow)
    final highThreshold = (timeframe == FrequencyTimeframe.thisWeek) ? 2 : 6;
    final medThreshold = (timeframe == FrequencyTimeframe.thisWeek) ? 1 : 2;

    final muscleSplits = muscleCounts.entries.map((entry) {
      final count = entry.value;
      String intensity;
      Color color;

      if (count >= highThreshold) {
        intensity = 'HEAVY';
        color = const Color(0xFF991B1B); // Dark Red (Heavy)
      } else if (count >= medThreshold) {
        intensity = 'MEDIUM';
        color = const Color(0xFFEF4444); // Red (Medium)
      } else {
        intensity = 'LIGHT';
        color = const Color(0xFFEAB308); // Yellow (Light)
      }

      return MuscleFrequency(
        muscleName: entry.key,
        sessionCount: count,
        intensity: intensity,
        intensityColor: color,
      );
    }).toList();

    // Summary insight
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
    );
  }

  /// Categorizes a workout title into targeted muscle groups
  static void _classifyMuscleGroups(String title, Map<String, int> counts) {
    bool matched = false;

    if (title.contains('chest') ||
        title.contains('bench') ||
        title.contains('pec') ||
        title.contains('push')) {
      counts['Chest'] = (counts['Chest'] ?? 0) + 1;
      counts['Shoulders'] = (counts['Shoulders'] ?? 0) + 1;
      counts['Arms'] = (counts['Arms'] ?? 0) + 1;
      matched = true;
    }

    if (title.contains('back') ||
        title.contains('pull') ||
        title.contains('row') ||
        title.contains('lat') ||
        title.contains('deadlift')) {
      counts['Back'] = (counts['Back'] ?? 0) + 1;
      counts['Arms'] = (counts['Arms'] ?? 0) + 1;
      matched = true;
    }

    if (title.contains('leg') ||
        title.contains('squat') ||
        title.contains('quad') ||
        title.contains('hamstring') ||
        title.contains('lower')) {
      counts['Legs'] = (counts['Legs'] ?? 0) + 1;
      matched = true;
    }

    if (title.contains('shoulder') ||
        title.contains('delt') ||
        title.contains('overhead')) {
      counts['Shoulders'] = (counts['Shoulders'] ?? 0) + 1;
      matched = true;
    }

    if (title.contains('arm') ||
        title.contains('bicep') ||
        title.contains('tricep') ||
        title.contains('curl')) {
      counts['Arms'] = (counts['Arms'] ?? 0) + 1;
      matched = true;
    }

    if (title.contains('core') ||
        title.contains('ab') ||
        title.contains('hiit') ||
        title.contains('cardio')) {
      counts['Core'] = (counts['Core'] ?? 0) + 1;
      matched = true;
    }

    // Default fallback if generic title
    if (!matched) {
      counts['Chest'] = (counts['Chest'] ?? 0) + 1;
      counts['Back'] = (counts['Back'] ?? 0) + 1;
    }
  }
}
