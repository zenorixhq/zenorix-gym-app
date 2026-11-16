import 'dart:async';

import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:flutter/foundation.dart';

enum WorkoutSessionCardType { start, ongoing, rest }

class WorkoutSessionViewModel extends ChangeNotifier {
  // WORKOUT DATA

  final List<WorkoutExercise> exercises;
  final String workoutTitle;
  final int plannedCalories;
  final int plannedDurationMinutes;
  final DateTime startTime;

  WorkoutSessionViewModel({
    List<WorkoutExercise>? initialExercises,
    String? title,
    int? plannedCalories,
    int? plannedDurationMinutes,
  })  : exercises = (initialExercises != null && initialExercises.isNotEmpty)
            ? initialExercises
            : WorkoutDummyData.chestWorkout,
        workoutTitle = title ?? 'Chest Workout',
        plannedCalories = plannedCalories ??
            ((initialExercises?.length ?? 5) * 65),
        plannedDurationMinutes = plannedDurationMinutes ??
            ((initialExercises?.length ?? 5) * 7),
        startTime = DateTime.now();

  int get actualElapsedMinutes {
    final elapsedSec = DateTime.now().difference(startTime).inSeconds;
    return (elapsedSec / 60).ceil();
  }

  int get effectiveDurationMinutes {
    final actual = actualElapsedMinutes;
    // If the user spent 2+ minutes in the session, use actual elapsed time
    if (actual >= 2) {
      return actual;
    }
    // Otherwise fallback to planned routine duration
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

  int _currentExerciseIndex = 0;

  int get currentExerciseIndex => _currentExerciseIndex;

  WorkoutExercise get currentExercise => exercises[_currentExerciseIndex];

  int get totalExercises => exercises.length;

  bool get isLastExercise => _currentExerciseIndex == exercises.length - 1;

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
    if (_restTotalSeconds == 0) {
      return 1.0;
    }

    return (_restElapsedSeconds / _restTotalSeconds).clamp(0.0, 1.0);
  }

  // TIMER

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
    _cardType = WorkoutSessionCardType.ongoing;

    notifyListeners();
    _startExerciseTimer();
  }

  // ADD REST TIME

  void addRestTime() {
    _restTotalSeconds += 20;

    notifyListeners();
  }

  // SKIP REST

  void skipRest() {
    _timer?.cancel();

    _cardType = WorkoutSessionCardType.ongoing;

    notifyListeners();
    _startExerciseTimer();
  }

  // NEXT EXERCISE

  bool goToNextExercise() {
    _timer?.cancel();

    if (isLastExercise) {
      return false;
    }

    _currentExerciseIndex++;

    _exerciseElapsedSeconds = 0;

    _restElapsedSeconds = 0;
    _restTotalSeconds = initialRestSeconds;

    _cardType = WorkoutSessionCardType.start;

    notifyListeners();

    return true;
  }

  // PREVIOUS EXERCISE

  void goToPreviousExercise() {
    if (_currentExerciseIndex == 0) {
      return;
    }

    _timer?.cancel();

    _currentExerciseIndex--;

    _exerciseElapsedSeconds = 0;

    _restElapsedSeconds = 0;
    _restTotalSeconds = initialRestSeconds;

    _cardType = WorkoutSessionCardType.start;

    notifyListeners();
  }

  // TIME FORMAT

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // DISPOSE

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
