import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutLibraryCard extends StatelessWidget {
  final VoidCallback? onTap;
  const WorkoutLibraryCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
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
                'assets/images/workout/workout_library_card_image.png',
                fit: BoxFit.cover,
              ),
            ),

            // Bottom gradient
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.purpleBright,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: const Text(
                          "Upper Body",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      Container(
                        width: AppSpacing.xxxl,
                        height: AppSpacing.xxxl,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0x52FFFFFF),
                        ),
                        child: Center(
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedBookmark01,
                            size: 20,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  const Text(
                    "Chest & Shoulders Workout",
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: "ClashDisplay",
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    children: [
                      Expanded(
                        child: _WorkoutStat(
                          icon: "assets/icons/squat.svg",
                          value: "14",
                          label: "Workouts",
                        ),
                      ),
                      Expanded(
                        child: _WorkoutStat(
                          icon: "assets/icons/clock.svg",
                          value: "45",
                          label: "min",
                        ),
                      ),
                      Expanded(
                        child: _WorkoutStat(
                          icon: "assets/icons/fire.svg",
                          value: "235",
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
            SvgPicture.asset(icon,width: 16,height: 16,),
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
