import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/badges/presentation/widgets/achievement_celebration_modal.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_progression_modal.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_achievement_tile.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/shared/widgets/inbody_card.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutCompletedScreen extends StatefulWidget {
  final List<WorkoutExercise> exercises;

  const WorkoutCompletedScreen({super.key, required this.exercises});

  @override
  State<WorkoutCompletedScreen> createState() => _WorkoutCompletedScreenState();
}

class _WorkoutCompletedScreenState extends State<WorkoutCompletedScreen> {
  bool _isSaving = false;
  @override
  Widget build(BuildContext context) {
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
                        // alignment: ,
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
                            children: [
                              Spacer(),
                              Text(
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
                                    value: "286",
                                    unit: "kcal",
                                  ),
                                ),
                                Expanded(
                                  child: InbodyCard(
                                    title: "Exercise",
                                    //Todo:icon fix
                                    iconWidget: const HugeIcon(
                                      icon:
                                          HugeIcons.strokeRoundedBodyPartMuscle,
                                      size: 14,
                                      color: AppColors.textMuted,
                                      strokeWidth: 1.5,
                                    ),
                                    value: "5/",
                                    unit: "5",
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
                                    value: "15/",
                                    unit: "15",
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
                                    value: "42",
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
                          title: "New Personal Best 🚀",
                          description: "Bench Press · 45 kg × 15 reps (+2.5 kg ↗)",
                          onTap: () => ExerciseProgressionModal.show(
                            context,
                            "Bench Press",
                          ),
                        ),
                        WorkoutListSection(
                          exercises: WorkoutDummyData.chestWorkout,
                          title: "Workouts you completed",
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

                        // Save real workout log to local storage + Supabase cloud
                        final success = await WorkoutService.saveWorkoutLog(
                          title: "Chest Workout",
                          caloriesBurnt: 420,
                          durationMinutes: 42,
                          exercisesCompleted: widget.exercises.length,
                          personalRecord: "Bench Press · 45 kg x 15 reps",
                        );

                        if (!mounted) return;
                        setState(() => _isSaving = false);

                        if (success) {
                          final targetContext =
                              AppRoutes.rootNavigatorKey.currentContext ?? context;

                          // Register first workout milestone
                          AchievementNotificationService.notifyFirstWorkout(
                            targetContext,
                          );

                          await AchievementCelebrationModal.show(
                            context: targetContext,
                            title: "Workout Logged!",
                            subtitle:
                                "Chest Workout finished · 420 kcal burned and personal best saved to your timeline.",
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
