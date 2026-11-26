class ExerciseSessionRecord {
  final DateTime date;
  final double weight; // in kg
  final int reps;

  const ExerciseSessionRecord({
    required this.date,
    required this.weight,
    required this.reps,
  });

  /// Epley formula for Estimated 1 Rep Max
  double get estimated1RM => weight * (1 + (reps / 30.0));

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weight': weight,
        'reps': reps,
      };

  factory ExerciseSessionRecord.fromJson(Map<String, dynamic> json) {
    return ExerciseSessionRecord(
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      weight: (json['weight'] as num?)?.toDouble() ?? 20.0,
      reps: (json['reps'] as num?)?.toInt() ?? 10,
    );
  }
}

class ExerciseProgression {
  final String exerciseTitle;
  final double previousWeight;
  final int previousReps;
  final double currentWeight;
  final int currentReps;
  final List<ExerciseSessionRecord> history;

  const ExerciseProgression({
    required this.exerciseTitle,
    required this.previousWeight,
    required this.previousReps,
    required this.currentWeight,
    required this.currentReps,
    required this.history,
  });

  double get weightDelta => currentWeight - previousWeight;
  int get repsDelta => currentReps - previousReps;

  bool get isOverload => weightDelta > 0 || (weightDelta == 0 && repsDelta > 0);
  bool get isRegression => weightDelta < 0;

  /// Percentage weight increase
  double get percentageIncrease {
    if (previousWeight <= 0) return 0.0;
    return ((weightDelta / previousWeight) * 100).clamp(-100.0, 500.0);
  }

  /// Compact badge label (e.g. "+2.5kg", "+2 reps", "= Matched")
  String get deltaBadgeText {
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

  /// Full explanatory label (e.g. "+2.5 kg vs last week")
  String get fullDeltaLabel {
    if (weightDelta > 0) {
      final val = weightDelta % 1 == 0
          ? weightDelta.toStringAsFixed(0)
          : weightDelta.toStringAsFixed(1);
      return '+$val kg vs last week';
    } else if (weightDelta < 0) {
      final val = weightDelta.abs() % 1 == 0
          ? weightDelta.abs().toStringAsFixed(0)
          : weightDelta.abs().toStringAsFixed(1);
      return '-$val kg vs last week';
    } else if (repsDelta > 0) {
      return '+$repsDelta reps vs last week';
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
    if (weightDelta > 0) return weightDelta;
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
    List<ExerciseSessionRecord>? history,
  }) {
    return ExerciseProgression(
      exerciseTitle: exerciseTitle ?? this.exerciseTitle,
      previousWeight: previousWeight ?? this.previousWeight,
      previousReps: previousReps ?? this.previousReps,
      currentWeight: currentWeight ?? this.currentWeight,
      currentReps: currentReps ?? this.currentReps,
      history: history ?? this.history,
    );
  }
}
