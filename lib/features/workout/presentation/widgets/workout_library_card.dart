import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutLibraryCard extends StatelessWidget {
  final WorkoutProgram? program;
  final VoidCallback? onTap;

  const WorkoutLibraryCard({
    super.key,
    this.program,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = program ?? WorkoutLibraryService.defaultWorkout;

    return ValueListenableBuilder<Set<String>>(
      valueListenable: WorkoutLibraryService.bookmarkedIdsNotifier,
      builder: (context, bookmarked, _) {
        final isBookmarked = bookmarked.contains(p.id);

        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 308,
            height: 295,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.xl),
            ),
            child: Stack(
              children: [
                // Background image
                Positioned.fill(
                  child: Image.asset(
                    p.imageBanner,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.asset(
                      'assets/images/workout/workout_library_card_image.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // Bottom gradient
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                          Colors.black,
                        ],
                        stops: const [0.2, 0.75, 1.0],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.purpleBright,
                              borderRadius: BorderRadius.circular(AppRadii.sm),
                            ),
                            child: Text(
                              p.category,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              WorkoutLibraryService.toggleBookmark(p.id);
                            },
                            child: Container(
                              width: AppSpacing.xxxl,
                              height: AppSpacing.xxxl,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0x52FFFFFF),
                                border: isBookmarked
                                    ? Border.all(
                                        color: AppColors.purpleBright,
                                        width: 1.5,
                                      )
                                    : null,
                              ),
                              child: Center(
                                child: HugeIcon(
                                  icon: isBookmarked
                                      ? HugeIcons.strokeRoundedBookmark02
                                      : HugeIcons.strokeRoundedBookmark01,
                                  size: 20,
                                  color: isBookmarked
                                      ? AppColors.purpleBright
                                      : AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        p.title,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: "ClashDisplay",
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: _WorkoutStat(
                              icon: "assets/icons/squat.svg",
                              value: "${p.exercises.length}",
                              label: "Workouts",
                            ),
                          ),
                          Expanded(
                            child: _WorkoutStat(
                              icon: "assets/icons/clock.svg",
                              value: "${p.durationMinutes}",
                              label: "min",
                            ),
                          ),
                          Expanded(
                            child: _WorkoutStat(
                              icon: "assets/icons/fire.svg",
                              value: "${p.estimatedCalories}",
                              label: "Kcal",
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
        );
      },
    );
  }
}

class _WorkoutStat extends StatelessWidget {
  const _WorkoutStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(icon, width: 16, height: 16),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                fontFamily: "ClashDisplay",
              ),
            ),
          ],
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w400,
            fontSize: 14,
            fontFamily: "ClashDisplay",
          ),
        ),
      ],
    );
  }
}
