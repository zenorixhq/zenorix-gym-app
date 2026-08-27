import 'package:fitnessapp/features/workout/presentation/screens/workout_details_screen.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_library_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class WorkoutsLibrarySection extends StatelessWidget {
  const WorkoutsLibrarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('WORKOUT LIBRARY', style: AppTypography.sectionLabel),
        const SizedBox(height: AppSpacing.md),

        SizedBox(
          height: 295,
          child: ListView.separated(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              return WorkoutLibraryCard(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WorkoutDetailsScreen(),
                    ),
                  );
                },
              );
            },
            separatorBuilder: (_, _) {
              return const SizedBox(width: 16);
            },
            itemCount: 5,
          ),
        ),
      ],
    );
  }
}
