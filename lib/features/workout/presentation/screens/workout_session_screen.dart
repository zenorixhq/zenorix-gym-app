import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_completed_screen.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/leave_workout_dialog.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_exercise_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_action_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_progress_card.dart';
import 'package:fitnessapp/features/workout/viewmodels/workout_session_view_model.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key});

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  late final WorkoutSessionViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    _viewModel = WorkoutSessionViewModel();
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

  // NEXT
  void _onNext() {
    final hasNext = _viewModel.goToNextExercise();

    if (!hasNext) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              WorkoutCompletedScreen(exercises: _viewModel.exercises),
        ),
      );
    }
  }

  // BACK
  void _handleBack() {
    LeaveWorkoutDialog.show(
      context: context,
      onLeave: () {
        Navigator.of(context).pop();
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
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedArrowLeft01,
              color: Colors.black,
              size: 24,
            ),
          ),

          title: const Text(
            'Chest Workout',
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          centerTitle: true,
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: AppSpacing.xxl,
            right: AppSpacing.xxl,
            bottom: AppSpacing.xxl,
          ),
          child: Column(
            spacing: AppSpacing.xxl,
            children: [
              WorkoutSessionProgressCard(
                current: _viewModel.currentExerciseIndex + 1,
                total: _viewModel.totalExercises,
              ),

              // Exercise image
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                child: Image.asset(
                  'assets/images/workout/exercise.png',
                  width: double.infinity,
                  height: 350,
                  fit: BoxFit.cover,
                ),
              ),

              WorkoutSessionActionCard(
                type: _viewModel.cardType,
                setText: exercise.sets,
                repsText: exercise.reps,
                recommendedText: exercise.recommendedWeight,
                restTime: _viewModel.formatTime(_viewModel.restElapsedSeconds),
                exerciseTime: _viewModel.formatTime(
                  _viewModel.exerciseElapsedSeconds,
                ),
                progress: _viewModel.cardType == WorkoutSessionCardType.rest
                    ? _viewModel.restProgress
                    : _viewModel.exerciseProgress,
                onPrevious: _viewModel.goToPreviousExercise,
                onPlay: _viewModel.startExercise,
                onPause: _viewModel.startRest,
                onNext: _onNext,
                onAddTime: _viewModel.addRestTime,
                onSkip: _viewModel.skipRest,
              ),

              Column(
                spacing: AppSpacing.md,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WORKOUT FLOW', style: AppTypography.sectionLabel),

                  ..._viewModel.exercises.map(
                    (exercise) => WorkoutExerciseCard(
                      title: exercise.title,
                      image: exercise.image,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
