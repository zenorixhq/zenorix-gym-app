import 'dart:async';

import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/badges/presentation/widgets/achievement_celebration_modal.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_progression_modal.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_achievement_tile.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/shared/widgets/inbody_card.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:fitnessapp/features/profile/services/wearables_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutCompletedArgs {
  final List<WorkoutExercise> exercises;
  final String? workoutTitle;
  final int? caloriesBurnt;
  final int? durationMinutes;
  final int? totalSets;
  final int? totalReps;
  final String? formattedDuration;
  final double? totalVolumeKg;
  final Map<String, ({double weight, int reps, int sets})>?
      loggedExerciseSummaries;
  final Map<String, List<({double weight, int reps})>>? loggedSetLists;
  final bool isTrainerMode;
  final int? targetMemberId;
  final String? targetMemberName;

  const WorkoutCompletedArgs({
    required this.exercises,
    this.workoutTitle,
    this.caloriesBurnt,
    this.durationMinutes,
    this.totalSets,
    this.totalReps,
    this.formattedDuration,
    this.totalVolumeKg,
    this.loggedExerciseSummaries,
    this.loggedSetLists,
    this.isTrainerMode = false,
    this.targetMemberId,
    this.targetMemberName,
  });
}

class _PersonalBestInfo {
  final String title;
  final String exerciseTitle;
  final String description;

  const _PersonalBestInfo({
    required this.title,
    required this.exerciseTitle,
    required this.description,
  });
}

class WorkoutCompletedScreen extends StatefulWidget {
  final List<WorkoutExercise> exercises;
  final String? workoutTitle;
  final int? caloriesBurnt;
  final int? durationMinutes;
  final int? totalSets;
  final int? totalReps;
  final String? formattedDuration;
  final double? totalVolumeKg;
  final Map<String, ({double weight, int reps, int sets})>?
      loggedExerciseSummaries;
  final Map<String, List<({double weight, int reps})>>? loggedSetLists;
  final bool isTrainerMode;
  final int? targetMemberId;
  final String? targetMemberName;

  const WorkoutCompletedScreen({
    super.key,
    required this.exercises,
    this.workoutTitle,
    this.caloriesBurnt,
    this.durationMinutes,
    this.totalSets,
    this.totalReps,
    this.formattedDuration,
    this.totalVolumeKg,
    this.loggedExerciseSummaries,
    this.loggedSetLists,
    this.isTrainerMode = false,
    this.targetMemberId,
    this.targetMemberName,
  });

  @override
  State<WorkoutCompletedScreen> createState() => _WorkoutCompletedScreenState();
}

class _WorkoutCompletedScreenState extends State<WorkoutCompletedScreen> {
  bool _recordedSessionStats = false;

  @override
  void initState() {
    super.initState();
    if (widget.loggedExerciseSummaries != null &&
        widget.loggedExerciseSummaries!.isNotEmpty) {
      _recordLoggedSummaries();
    }
  }

  Future<void> _recordLoggedSummaries() async {
    if (_recordedSessionStats) return;
    _recordedSessionStats = true;
    final resolvedExercises = widget.exercises.isNotEmpty
        ? widget.exercises
        : WorkoutDummyData.chestWorkout;
    for (final ex in resolvedExercises) {
      final logged = widget.loggedExerciseSummaries?[ex.title];
      final setPairs = widget.loggedSetLists?[ex.title] ?? const [];
      if (logged != null && (logged.weight > 0 || logged.reps > 0)) {
        await ProgressiveOverloadService.recordCompletedSession(
          ex.title,
          weight: logged.weight,
          reps: logged.reps,
          sets: logged.sets,
          setLogs: setPairs,
        );
      } else {
        final weightNum =
            double.tryParse(ex.recommendedWeight.replaceAll(RegExp(r'[^0-9.]'), '')) ??
                20.0;
        final prog = ProgressiveOverloadService.getProgression(ex.title);
        final reps = prog.currentReps > 0
            ? prog.currentReps
            : (RegExp(r'\d+').firstMatch(ex.reps) != null
                ? int.parse(RegExp(r'\d+').firstMatch(ex.reps)!.group(0)!)
                : 10);
        final weight = prog.currentWeight > 0 ? prog.currentWeight : weightNum;
        await ProgressiveOverloadService.recordCompletedSession(
          ex.title,
          weight: weight,
          reps: reps,
        );
      }
    }
  }

