import 'dart:async';

import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:flutter/foundation.dart';

enum WorkoutSessionCardType { start, ongoing, rest }

class WorkoutSessionViewModel extends ChangeNotifier {
  // WORKOUT DATA
  final List<WorkoutExercise> exercises;
  final String workoutTitle;
  final int plannedCalories;
  final int plannedDurationMinutes;
  final DateTime startTime;
  final VoidCallback? onWorkoutCompleted;

  int _currentExerciseIndex = 0;
  int _currentSetIndex = 0;

  // Extra set configuration (0 by default; user can add dynamic bonus sets via + Extra Set button)
  final int extraSetsPerExercise;
  final Map<int, int> _dynamicExtraSets = {};

  WorkoutSessionViewModel({
    List<WorkoutExercise>? initialExercises,
    String? title,
    int? plannedCalories,
    int? plannedDurationMinutes,
    this.extraSetsPerExercise = 0,
    this.onWorkoutCompleted,
  })  : exercises = (initialExercises != null && initialExercises.isNotEmpty)
            ? initialExercises
            : WorkoutDummyData.chestWorkout,
        workoutTitle = title ?? 'Chest Workout',
        plannedCalories = plannedCalories ??
            ((initialExercises?.length ?? 5) * 65),
        plannedDurationMinutes = plannedDurationMinutes ??
            ((initialExercises?.length ?? 5) * 7),
        startTime = DateTime.now() {
    ProgressiveOverloadService.progressionsNotifier
        .addListener(_onProgressionChanged);
  }

  void _onProgressionChanged() {
    notifyListeners();
  }

  // ===================== SETS & REPS CALCULATIONS =====================

  /// Parses the total number of sets for a given exercise (e.g. "Set 1/4" -> 4)
  static int parseExerciseSets(WorkoutExercise ex) {
    if (ex.sets.contains('/')) {
      final afterSlash = ex.sets.split('/').last.trim();
      final match = RegExp(r'\d+').firstMatch(afterSlash);
      if (match != null) return int.parse(match.group(0)!);
    }
    final match = RegExp(r'\d+').firstMatch(ex.sets);
    if (match != null) return int.parse(match.group(0)!);
    return 3;
  }

  /// Parses fallback integer reps from a string (e.g. "12 Reps" -> 12)
  static int parseExerciseReps(String repsText) {
    final match = RegExp(r'\d+').firstMatch(repsText);
    return match != null ? int.parse(match.group(0)!) : 12;
  }

