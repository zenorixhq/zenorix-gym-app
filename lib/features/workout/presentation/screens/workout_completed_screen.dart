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
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutCompletedArgs {
  final List<WorkoutExercise> exercises;
  final String? workoutTitle;
  final int? caloriesBurnt;
  final int? durationMinutes;

  const WorkoutCompletedArgs({
    required this.exercises,
    this.workoutTitle,
    this.caloriesBurnt,
    this.durationMinutes,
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

  const WorkoutCompletedScreen({
    super.key,
    required this.exercises,
    this.workoutTitle,
    this.caloriesBurnt,
    this.durationMinutes,
  });

  @override
  State<WorkoutCompletedScreen> createState() => _WorkoutCompletedScreenState();
}

class _WorkoutCompletedScreenState extends State<WorkoutCompletedScreen> {
  bool _isSaving = false;

  int _calculateTotalSets(List<WorkoutExercise> exercises) {
    int total = 0;
    for (final ex in exercises) {
      if (ex.sets.contains('/')) {
        final afterSlash = ex.sets.split('/').last.trim();
        final match = RegExp(r'\d+').firstMatch(afterSlash);
        total += match != null ? int.parse(match.group(0)!) : 3;
      } else {
        final match = RegExp(r'\d+').firstMatch(ex.sets);
        total += match != null ? int.parse(match.group(0)!) : 3;
      }
    }
    return total > 0 ? total : (exercises.length * 3);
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
      if (prog.weightDelta > bestDelta) {
        bestDelta = prog.weightDelta;
        bestExercise = ex;
        bestProgression = prog;
      }
    }

    bestExercise ??= exercises.first;
    bestProgression ??=
        ProgressiveOverloadService.getProgression(bestExercise.title);

    final w = bestProgression.currentWeight;
    final wStr = w % 1 == 0 ? w.toStringAsFixed(0) : w.toStringAsFixed(1);
    final delta = bestProgression.weightDelta;

    if (delta > 0) {
      final deltaStr =
          delta % 1 == 0 ? delta.toStringAsFixed(0) : delta.toStringAsFixed(1);
      return _PersonalBestInfo(
        title: "New Personal Best 🚀",
        exerciseTitle: bestExercise.title,
        description:
            "${bestExercise.title} · $wStr kg × ${bestProgression.currentReps} reps (+$deltaStr kg ↗)",
      );
    } else {
      return _PersonalBestInfo(
        title: "Peak Lift Logged 🎯",
        exerciseTitle: bestExercise.title,
        description:
            "${bestExercise.title} · $wStr kg × ${bestProgression.currentReps} reps (Target Met)",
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

    final totalExercisesCount = resolvedExercises.length;
    final totalSetsCount = _calculateTotalSets(resolvedExercises);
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
                                    title: "Duration",
                                    iconWidget: const HugeIcon(
                                      icon: HugeIcons.strokeRoundedClock01,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value: "$resolvedDuration",
                                    unit: "min",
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
                          exercises: resolvedExercises,
                          title: "EXERCISES COMPLETED",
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
                text: _isSaving ? 'Saving to Cloud...' : 'Log Progress',
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.lg,
                ),
                fontSize: 16,
                radius: AppRadii.lg,
                onTap: _isSaving
                    ? () {}
                    : () async {
                        setState(() => _isSaving = true);

                        // Save exact workout log to local storage + Supabase cloud
                        final success = await WorkoutService.saveWorkoutLog(
                          title: resolvedTitle,
                          caloriesBurnt: resolvedCalories,
                          durationMinutes: resolvedDuration,
                          exercisesCompleted: totalExercisesCount,
                          personalRecord: prInfo.description,
                        );

                        if (!mounted) return;
                        setState(() => _isSaving = false);

                        if (success) {
                          final targetContext =
                              AppRoutes.rootNavigatorKey.currentContext ??
                                  context;

                          // Register first workout milestone
                          AchievementNotificationService.notifyFirstWorkout(
                            targetContext,
                          );

                          await AchievementCelebrationModal.show(
                            context: targetContext,
                            title: "Workout Logged!",
                            subtitle:
                                "$resolvedTitle finished · $resolvedCalories kcal burned and $totalExercisesCount exercises saved to your timeline.",
                            xpReward: 250,
                            icon: Icons.fitness_center_rounded,
                            accentColor: const Color(0xFF7C3AED),
                            tag: "WORKOUT COMPLETED",
                            buttonText: "Awesome!",
                            onClose: () {
                              if (targetContext.mounted) {
                                targetContext.go(AppRoutes.home, extra: 2);
                              }
                            },
                          );
                          if (mounted) {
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
