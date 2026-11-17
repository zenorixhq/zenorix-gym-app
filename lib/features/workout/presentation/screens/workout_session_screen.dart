import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/leave_workout_progress.dart';
import 'package:fitnessapp/shared/widgets/confirmation_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/live_heart_rate_badge.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_action_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_progress_card.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_completed_screen.dart';
import 'package:fitnessapp/features/workout/viewmodels/workout_session_view_model.dart';
import 'package:flutter/material.dart';

class WorkoutSessionScreen extends StatefulWidget {
  final WorkoutProgram? program;
  final List<WorkoutExercise>? exercises;
  final String? workoutTitle;

  const WorkoutSessionScreen({
    super.key,
    this.program,
    this.exercises,
    this.workoutTitle,
  });

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  late final WorkoutSessionViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    final exercises = widget.exercises ?? widget.program?.exercises;
    final title = widget.workoutTitle ?? widget.program?.title;
    final calories = widget.program?.estimatedCalories;
    final duration = widget.program?.durationMinutes;

    _viewModel = WorkoutSessionViewModel(
      initialExercises: exercises,
      title: title,
      plannedCalories: calories,
      plannedDurationMinutes: duration,
      extraSetsPerExercise: 0,
      onWorkoutCompleted: _navigateToCompleted,
    );
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();

    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _navigateToCompleted() {
    if (!mounted) return;
    context.pushReplacement(
      AppRoutes.workoutCompleted,
      extra: WorkoutCompletedArgs(
        exercises: _viewModel.exercises,
        workoutTitle: _viewModel.workoutTitle,
        durationMinutes: _viewModel.effectiveDurationMinutes,
        caloriesBurnt: _viewModel.effectiveCaloriesBurnt,
        totalSets: _viewModel.totalWorkoutSets,
        totalReps: _viewModel.totalWorkoutReps,
      ),
    );
  }

  // NEXT
  void _onNext() {
    final hasNext = _viewModel.goToNextSetOrExercise();

    if (!hasNext) {
      _navigateToCompleted();
    }
  }

  // BACK
  void _handleBack() {
    ConfirmationDialog.show(
      context: context,
      imagePath: 'assets/images/toast/leave_workout.png',
      title: 'Leave Workout?',
      description:
          'Your current workout is still in progress. Are you sure you want to leave?',
      primaryButtonText: 'Continue Workout',
      secondaryButtonText: 'Leave Workout',
      content: LeaveWorkoutProgress(
        total: _viewModel.totalWorkoutSets,
        current: _viewModel.currentOverallSetNumber,
        exerciseText:
            'Exercise ${_viewModel.currentExerciseIndex + 1} of ${_viewModel.totalExercises} (Set ${_viewModel.currentSetNumber}/${_viewModel.currentExerciseTotalSets})',
      ),
      onPrimary: () {},
      onSecondary: () {
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final exercise = _viewModel.currentExercise;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,

          leading: IconButton(
            onPressed: _handleBack,
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
              size: 24,
            ),
          ),

          title: Text(
            _viewModel.workoutTitle,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          centerTitle: true,
          actions: const [
            LiveHeartRateBadge(),
            SizedBox(width: AppSpacing.md),
          ],
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            spacing: AppSpacing.xxl,
            children: [
              WorkoutSessionProgressCard(
                current: _viewModel.currentOverallSetNumber,
                total: _viewModel.totalWorkoutSets,
                currentExercise: _viewModel.currentExerciseIndex + 1,
                totalExercises: _viewModel.totalExercises,
                currentSet: _viewModel.currentSetNumber,
                totalSetsInExercise: _viewModel.currentExerciseTotalSets,
              ),

              // Exercise image
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                child: Image.asset(
                  exercise.image,
                  width: double.infinity,
                  height: 350,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Image.asset(
                    'assets/images/workout/exercise.png',
                    width: double.infinity,
                    height: 350,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              WorkoutSessionActionCard(
                type: _viewModel.cardType,
                exerciseTitle: exercise.title,
                setText: _viewModel.currentExerciseSetText,
                repsText: _viewModel.currentExerciseRepsText,
                recommendedText: _viewModel.currentExerciseWeightText,
                restTime: _viewModel.formatTime(_viewModel.restElapsedSeconds),
                exerciseTime: _viewModel.formatTime(
                  _viewModel.exerciseElapsedSeconds,
                ),
                progress: _viewModel.cardType == WorkoutSessionCardType.rest
                    ? _viewModel.restProgress
                    : _viewModel.exerciseProgress,
                onPrevious: _viewModel.goToPreviousSetOrExercise,
                onPlay: _viewModel.startExercise,
                onPause: _viewModel.startRest,
                onNext: _onNext,
                onAddTime: _viewModel.addRestTime,
                onSkip: _viewModel.skipRest,
                onAddSet: _viewModel.addExtraSetToCurrentExercise,
              ),

              WorkoutListSection(
                exercises: _viewModel.exercises,
                title: "WORKOUT FLOW",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