  int _calculateExerciseSets(WorkoutExercise ex) {
    if (ex.sets.contains('/')) {
      final afterSlash = ex.sets.split('/').last.trim();
      final match = RegExp(r'\d+').firstMatch(afterSlash);
      if (match != null) return int.parse(match.group(0)!);
    }
    final match = RegExp(r'\d+').firstMatch(ex.sets);
    if (match != null) return int.parse(match.group(0)!);
    return 3;
  }

  int _calculateTotalSets(List<WorkoutExercise> exercises) {
    int total = 0;
    for (final ex in exercises) {
      total += _calculateExerciseSets(ex);
    }
    return total > 0 ? total : (exercises.length * 3);
  }

  Widget _savedMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  int _calculateTotalReps(List<WorkoutExercise> exercises) {
    int total = 0;
    for (final ex in exercises) {
      final sets = _calculateExerciseSets(ex);
      final prog = ProgressiveOverloadService.getProgression(ex.title);
      final reps = prog.currentReps > 0
          ? prog.currentReps
          : (RegExp(r'\d+').firstMatch(ex.reps) != null
              ? int.parse(RegExp(r'\d+').firstMatch(ex.reps)!.group(0)!)
              : 12);
      total += sets * reps;
    }
    return total > 0 ? total : (exercises.length * 36);
  }

