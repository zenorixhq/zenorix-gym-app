import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TodaysWorkoutSection extends StatelessWidget {
  const TodaysWorkoutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        CoachStudioService.membersNotifier,
        CoachStudioService.completedMembersTodayNotifier,
        WorkoutService.isTodayWorkoutCompletedNotifier,
      ]),
      builder: (context, _) {
        final client = CoachStudioService.resolveClientMember();
        final customPlan = client?.customPlan;
        final assignedProgId = client?.assignedProgramId;
        final hasAssignedProg = assignedProgId != null && assignedProgId.isNotEmpty;

        final assignedProgram = (customPlan != null
            ? WorkoutLibraryService.programFromCoachPlan(customPlan)
            : (hasAssignedProg
                ? WorkoutLibraryService.getProgramById(assignedProgId)
                : null));

        final hasPlan = assignedProgram != null;
        final planTitle = assignedProgram?.title ?? 'Your Training';
        final isCompleted = client != null &&
            (WorkoutService.isTodayWorkoutCompleted ||
                CoachStudioService.isMemberWorkoutCompletedToday(client.id));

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
                                if (isCompleted) ...[
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 15,
                                    color: Color(0xFF10B981),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    "TODAY'S WORKOUT COMPLETED",
                                    style: AppTypography.labelSmall.copyWith(
                                      color: const Color(0xFF10B981),
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    "TODAY'S WORKOUT PLAN",
                                    style: AppTypography.labelSmall.copyWith(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppSpacing.smd),
                            Text(
                              !hasPlan
                                  ? 'No coach plan assigned yet'
                                  : (isCompleted
                                      ? '$planTitle Completed!'
                                      : 'Start your $planTitle'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleSmall.copyWith(
                                color: isCompleted
                                    ? const Color(0xFF0F766E)
                                    : AppColors.pinkDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (!hasPlan) ...[
                              const SizedBox(height: 3),
                              Text(
                                'Pick a workout from the library or start a quick session.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.black54,
                                  fontSize: 11,
                                ),
                              ),
                            ] else if (isCompleted) ...[
                              const SizedBox(height: 3),
                              Text(
                                'Great job! Progress logged & synced with Coach.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.black54,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () {
                                    if (!hasPlan) {
                                      context.push(AppRoutes.workoutLibrary);
                                    } else {
                                      context.push(
                                        AppRoutes.workoutDetails,
                                        extra: assignedProgram,
                                      );
                                    }
                                  },
                                  icon: Icon(
                                    !hasPlan
                                        ? Icons.explore_rounded
                                        : (isCompleted
                                            ? Icons.check_rounded
                                            : Icons.play_circle_fill_outlined),
                                    size: 18,
                                  ),
                                  label: Text(
                                    !hasPlan
                                        ? 'Browse Workouts'
                                        : (isCompleted
                                            ? 'View Logged Workout'
                                            : 'Begin Workout'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'ClashDisplay',
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: AppColors.white,
                                    backgroundColor: isCompleted
                                        ? const Color(0xFF059669)
                                        : AppColors.pinkDark,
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
                                if (isCompleted) ...[
                                  const SizedBox(width: 8),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      CoachStudioService.clearMemberWorkoutCompletedToday(client.id);
                                    },
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 14,
                                      color: Color(0xFF0F766E),
                                    ),
                                    label: const Text(
                                      'Restart',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'ClashDisplay',
                                        color: Color(0xFF0F766E),
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFF10B981)),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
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
