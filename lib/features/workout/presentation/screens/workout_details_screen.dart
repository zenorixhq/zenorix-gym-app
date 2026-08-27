import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_session_screen.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  const WorkoutDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedArrowLeft01,
            color: AppColors.white,
            size: 24,
          ),
        ),
      ),

      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 426,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      image: DecorationImage(
                        image: AssetImage(
                          'assets/images/workout/workout_detail_screen_banner.png',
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

                              const Text(
                                'Chest Workout',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),

                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: const [
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: HugeIcons.strokeRoundedDumbbell01,
                                      color: AppColors.pinkDark,
                                      value: '14',
                                      label: 'Workouts',
                                    ),
                                  ),
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: HugeIcons.strokeRoundedClock01,
                                      color: AppColors.white,
                                      value: '50',
                                      label: 'min',
                                    ),
                                  ),
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: HugeIcons.strokeRoundedFire,
                                      color: Color(0xFFF97316),
                                      value: '241',
                                      label: 'kcal',
                                    ),
                                  ),
                                ],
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
                    child: const WorkoutListSection(
                      exercises: WorkoutDummyData.chestWorkout,
                      title: "WORKOUT FLOW",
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
                text: 'Start Workout',
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.lg,
                ),
                fontSize: 16,
                radius: AppRadii.lg,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WorkoutSessionScreen(),
                    ),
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

class _WorkoutStat extends StatelessWidget {
  final dynamic icon;
  final Color color;
  final String value;
  final String label;

  const _WorkoutStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HugeIcon(icon: icon, color: color, size: 24),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.surfaceLight,
                fontWeight: FontWeight.w600,
                fontSize: 18,
                fontFamily: 'ClashDisplay',
              ),
            ),
          ],
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'ClashDisplay',
          ),
        ),
      ],
    );
  }
}