  _PersonalBestInfo _resolvePersonalBest(List<WorkoutExercise> exercises) {
    if (exercises.isEmpty) {
      return const _PersonalBestInfo(
        title: "Workout Target Reached 🎯",
        exerciseTitle: "Workout",
        description: "Great consistency! Keep pushing your limits.",
      );
    }

    WorkoutExercise? bestExercise;
    ExerciseProgression? bestProgression;
    double bestDelta = -999.0;

    for (final ex in exercises) {
      final prog = ProgressiveOverloadService.getProgression(ex.title);
      if (prog.hasProgression && prog.weightDelta > bestDelta) {
        bestDelta = prog.weightDelta;
        bestExercise = ex;
        bestProgression = prog;
      }
    }

    bestExercise ??= exercises.first;
    bestProgression ??=
        ProgressiveOverloadService.getProgression(bestExercise.title);

    final loggedBest = widget.loggedExerciseSummaries?[bestExercise.title];
    final w = loggedBest != null && loggedBest.weight > 0
        ? loggedBest.weight
        : bestProgression.highestWeight;
    final r = loggedBest != null && loggedBest.reps > 0
        ? loggedBest.reps
        : bestProgression.highestReps;
    final wStr = w % 1 == 0 ? w.toStringAsFixed(0) : w.toStringAsFixed(1);
    final delta = bestProgression.weightDelta;

    if (bestProgression.hasProgression && delta > 0) {
      final deltaStr =
          delta % 1 == 0 ? delta.toStringAsFixed(0) : delta.toStringAsFixed(1);
      return _PersonalBestInfo(
        title: "New Personal Best 🚀",
        exerciseTitle: bestExercise.title,
        description:
            "${bestExercise.title} · $wStr kg × $r reps (+$deltaStr kg ↗)",
      );
    } else {
      return _PersonalBestInfo(
        title: "Peak Lift Logged 🎯",
        exerciseTitle: bestExercise.title,
        description:
            "${bestExercise.title} · $wStr kg × $r reps (Target Met)",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedExercises = widget.exercises.isNotEmpty
        ? widget.exercises
        : WorkoutDummyData.chestWorkout;

    final resolvedTitle = (widget.workoutTitle != null &&
            widget.workoutTitle!.trim().isNotEmpty)
        ? widget.workoutTitle!
        : (resolvedExercises.isNotEmpty
            ? "${resolvedExercises.first.category} Workout"
            : "Workout Session");

    final resolvedCalories = widget.caloriesBurnt ??
        (resolvedExercises.length * 65);

    final resolvedDuration = widget.durationMinutes ??
        (resolvedExercises.length * 7);

    final displayExercises = resolvedExercises.map((ex) {
      final logged = widget.loggedExerciseSummaries?[ex.title];
      if (logged == null) return ex;
      final wStr = logged.weight % 1 == 0
          ? logged.weight.toInt().toString()
          : logged.weight.toStringAsFixed(1);
      return ex.copyWith(
        sets: 'Set 1/${logged.sets}',
        reps: '${logged.reps} Reps',
        recommendedWeight:
            logged.weight > 0 ? '$wStr kg Recommended' : 'Bodyweight',
      );
    }).toList();

    final totalExercisesCount = resolvedExercises.length;
    final totalSetsCount =
        widget.totalSets ?? _calculateTotalSets(resolvedExercises);
    final totalRepsCount =
        widget.totalReps ?? _calculateTotalReps(resolvedExercises);
    final prInfo = _resolvePersonalBest(resolvedExercises);

    return Scaffold(
      body: Stack(
        children: [
            SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 327,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      image: DecorationImage(
                        image: AssetImage(
                          "assets/images/workout/workout_detail_screen_banner.png",
                        ),
                        fit: BoxFit.contain,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black],
                              stops: [0.0, 0.9123],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                            horizontal: AppSpacing.xxl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.purpleBright,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm),
                                ),
                                child: Text(
                                  resolvedTitle.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "Nice, you’ve completed your workout",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: "ClashDisplay",
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Unit 45 Workout Saved Summary Card (Duration · Volume · Sets)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl,
                      0,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Workout saved',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            resolvedTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _savedMetric('Sets', '$totalSetsCount'),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                      horizontal: AppSpacing.xl,
                    ),
                    child: Column(
                      spacing: 24,
                      children: [
                        Column(
                          spacing: 12,
                          children: [
                            Row(
                              spacing: 12,
                              children: [
                                Expanded(
                                  child: InbodyCard(
                                    title: "Calories burnt",
                                    iconWidget: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedFire,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value: "$resolvedCalories",
                                    unit: "kcal",
                                  ),
                                ),
                                Expanded(
                                  child: InbodyCard(
                                    title: "Exercise",
                                    iconWidget: const HugeIcon(
                                      icon: HugeIcons
                                          .strokeRoundedBodyPartMuscle,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value: "$totalExercisesCount/",
                                    unit: "$totalExercisesCount",
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              spacing: 12,
                              children: [
                                Expanded(
                                  child: InbodyCard(
                                    title: "sets",
                                    iconWidget: const HugeIcon(
                                      icon: HugeIcons
                                          .strokeRoundedArrowReloadHorizontal,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value: "$totalSetsCount/",
                                    unit: "$totalSetsCount",
                                  ),
                                ),
                                Expanded(
                                  child: InbodyCard(
                                    title: "Total Reps",
                                    iconWidget: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedDumbbell01,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value: "$totalRepsCount",
                                    unit: "reps",
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              spacing: 12,
                              children: [
                                Expanded(
                                  child: InbodyCard(
                                    title: "Duration",
                                    iconWidget: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedClock01,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value: widget.formattedDuration ??
                                        "$resolvedDuration",
                                    unit: widget.formattedDuration != null
                                        ? ""
                                        : "min",
                                  ),
                                ),
                                Expanded(
                                  child: InbodyCard(
                                    title: "Volume",
                                    iconWidget: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedWeightScale,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value:
                                        "${(widget.totalVolumeKg ?? (totalSetsCount * totalRepsCount * 20)).round()}",
                                    unit: "kg",
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        WorkoutAchievementTile(
                          icon: const Icon(
                            Icons.emoji_events,
                            size: 22,
                            color: AppColors.white,
                          ),
                          title: prInfo.title,
                          description: prInfo.description,
                          onTap: () => ExerciseProgressionModal.show(
                            context,
                            prInfo.exerciseTitle,
                          ),
                        ),
                        WorkoutListSection(
                          exercises: displayExercises,
                          title: "EXERCISES COMPLETED",
                          preferExerciseTargets: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          Positioned(
            left: 30,
            right: 30,
            bottom: 30,
            child: SafeArea(
              top: false,
              child: ProActionButton(
                text: widget.isTrainerMode
                    ? 'Log for ${widget.targetMemberName ?? 'Client'}'
                    : 'Log Progress',
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.lg,
                ),
                fontSize: 16,
                radius: AppRadii.lg,
                onTap: () async {
                  final effectiveMemberId =
                      widget.isTrainerMode && widget.targetMemberId != null
                          ? widget.targetMemberId!
                          : (CoachStudioService.resolveClientMember()?.id ?? 0);
                  final isCurrentClient = !widget.isTrainerMode ||
                      effectiveMemberId == 0 ||
                      CoachStudioService.resolveClientMember()?.id ==
                          effectiveMemberId;

                  // Fire local + cloud persistence without blocking UI on a loading overlay
                  if (isCurrentClient) {
                    unawaited(WorkoutService.saveWorkoutLog(
                      title: resolvedTitle,
                      caloriesBurnt: resolvedCalories,
                      durationMinutes: resolvedDuration,
                      exercisesCompleted: totalExercisesCount,
                      personalRecord: prInfo.description,
                    ));
                  }

                  unawaited(CoachStudioService.completeWorkoutFromClient(
                    memberId: effectiveMemberId,
                    workoutTitle: resolvedTitle,
                    calories: resolvedCalories,
                    durationMinutes: resolvedDuration,
                    exercisesCount: totalExercisesCount,
                    loggedExerciseSummaries: widget.loggedExerciseSummaries,
                    loggedSetLists: widget.loggedSetLists,
                    loggedByCoachName: widget.isTrainerMode ? 'Coach' : null,
                  ));

                  if (isCurrentClient) {
                    unawaited(WearablesService.exportWorkoutToGoogleFit(
                      title: resolvedTitle,
                      calories: resolvedCalories,
                      durationMinutes: resolvedDuration,
                    ));

                    unawaited(_recordLoggedSummaries());
                  }

                  final targetContext =
                      AppRoutes.rootNavigatorKey.currentContext ?? context;

                  // Register first workout milestone
                  if (isCurrentClient) {
                    AchievementNotificationService.notifyFirstWorkout(
                      targetContext,
                    );
                  }

                  final memberLabel = widget.targetMemberName ?? 'Client';
                  await AchievementCelebrationModal.show(
                    context: targetContext,
                    title: "Workout Logged!",
                    subtitle: widget.isTrainerMode
                        ? "$resolvedTitle logged for $memberLabel · $totalSetsCount sets ($totalRepsCount reps) synced and marked completed."
                        : "$resolvedTitle finished · $resolvedCalories kcal burned, $totalSetsCount sets ($totalRepsCount reps) saved to your timeline.",
                    xpReward: 250,
                    icon: Icons.fitness_center_rounded,
                    accentColor: const Color(0xFF7C3AED),
                    tag: "WORKOUT COMPLETED",
                    buttonText: "Awesome!",
                    onClose: () {
                      if (targetContext.mounted) {
                        if (widget.isTrainerMode) {
                          targetContext.go(AppRoutes.coachStudio);
                        } else {
                          targetContext.go(AppRoutes.home, extra: 2);
                        }
                      }
                    },
                  );
                  if (mounted) {
                    if (widget.isTrainerMode) {
                      context.go(AppRoutes.coachStudio);
                    } else {
                      context.go(AppRoutes.home, extra: 2);
                    }
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
