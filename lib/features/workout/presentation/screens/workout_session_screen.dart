import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_completed_screen.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/leave_workout_progress.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/live_heart_rate_badge.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_log_exercise_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_action_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_session_progress_card.dart';
import 'package:fitnessapp/features/workout/services/custom_routine_service.dart';
import 'package:fitnessapp/features/workout/viewmodels/workout_session_view_model.dart';
import 'package:fitnessapp/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WorkoutSessionScreen extends StatefulWidget {
  final WorkoutProgram? program;
  final List<WorkoutExercise>? exercises;
  final String? workoutTitle;
  final bool isTrainerMode;
  final int? targetMemberId;
  final String? targetMemberName;

  const WorkoutSessionScreen({
    super.key,
    this.program,
    this.exercises,
    this.workoutTitle,
    this.isTrainerMode = false,
    this.targetMemberId,
    this.targetMemberName,
  });

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  late final WorkoutSessionViewModel _viewModel;
  bool _isLogView = true;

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
    _viewModel.startSessionClock();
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

  Future<void> _confirmAndFinishWorkout() async {
    if (!mounted) return;
    if (!_viewModel.isAllSetsCompleted) {
      final done = _viewModel.completedSetsCount;
      final total = _viewModel.totalWorkoutSets;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dlgCtx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Finish Workout Early?',
            style: TextStyle(
              fontFamily: 'ClashDisplay',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'You completed $done of $total sets. Do you want to finish now and calculate progress for only your completed sets?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dlgCtx).pop(false),
              child: const Text('Keep Training'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dlgCtx).pop(true),
              child: const Text('Finish & Log Done'),
            ),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }
    _navigateToCompleted(onlyDone: !_viewModel.isAllSetsCompleted);
  }

  void _navigateToCompleted({bool onlyDone = false}) {
    if (!mounted) return;
    final loggedSets = _viewModel.completedSetsCount;
    final loggedReps = _viewModel.totalCompletedReps;
    final doneExercises = onlyDone && _viewModel.completedExercisesList.isNotEmpty
        ? _viewModel.completedExercisesList
        : _viewModel.exercises;
    context.pushReplacement(
      AppRoutes.workoutCompleted,
      extra: WorkoutCompletedArgs(
        exercises: doneExercises,
        workoutTitle: _viewModel.workoutTitle,
        durationMinutes: _viewModel.effectiveDurationMinutes,
        caloriesBurnt: _viewModel.effectiveCaloriesBurnt,
        totalSets: loggedSets > 0 ? loggedSets : _viewModel.totalWorkoutSets,
        totalReps: loggedReps > 0 ? loggedReps : _viewModel.totalWorkoutReps,
        formattedDuration: _viewModel.formattedSessionDuration,
        totalVolumeKg: _viewModel.totalVolumeKg,
        loggedExerciseSummaries:
            _viewModel.buildLoggedExerciseSummaries(onlyDone: onlyDone),
        loggedSetLists: _viewModel.buildLoggedSetLists(onlyDone: onlyDone),
        isTrainerMode: widget.isTrainerMode,
        targetMemberId: widget.targetMemberId,
        targetMemberName: widget.targetMemberName,
      ),
    );
  }

  void _onNext() {
    final hasNext = _viewModel.goToNextSetOrExercise();
    if (!hasNext) {
      _navigateToCompleted();
    }
  }

  void _handleBack() {
    if (_viewModel.exercises.isEmpty) {
      context.pop();
      return;
    }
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

  Future<void> _showAddExerciseSheet() async {
    final all = CustomRoutineService.allLibraryExercises;
    final picked = await showModalBottomSheet<WorkoutExercise>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Exercise to Session',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: all.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final ex = all[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        ex.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${ex.equipment} · ${ex.primaryMuscle}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: AppColors.purpleBright,
                      ),
                      onTap: () => Navigator.of(ctx).pop(ex),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      _viewModel.addExercise(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercise = _viewModel.currentExerciseOrNull;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F7),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            onPressed: _handleBack,
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
              size: 20,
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
        body: Column(
          children: [
            // Sticky .top header matching attached HTML (Log workout + Finish + Duration/Volume/Sets + Rest)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Log workout',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _modeSwitcher(),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: _viewModel.completedSetsCount > 0
                            ? _confirmAndFinishWorkout
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.purpleBright,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFFE2E8F0),
                          disabledForegroundColor: const Color(0xFF94A3B8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Finish workout',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.isTrainerMode) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'PT Session · ${widget.targetMemberName ?? 'Client'}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF683AD1),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _liveStat('Duration', _viewModel.formattedSessionDuration),
                      _liveStat(
                        'Volume',
                        '${_viewModel.totalVolumeKg.round()} kg',
                      ),
                      _liveStat('Sets', '${_viewModel.completedSetsCount}'),
                    ],
                  ),
                  if (_viewModel.restCountdownSeconds > 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: AppColors.purpleBright,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Rest timer · ${_viewModel.formattedRestCountdown}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.purpleBright,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => _viewModel.adjustRestTimer(15),
                            style: TextButton.styleFrom(
                              minimumSize: Size.zero,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            child: const Text(
                              '+15s',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                          TextButton(
                            onPressed: _viewModel.skipRestTimer,
                            style: TextButton.styleFrom(
                              minimumSize: Size.zero,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            child: const Text(
                              'Skip',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Body: Log View (attached HTML cards) or Focus Mode (existing guided timer UI)
            Expanded(
              child: _isLogView || exercise == null
                  ? _buildLogViewBody()
                  : _buildFocusModeBody(exercise),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeSwitcher() {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _modeTab('Log', _isLogView, () => setState(() => _isLogView = true)),
          _modeTab(
            'Focus',
            !_isLogView,
            () {
              _viewModel.syncFocusCursorToFirstIncomplete();
              setState(() => _isLogView = false);
            },
          ),
        ],
      ),
    );
  }

  Widget _modeTab(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: active ? AppColors.purpleBright : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildLogViewBody() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_viewModel.exercises.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Text(
              'Quick Workout started. Tap + Add Exercise below to log your sets.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          )
        else
          ...List.generate(
            _viewModel.exercises.length,
            (i) => WorkoutLogExerciseCard(
              exerciseIndex: i,
              exercise: _viewModel.exercises[i],
              viewModel: _viewModel,
            ),
          ),
        OutlinedButton.icon(
          onPressed: _showAddExerciseSheet,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add Exercise'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.purpleBright,
            side: const BorderSide(color: AppColors.purpleBright),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildFocusModeBody(WorkoutExercise exercise) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        spacing: AppSpacing.xxl,
        children: [
          WorkoutSessionProgressCard(
            current: _viewModel.currentOverallSetNumber,
            total: _viewModel.totalWorkoutSets,
            completedSets: _viewModel.completedSetsCount,
            currentExercise: _viewModel.currentExerciseIndex + 1,
            totalExercises: _viewModel.totalExercises,
            currentSet: _viewModel.currentSetNumber,
            totalSetsInExercise: _viewModel.currentExerciseTotalSets,
          ),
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
            targetWeightKg: _viewModel.currentExerciseTargetWeight,
            onAdjustWeight: _viewModel.adjustCurrentSetWeight,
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
    );
  }

  Widget _liveStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
