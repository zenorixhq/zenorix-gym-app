import 'dart:async';

import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:flutter/foundation.dart';

enum WorkoutSessionCardType { start, ongoing, rest }

class SessionSetLog {
  double weight;
  int reps;
  bool done;
  final String previous;

  SessionSetLog({
    required this.weight,
    required this.reps,
    this.done = false,
    this.previous = '—',
  });
}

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
  })  : exercises = initialExercises != null
            ? List<WorkoutExercise>.from(initialExercises)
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

  void addExercise(WorkoutExercise exercise) {
    exercises.add(exercise);
    notifyListeners();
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

  /// Total sets for a given exercise index from the live session set logs
  int getExerciseTotalSets(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= exercises.length) {
      return 3 + extraSetsPerExercise;
    }
    final logs = getSetLogsForExercise(exerciseIndex);
    return logs.isNotEmpty ? logs.length : parseExerciseSets(exercises[exerciseIndex]);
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

  /// Total reps across all exercises and their sets, reflecting live session logs
  int get totalWorkoutReps {
    int sum = 0;
    for (int i = 0; i < exercises.length; i++) {
      final logs = getSetLogsForExercise(i);
      for (final s in logs) {
        sum += s.reps;
      }
    }
    return sum;
  }

  /// Exact target reps for the active set (reflecting Log mode edits & progression)
  int get currentExerciseTargetReps {
    if (exercises.isEmpty) return 10;
    final logs = getSetLogsForExercise(_currentExerciseIndex);
    if (logs.isNotEmpty) {
      final idx = _currentSetIndex.clamp(0, logs.length - 1);
      return logs[idx].reps;
    }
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
    addSetToExercise(_currentExerciseIndex);
  }

  /// Formatted reps string reflecting the exact value from library (e.g. "15 Reps")
  String get currentExerciseRepsText => '$currentExerciseTargetReps Reps';

  /// Formatted set string for current exercise (e.g. "SET 1/3", "SET 2/3")
  String get currentExerciseSetText =>
      'SET $currentSetNumber/$currentExerciseTotalSets';

  /// Exact target weight for the active set (reflecting Log mode edits & defaults)
  double get currentExerciseTargetWeight {
    if (exercises.isEmpty) return 0.0;
    final logs = getSetLogsForExercise(_currentExerciseIndex);
    if (logs.isNotEmpty) {
      final idx = _currentSetIndex.clamp(0, logs.length - 1);
      return logs[idx].weight;
    }
    final prog =
        ProgressiveOverloadService.getProgression(currentExercise.title);
    return prog.currentWeight;
  }

  /// Adjusts the active set's weight in both Focus mode and Log mode
  void adjustCurrentSetWeight(double deltaKg) {
    if (exercises.isEmpty) return;
    final logs = getSetLogsForExercise(_currentExerciseIndex);
    if (logs.isEmpty) return;
    final idx = _currentSetIndex.clamp(0, logs.length - 1);
    logs[idx].weight = (logs[idx].weight + deltaKg).clamp(0.0, 300.0);
    notifyListeners();
  }

  /// Moves Focus mode cursor to the first uncompleted set (so toggling from Log mode resumes where the user left off)
  void syncFocusCursorToFirstIncomplete() {
    if (exercises.isEmpty) return;
    _timer?.cancel();
    _exerciseElapsedSeconds = 0;
    _restElapsedSeconds = 0;
    _cardType = WorkoutSessionCardType.start;

    for (int exIdx = 0; exIdx < exercises.length; exIdx++) {
      final logs = getSetLogsForExercise(exIdx);
      for (int setIdx = 0; setIdx < logs.length; setIdx++) {
        if (!logs[setIdx].done) {
          _currentExerciseIndex = exIdx;
          _currentSetIndex = setIdx;
          notifyListeners();
          return;
        }
      }
    }

    // All sets completed: point to the final set
    _currentExerciseIndex = exercises.length - 1;
    final lastLogs = getSetLogsForExercise(_currentExerciseIndex);
    _currentSetIndex = lastLogs.isNotEmpty ? lastLogs.length - 1 : 0;
    notifyListeners();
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

  bool get isAllSetsCompleted =>
      totalWorkoutSets > 0 && completedSetsCount >= totalWorkoutSets;

  /// Only exercises where at least 1 set was marked done.
  List<WorkoutExercise> get completedExercisesList {
    final result = <WorkoutExercise>[];
    for (var i = 0; i < exercises.length; i++) {
      final doneCount = getSetLogsForExercise(i).where((s) => s.done).length;
      if (doneCount > 0) {
        result.add(exercises[i]);
      }
    }
    return result;
  }

  /// Dynamic duration: actual elapsed minutes if >= 2 min, otherwise scaled by completed sets ratio
  int get effectiveDurationMinutes {
    final actual = actualElapsedMinutes;
    if (actual >= 2) {
      return actual;
    }
    final base = plannedDurationMinutes > 0 ? plannedDurationMinutes : 30;
    final total = totalWorkoutSets;
    final done = completedSetsCount;
    if (total > 0 && done > 0 && done < total) {
      return (base * (done / total)).round().clamp(1, base);
    }
    return base;
  }

  int get effectiveCaloriesBurnt {
    final actual = actualElapsedMinutes;
    final baseDur = plannedDurationMinutes > 0 ? plannedDurationMinutes : 30;
    final baseCal = plannedCalories > 0 ? plannedCalories : 280;
    final total = totalWorkoutSets;
    final done = completedSetsCount;

    if (actual >= 2) {
      final rate = baseCal / baseDur;
      return (actual * rate).round().clamp(20, 1500);
    }
    if (total > 0 && done > 0 && done < total) {
      return (baseCal * (done / total)).round().clamp(10, baseCal);
    }
    return baseCal;
  }

  int get currentExerciseIndex => _currentExerciseIndex;

  int get currentSetIndex => _currentSetIndex;

  WorkoutExercise get currentExercise => exercises[_currentExerciseIndex];

  WorkoutExercise? get currentExerciseOrNull => exercises.isEmpty
      ? null
      : exercises[_currentExerciseIndex.clamp(0, exercises.length - 1)];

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

  void _markCurrentSetDone() {
    if (exercises.isEmpty) return;
    final logs = getSetLogsForExercise(_currentExerciseIndex);
    if (_currentSetIndex >= 0 && _currentSetIndex < logs.length) {
      logs[_currentSetIndex].done = true;
    }
  }

  void _finishRest() {
    _timer?.cancel();
    _markCurrentSetDone();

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
    _markCurrentSetDone();

    if (isLastSetOfWorkout) {
      notifyListeners();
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

  // ==================== UNIT 45 SET LOGGING & REST TIMER ====================

  final Map<int, List<SessionSetLog>> _setLogs = {};
  final Map<int, int> _exerciseRestSeconds = {};
  final Map<int, String> _exerciseNotes = {};
  Timer? _sessionClockTimer;
  Timer? _restCountdownTimer;
  int _sessionElapsedSeconds = 0;
  int _restCountdownSeconds = 0;

  int get sessionElapsedSeconds => _sessionElapsedSeconds;
  String get formattedSessionDuration => formatTime(_sessionElapsedSeconds);
  int get restCountdownSeconds => _restCountdownSeconds;
  String get formattedRestCountdown => formatTime(_restCountdownSeconds);

  void startSessionClock() {
    _sessionClockTimer?.cancel();
    _sessionClockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _sessionElapsedSeconds++;
      notifyListeners();
    });
  }

  static double estimatedOneRepMax(double weight, int reps) {
    if (weight <= 0) return 0;
    if (reps <= 1) return weight;
    return weight * (1.0 + reps / 30.0);
  }

  List<SessionSetLog> getSetLogsForExercise(int exerciseIdx) {
    return _setLogs.putIfAbsent(exerciseIdx, () {
      if (exerciseIdx < 0 || exerciseIdx >= exercises.length) return [];
      final ex = exercises[exerciseIdx];
      final prog = ProgressiveOverloadService.getProgression(ex.title);

      // If the user has logged this exercise before, pre-fill exact sets, reps, and weights from their last workout
      if (prog.history.isNotEmpty) {
        final last = prog.history.last;
        if (last.setLogs.isNotEmpty) {
          return last.setLogs.map((s) {
            final wStr = s.weight % 1 == 0
                ? s.weight.toStringAsFixed(0)
                : s.weight.toStringAsFixed(1);
            return SessionSetLog(
              weight: s.weight,
              reps: s.reps,
              previous: '$wStr × ${s.reps}',
            );
          }).toList();
        }

        final lastSets = (last.sets > 0 ? last.sets : prog.currentSets).clamp(1, 10);
        final lastWeight = last.weight > 0 ? last.weight : prog.currentWeight;
        final lastReps = last.reps > 0 ? last.reps : prog.currentReps;
        final wStr = lastWeight % 1 == 0
            ? lastWeight.toStringAsFixed(0)
            : lastWeight.toStringAsFixed(1);
        final prevStr = lastWeight > 0 ? '$wStr × $lastReps' : '—';
        return List.generate(
          lastSets,
          (j) => SessionSetLog(
            weight: lastWeight,
            reps: lastReps,
            previous: j == 0 ? prevStr : '—',
          ),
        );
      }

      final setCount = parseExerciseSets(ex);
      final repCount = prog.currentReps > 0
          ? prog.currentReps
          : parseExerciseReps(ex.reps);
      final weightVal = prog.currentWeight > 0
          ? prog.currentWeight
          : (double.tryParse(
                RegExp(r'\d+(?:\.\d+)?')
                        .firstMatch(ex.recommendedWeight)
                        ?.group(0) ??
                    '20',
              ) ??
              20.0);
      return List.generate(
        setCount.clamp(1, 10),
        (_) => SessionSetLog(
          weight: weightVal,
          reps: repCount,
          previous: '—',
        ),
      );
    });
  }

  /// Returns exact per-set `(weight, reps)` pairs for [exerciseIdx] (only done sets when [onlyDone] is true).
  List<({double weight, int reps})> getCompletedSetPairs(
    int exerciseIdx, {
    bool onlyDone = false,
  }) {
    final logs = getSetLogsForExercise(exerciseIdx);
    final doneLogs = logs.where((s) => s.done).toList();
    if (onlyDone) {
      return doneLogs.map((s) => (weight: s.weight, reps: s.reps)).toList();
    }
    final activeLogs = doneLogs.isNotEmpty ? doneLogs : logs;
    return activeLogs.map((s) => (weight: s.weight, reps: s.reps)).toList();
  }

  /// Builds a title-keyed map of per-set `(weight, reps)` lists from the session cards.
  Map<String, List<({double weight, int reps})>> buildLoggedSetLists({
    bool onlyDone = false,
  }) {
    final result = <String, List<({double weight, int reps})>>{};
    for (var i = 0; i < exercises.length; i++) {
      final pairs = getCompletedSetPairs(i, onlyDone: onlyDone);
      if (!onlyDone || pairs.isNotEmpty) {
        result[exercises[i].title] = pairs;
      }
    }
    return result;
  }

  /// Summarizes the highest weight, highest reps, and completed sets count
  /// logged on [WorkoutLogExerciseCard] for [exerciseIdx].
  ({double weight, int reps, int sets})? getLoggedSummaryForExercise(
    int exerciseIdx, {
    bool onlyDone = false,
  }) {
    final logs = getSetLogsForExercise(exerciseIdx);
    final doneLogs = logs.where((s) => s.done).toList();
    if (onlyDone && doneLogs.isEmpty) return null;
    final activeLogs = doneLogs.isNotEmpty ? doneLogs : logs;
    if (activeLogs.isEmpty) {
      return (weight: 0.0, reps: 10, sets: 3);
    }
    double maxWeight = 0.0;
    int maxReps = 0;
    for (final s in activeLogs) {
      if (s.weight > maxWeight) maxWeight = s.weight;
      if (s.reps > maxReps) maxReps = s.reps;
    }
    return (
      weight: maxWeight,
      reps: maxReps > 0 ? maxReps : 10,
      sets: doneLogs.isNotEmpty ? doneLogs.length : activeLogs.length,
    );
  }

  /// Builds a title-keyed map of peak logged weight/reps/sets from the session cards.
  Map<String, ({double weight, int reps, int sets})>
      buildLoggedExerciseSummaries({bool onlyDone = false}) {
    final result = <String, ({double weight, int reps, int sets})>{};
    for (var i = 0; i < exercises.length; i++) {
      final summary = getLoggedSummaryForExercise(i, onlyDone: onlyDone);
      if (summary != null) {
        result[exercises[i].title] = summary;
      }
    }
    return result;
  }

  int getExerciseRestSeconds(int exerciseIdx) {
    if (_exerciseRestSeconds.containsKey(exerciseIdx)) {
      return _exerciseRestSeconds[exerciseIdx]!;
    }
    if (exerciseIdx >= 0 && exerciseIdx < exercises.length) {
      return exercises[exerciseIdx].restSeconds;
    }
    return 90;
  }

  void setExerciseRestSeconds(int exerciseIdx, int seconds) {
    _exerciseRestSeconds[exerciseIdx] = seconds;
    notifyListeners();
  }

  String getExerciseNote(int exerciseIdx) => _exerciseNotes[exerciseIdx] ?? '';

  void setExerciseNote(int exerciseIdx, String note) {
    _exerciseNotes[exerciseIdx] = note.trim();
    notifyListeners();
  }

  int get completedSetsCount {
    int count = 0;
    for (var i = 0; i < exercises.length; i++) {
      count += getSetLogsForExercise(i).where((s) => s.done).length;
    }
    return count;
  }

  int get totalCompletedReps {
    int reps = 0;
    for (var i = 0; i < exercises.length; i++) {
      for (final s in getSetLogsForExercise(i)) {
        if (s.done) reps += s.reps;
      }
    }
    return reps;
  }

  double get totalVolumeKg {
    double vol = 0;
    for (var i = 0; i < exercises.length; i++) {
      for (final s in getSetLogsForExercise(i)) {
        if (s.done) vol += s.weight * s.reps;
      }
    }
    return vol;
  }

  void toggleSetDone(int exerciseIdx, int setIdx) {
    final logs = getSetLogsForExercise(exerciseIdx);
    if (setIdx < 0 || setIdx >= logs.length) return;
    logs[setIdx].done = !logs[setIdx].done;
    if (logs[setIdx].done) {
      final rest = getExerciseRestSeconds(exerciseIdx);
      if (rest > 0) {
        _startRestCountdown(rest);
      }
    }
    notifyListeners();
  }

  void updateSetValues(
    int exerciseIdx,
    int setIdx, {
    double? weight,
    int? reps,
  }) {
    final logs = getSetLogsForExercise(exerciseIdx);
    if (setIdx < 0 || setIdx >= logs.length) return;
    if (weight != null) logs[setIdx].weight = weight;
    if (reps != null) logs[setIdx].reps = reps;
    notifyListeners();
  }

  void addSetToExercise(int exerciseIdx) {
    final logs = getSetLogsForExercise(exerciseIdx);
    final last = logs.isNotEmpty
        ? logs.last
        : SessionSetLog(weight: 20, reps: 10, previous: '20 × 10');
    logs.add(SessionSetLog(
      weight: last.weight,
      reps: last.reps,
      previous: last.previous,
    ));
    notifyListeners();
  }

  void removeSetFromExercise(int exerciseIdx, int setIdx) {
    final logs = getSetLogsForExercise(exerciseIdx);
    if (logs.length <= 1 || setIdx < 0 || setIdx >= logs.length) return;
    logs.removeAt(setIdx);
    notifyListeners();
  }

  void _startRestCountdown(int seconds) {
    _restCountdownTimer?.cancel();
    _restCountdownSeconds = seconds;
    _restCountdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_restCountdownSeconds <= 1) {
        _restCountdownSeconds = 0;
        t.cancel();
      } else {
        _restCountdownSeconds--;
      }
      notifyListeners();
    });
  }

  void skipRestTimer() {
    _restCountdownTimer?.cancel();
    _restCountdownSeconds = 0;
    notifyListeners();
  }

  void adjustRestTimer(int deltaSeconds) {
    _restCountdownSeconds = (_restCountdownSeconds + deltaSeconds).clamp(0, 600);
    if (_restCountdownSeconds == 0) _restCountdownTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionClockTimer?.cancel();
    _restCountdownTimer?.cancel();
    ProgressiveOverloadService.progressionsNotifier
        .removeListener(_onProgressionChanged);
    _timer?.cancel();
    super.dispose();
  }
}
