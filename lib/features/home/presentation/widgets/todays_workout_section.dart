import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TodaysWorkoutSection extends StatelessWidget {
  const TodaysWorkoutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CoachMember>>(
      valueListenable: CoachStudioService.membersNotifier,
      builder: (context, members, _) {
        final client = members.isNotEmpty
            ? members.firstWhere((m) => m.id == 0, orElse: () => members.first)
            : null;
        final customPlan = client?.customPlan;
        final hasCoachPlan = customPlan != null;
        final planTitle = customPlan?.title ?? 'Upper Body Workout';

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0x4DFFFFFF),
                  Color(0xCCF8FAFF),
                  Color(0xE6F5F8FF),
                  Color(0x33FFFFFF),
                ],
                stops: [0.11, 0.32, 0.49, 0.76],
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
                    bottom: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Text(
                                  hasCoachPlan
                                      ? "COACH ASSIGNED PLAN"
                                      : "TODAY'S WORKOUT PLAN",
                                  style: AppTypography.labelSmall.copyWith(
                                    color: hasCoachPlan
                                        ? const Color(0xFF7C3AED)
                                        : null,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.smd),
                            Text(
                              'Start your $planTitle',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleSmall.copyWith(
                                color: AppColors.pinkDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ElevatedButton.icon(
                              onPressed: () {
                                final program = (client?.assignedProgramId !=
                                            null &&
                                        client!.assignedProgramId!.isNotEmpty)
                                    ? WorkoutLibraryService.getProgramById(
                                        client.assignedProgramId!)
                                    : (customPlan != null
                                        ? WorkoutLibraryService
                                            .programFromCoachPlan(customPlan)
                                        : WorkoutLibraryService.defaultWorkout);
                                context.push(
                                  AppRoutes.workoutDetails,
                                  extra: program,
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
        );
      },
    );
  }
}