  /// Total sets for a given exercise index including the configured +1 extra set and dynamic sets
  int getExerciseTotalSets(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= exercises.length) {
      return 3 + extraSetsPerExercise;
    }
    final baseSets = parseExerciseSets(exercises[exerciseIndex]);
    final extra = extraSetsPerExercise + (_dynamicExtraSets[exerciseIndex] ?? 0);
    return baseSets + extra;
  }

  /// Total number of sets configured for the current exercise
  int get currentExerciseTotalSets =>
      getExerciseTotalSets(_currentExerciseIndex);

  /// 1-based set number for the current exercise (e.g. 1, 2, 3, 4)
  int get currentSetNumber => _currentSetIndex + 1;

  /// Total sets across all exercises in this workout session
  int get totalWorkoutSets {
    int total = 0;
    for (int i = 0; i < exercises.length; i++) {
      total += getExerciseTotalSets(i);
    }
    return total > 0 ? total : (exercises.length * (3 + extraSetsPerExercise));
  }

  /// 1-based overall set number across the entire workout (e.g. Set 1 to 16)
  int get currentOverallSetNumber {
    int setsBefore = 0;
    for (int i = 0; i < _currentExerciseIndex; i++) {
      setsBefore += getExerciseTotalSets(i);
    }
    return setsBefore + _currentSetIndex + 1;
  }

  /// Overall session set progress (0.0 to 1.0)
  double get overallSetsProgress {
    final total = totalWorkoutSets;
    if (total == 0) return 0.0;
    return (currentOverallSetNumber / total).clamp(0.0, 1.0);
  }

  /// Total reps across all exercises and their sets, pulling exact reps from library / progression
  int get totalWorkoutReps {
    int sum = 0;
    for (int i = 0; i < exercises.length; i++) {
      final sets = getExerciseTotalSets(i);
      final ex = exercises[i];
      final prog = ProgressiveOverloadService.getProgression(ex.title);
      final reps = prog.currentReps > 0
          ? prog.currentReps
          : parseExerciseReps(ex.reps);
      sum += sets * reps;
    }
    return sum;
  }

  /// Exact target reps saved in library / progression for the current exercise
  int get currentExerciseTargetReps {
    final prog =
        ProgressiveOverloadService.getProgression(currentExercise.title);
    return prog.currentReps > 0
        ? prog.currentReps
        : parseExerciseReps(currentExercise.reps);
  }

  /// Adds 1 additional set to the current exercise dynamically
  void addExtraSetToCurrentExercise() {
    _dynamicExtraSets[_currentExerciseIndex] =
        (_dynamicExtraSets[_currentExerciseIndex] ?? 0) + 1;
    notifyListeners();
  }

  /// Formatted reps string reflecting the exact value from library (e.g. "15 Reps")
  String get currentExerciseRepsText => '$currentExerciseTargetReps Reps';

  /// Formatted set string for current exercise (e.g. "SET 1/3", "SET 2/3")
  String get currentExerciseSetText =>
      'SET $currentSetNumber/$currentExerciseTotalSets';

  /// Exact target weight saved in library / progression for the current exercise
  double get currentExerciseTargetWeight {
    final prog =
        ProgressiveOverloadService.getProgression(currentExercise.title);
    return prog.currentWeight;
  }

  /// Formatted recommended weight text
  String get currentExerciseWeightText {
    final w = currentExerciseTargetWeight;
    final wStr = w % 1 == 0 ? w.toStringAsFixed(0) : w.toStringAsFixed(1);
    return '$wStr kg Recommended';
  }

  int get actualElapsedMinutes {
    final elapsedSec = DateTime.now().difference(startTime).inSeconds;
    return (elapsedSec / 60).ceil();
  }

  int get effectiveDurationMinutes {
    final actual = actualElapsedMinutes;
    if (actual >= 2) {
      return actual;
    }
    return plannedDurationMinutes > 0 ? plannedDurationMinutes : 30;
  }

  int get effectiveCaloriesBurnt {
    final actual = actualElapsedMinutes;
    if (actual >= 2) {
      final baseDur = plannedDurationMinutes > 0 ? plannedDurationMinutes : 30;
      final rate = plannedCalories / baseDur;
      return (actual * rate).round().clamp(50, 1500);
    }
    return plannedCalories > 0 ? plannedCalories : 280;
  }

  int get currentExerciseIndex => _currentExerciseIndex;

  int get currentSetIndex => _currentSetIndex;

  WorkoutExercise get currentExercise => exercises[_currentExerciseIndex];

  int get totalExercises => exercises.length;

  bool get isLastSetOfExercise =>
      _currentSetIndex >= currentExerciseTotalSets - 1;

  bool get isLastExercise => _currentExerciseIndex >= exercises.length - 1;

  bool get isLastSetOfWorkout => isLastExercise && isLastSetOfExercise;

  // SESSION STATE
  WorkoutSessionCardType _cardType = WorkoutSessionCardType.start;

  WorkoutSessionCardType get cardType => _cardType;

  // EXERCISE TIMER
  static const int exerciseTotalSeconds = 60;
  int _exerciseElapsedSeconds = 0;

  int get exerciseElapsedSeconds => _exerciseElapsedSeconds;

  double get exerciseProgress {
    return (_exerciseElapsedSeconds / exerciseTotalSeconds).clamp(0.0, 1.0);
  }

  // REST TIMER
  static const int initialRestSeconds = 30;
  int _restTotalSeconds = initialRestSeconds;
  int _restElapsedSeconds = 0;

  int get restElapsedSeconds => _restElapsedSeconds;
  int get restTotalSeconds => _restTotalSeconds;

  double get restProgress {
    if (_restTotalSeconds == 0) return 1.0;
    return (_restElapsedSeconds / _restTotalSeconds).clamp(0.0, 1.0);
  }

  Timer? _timer;

  // PLAY
  void startExercise() {
    _timer?.cancel();
    _cardType = WorkoutSessionCardType.ongoing;
    notifyListeners();
    _startExerciseTimer();
  }

  void _startExerciseTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_exerciseElapsedSeconds >= exerciseTotalSeconds) {
        timer.cancel();
        startRest();
        return;
      }
      _exerciseElapsedSeconds++;
      notifyListeners();
    });
  }

  // PAUSE → REST
  void startRest() {
    _timer?.cancel();
    _restElapsedSeconds = 0;
    _restTotalSeconds = initialRestSeconds;
    _cardType = WorkoutSessionCardType.rest;
    notifyListeners();
    _startRestTimer();
  }

  void _startRestTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restElapsedSeconds >= _restTotalSeconds) {
        timer.cancel();
        _finishRest();
        return;
      }
      _restElapsedSeconds++;
      notifyListeners();
    });
  }

  void _finishRest() {
    _timer?.cancel();

    if (isLastSetOfWorkout) {
      _cardType = WorkoutSessionCardType.start;
      notifyListeners();
      onWorkoutCompleted?.call();
      return;
    }

    if (!isLastSetOfExercise) {
      _currentSetIndex++;
    } else {
      _currentExerciseIndex++;
      _currentSetIndex = 0;
    }

    _exerciseElapsedSeconds = 0;
    _restElapsedSeconds = 0;
    _restTotalSeconds = initialRestSeconds;
    _cardType = WorkoutSessionCardType.start;

    notifyListeners();
  }

  // ADD REST TIME
  void addRestTime() {
    _restTotalSeconds += 20;
    notifyListeners();
  }

  // SKIP REST
  void skipRest() {
    _finishRest();
  }

  // NEXT SET / EXERCISE
  bool goToNextSetOrExercise() {
    _timer?.cancel();

    if (isLastSetOfWorkout) {
      return false;
    }

    if (!isLastSetOfExercise) {
      _currentSetIndex++;
    } else {
      _currentExerciseIndex++;
      _currentSetIndex = 0;
    }

    _exerciseElapsedSeconds = 0;
    _restElapsedSeconds = 0;
    _restTotalSeconds = initialRestSeconds;
    _cardType = WorkoutSessionCardType.start;

    notifyListeners();
    return true;
  }

  // Backward-compatible alias
  bool goToNextExercise() => goToNextSetOrExercise();

  // PREVIOUS SET / EXERCISE
  void goToPreviousSetOrExercise() {
    if (_currentSetIndex == 0 && _currentExerciseIndex == 0) {
      return;
    }

    _timer?.cancel();

    if (_currentSetIndex > 0) {
      _currentSetIndex--;
    } else if (_currentExerciseIndex > 0) {
      _currentExerciseIndex--;
      _currentSetIndex = getExerciseTotalSets(_currentExerciseIndex) - 1;
    }

    _exerciseElapsedSeconds = 0;
    _restElapsedSeconds = 0;
    _restTotalSeconds = initialRestSeconds;
    _cardType = WorkoutSessionCardType.start;

    notifyListeners();
  }

  // Backward-compatible alias
  void goToPreviousExercise() => goToPreviousSetOrExercise();

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    ProgressiveOverloadService.progressionsNotifier
        .removeListener(_onProgressionChanged);
    _timer?.cancel();
    super.dispose();
  }
}
