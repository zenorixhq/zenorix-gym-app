import 'dart:ui';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TodaysWorkoutSection extends StatelessWidget {
  const TodaysWorkoutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xl),

            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0x4DFFFFFF),
                Color(0xCCF8FAFF),
                Color(0xE6F5F8FF),
                Color(0x33FFFFFF),
              ],
              stops: const [0.11, 0.32, 0.49, 0.76],
            ),

            border: Border.all(width: 0.5, color: Colors.white24),
          ),

          child: Stack(
            children: [
              Positioned.fill(
                child: SvgPicture.asset(
                  'assets/images/line.svg',
                  fit: BoxFit.cover,
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.md,
                  // right: 12,
                  bottom: AppSpacing.md,
                ),

                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpacing.md),

                          Text(
                            "today's workout plan".toUpperCase(),
                            style: AppTypography.labelSmall,
                          ),

                          const SizedBox(height: AppSpacing.smd),

                          Text(
                            'Start your Upper Body Workout',
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.pinkDark,
                            ),
                          ),

                          const SizedBox(height: AppSpacing.md),

                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const WorkoutDetailsScreen(),
                                ),
                              );
                            },

                            icon: const Icon(
                              Icons.play_circle_fill_outlined,
                              size: 18,
                            ),

                            label: const Text(
                              'Begin Workout',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                              ),
                            ),

                            style: ElevatedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              backgroundColor: AppColors.pinkDark,

                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: 10,
                              ),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),

                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // const SizedBox(width: 16),
                    Image.asset(
                      'assets/images/dumbell.png',
                      height: 140,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
