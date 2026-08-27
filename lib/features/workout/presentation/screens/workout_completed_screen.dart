import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/progress_logged_toast.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_achievement_tile.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/shared/layout/main_screen.dart';
import 'package:fitnessapp/shared/widgets/inbody_card.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutCompletedScreen extends StatelessWidget {
  final List<WorkoutExercise> exercises;

  const WorkoutCompletedScreen({super.key, required this.exercises});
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
                      horizontal: AppSpacing.xxl,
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
                          icon: const HugeIcon(
                            icon: HugeIcons.strokeRoundedChampion,
                            size: 22,
                            color: AppColors.white,
                            strokeWidth: 1.5,
                          ),
                          title: "New Personal Best",
                          description: "Bench Press · 45 kg x 15 reps",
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
            left: AppSpacing.xxl,
            right: AppSpacing.xxl,
            bottom: AppSpacing.xxl,
            child: SafeArea(
              top: false,
              child: ProActionButton(
                text: 'Log Progress',
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.lg,
                ),
                fontSize: 16,
                radius: AppRadii.lg,
                onTap: () async {
                  await ProgressLoggedToast.show(context: context);
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainScreen(initialIndex: 2),
                    ),
                    (route) => false,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
