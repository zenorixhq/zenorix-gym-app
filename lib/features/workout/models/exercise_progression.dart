class ExerciseSessionRecord {
  final DateTime date;
  final double weight; // in kg
  final int reps;
  final int sets;
  final List<({double weight, int reps})> setLogs;

  const ExerciseSessionRecord({
    required this.date,
    required this.weight,
    required this.reps,
    this.sets = 3,
    this.setLogs = const [],
  });

  /// Epley formula for Estimated 1 Rep Max
  double get estimated1RM => weight * (1 + (reps / 30.0));

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weight': weight,
        'reps': reps,
        'sets': sets,
        if (setLogs.isNotEmpty)
          'set_logs': setLogs
              .map((s) => {'weight': s.weight, 'reps': s.reps})
              .toList(),
      };

  factory ExerciseSessionRecord.fromJson(Map<String, dynamic> json) {
    final rawSetLogs = json['set_logs'] as List? ?? const [];
    final parsedSetLogs = rawSetLogs
        .whereType<Map>()
        .map((m) => (
              weight: (m['weight'] as num?)?.toDouble() ?? 0.0,
              reps: (m['reps'] as num?)?.toInt() ?? 10,
            ))
        .toList();
    return ExerciseSessionRecord(
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      weight: (json['weight'] as num?)?.toDouble() ?? 20.0,
      reps: (json['reps'] as num?)?.toInt() ?? 10,
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      setLogs: parsedSetLogs,
    );
  }
}

class ExerciseProgression {
  final String exerciseTitle;
  final double previousWeight;
  final int previousReps;
  final double currentWeight;
  final int currentReps;
  final int currentSets;
  final List<ExerciseSessionRecord> history;

  const ExerciseProgression({
    required this.exerciseTitle,
    required this.previousWeight,
    required this.previousReps,
    required this.currentWeight,
    required this.currentReps,
    this.currentSets = 3,
    required this.history,
  });

  /// Highest weight (kg) ever logged across recorded sessions (falls back to currentWeight).
  double get highestWeight {
    double best = 0.0;
    for (final r in history) {
      if (r.weight > best) best = r.weight;
    }
    return best > 0 ? best : currentWeight;
  }

  /// Highest reps ever logged across recorded sessions (falls back to currentReps).
  int get highestReps {
    int best = 0;
    for (final r in history) {
      if (r.reps > best) best = r.reps;
    }
    return best > 0 ? best : currentReps;
  }

  /// True only if this exercise has an established previous session (previousWeight > 0).
  /// For first-time clients / exercises, previousWeight is 0 and there is NO progressive overload yet.
  bool get hasProgression => previousWeight > 0 && currentWeight > 0;

  double get weightDelta => hasProgression ? (currentWeight - previousWeight) : 0.0;
  int get repsDelta => hasProgression ? (currentReps - previousReps) : 0;

  bool get isOverload => hasProgression && (weightDelta > 0 || (weightDelta == 0 && repsDelta > 0));
  bool get isRegression => hasProgression && weightDelta < 0;
  bool get isMatched => hasProgression && weightDelta == 0 && repsDelta == 0;

  /// Percentage weight increase
  double get percentageIncrease {
    if (!hasProgression || previousWeight <= 0) return 0.0;
    return ((weightDelta / previousWeight) * 100).clamp(-100.0, 500.0);
  }

  /// Compact badge label (e.g. "+2.5 kg", "+2 reps", "= Matched")
  String get deltaBadgeText {
    if (!hasProgression) return '';
    if (weightDelta > 0) {
      final val = weightDelta % 1 == 0
          ? weightDelta.toStringAsFixed(0)
          : weightDelta.toStringAsFixed(1);
      return '+$val kg';
    } else if (weightDelta < 0) {
      final val = weightDelta.abs() % 1 == 0
          ? weightDelta.abs().toStringAsFixed(0)
          : weightDelta.abs().toStringAsFixed(1);
      return '-$val kg';
    } else if (repsDelta > 0) {
      return '+$repsDelta reps';
    } else {
      return '= Matched';
    }
  }

  /// Full explanatory label (e.g. "+2.5 kg vs last session")
  String get fullDeltaLabel {
    if (!hasProgression) return 'Baseline session';
    if (weightDelta > 0) {
      final val = weightDelta % 1 == 0
          ? weightDelta.toStringAsFixed(0)
          : weightDelta.toStringAsFixed(1);
      return '+$val kg vs last session';
    } else if (weightDelta < 0) {
      final val = weightDelta.abs() % 1 == 0
          ? weightDelta.abs().toStringAsFixed(0)
          : weightDelta.abs().toStringAsFixed(1);
      return '-$val kg vs last session';
    } else if (repsDelta > 0) {
      return '+$repsDelta reps vs last session';
    } else {
      return 'Matched last session';
    }
  }

  /// Estimated 1RM of current lift
  double get current1RM => currentWeight * (1 + (currentReps / 30.0));

  /// Estimated 1RM of previous lift
  double get previous1RM => previousWeight * (1 + (previousReps / 30.0));

  /// Recommended next weight increment for progressive overload (e.g. 2.5 kg or positive weight delta)
  double get nextWeightIncrement {
    if (hasProgression && weightDelta > 0) return weightDelta;
    if (currentWeight >= 60) return 2.5;
    if (currentWeight >= 20) return 2.0;
    return 1.25;
  }

  ExerciseProgression copyWith({
    String? exerciseTitle,
    double? previousWeight,
    int? previousReps,
    double? currentWeight,
    int? currentReps,
    int? currentSets,
    List<ExerciseSessionRecord>? history,
  }) {
    return ExerciseProgression(
      exerciseTitle: exerciseTitle ?? this.exerciseTitle,
      previousWeight: previousWeight ?? this.previousWeight,
      previousReps: previousReps ?? this.previousReps,
      currentWeight: currentWeight ?? this.currentWeight,
      currentReps: currentReps ?? this.currentReps,
      currentSets: currentSets ?? this.currentSets,
      history: history ?? this.history,
    );
  }
}
