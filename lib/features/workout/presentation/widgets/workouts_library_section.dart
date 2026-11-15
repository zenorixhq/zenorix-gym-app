import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_library_card.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class WorkoutsLibrarySection extends StatelessWidget {
  const WorkoutsLibrarySection({super.key});

  @override
  Widget build(BuildContext context) {
    final programs = WorkoutLibraryService.programs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('WORKOUT LIBRARY', style: AppTypography.sectionLabel),
            GestureDetector(
              onTap: () => context.push(AppRoutes.workoutLibrary),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(
                        color: AppColors.purpleBright,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 11,
                      color: AppColors.purpleBright,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        SizedBox(
          height: 295,
          child: ListView.separated(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final program = programs[index];
              return WorkoutLibraryCard(
                program: program,
                onTap: () {
                  context.push(AppRoutes.workoutDetails, extra: program);
                },
              );
            },
            separatorBuilder: (_, _) {
              return const SizedBox(width: 16);
            },
            itemCount: programs.length,
          ),
        ),
      ],
    );
  }
}
