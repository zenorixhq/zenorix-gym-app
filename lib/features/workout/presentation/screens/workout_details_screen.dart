import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  final WorkoutProgram? program;

  const WorkoutDetailsScreen({super.key, this.program});

  @override
  Widget build(BuildContext context) {
    final activeProgram = program ?? WorkoutLibraryService.defaultWorkout;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.white,
            size: 24,
          ),
        ),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: WorkoutLibraryService.bookmarkedIdsNotifier,
            builder: (context, bookmarked, _) {
              final isBookmarked = bookmarked.contains(activeProgram.id);
              return IconButton(
                onPressed: () {
                  WorkoutLibraryService.toggleBookmark(activeProgram.id);
                },
                icon: HugeIcon(
                  icon: isBookmarked
                      ? HugeIcons.strokeRoundedBookmark02
                      : HugeIcons.strokeRoundedBookmark01,
                  size: 22,
                  color: isBookmarked ? AppColors.purpleBright : Colors.white,
                ),
                tooltip: isBookmarked ? 'Bookmarked' : 'Bookmark routine',
              );
            },
          ),
          const SizedBox(width: 8),
        ],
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
                    decoration: BoxDecoration(
                      color: Colors.black,
                      image: DecorationImage(
                        image: AssetImage(activeProgram.imageBanner),
                        fit: BoxFit.cover,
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
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.purpleBright,
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.sm),
                                    ),
                                    child: Text(
                                      activeProgram.category,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.sm),
                                      border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.15)),
                                    ),
                                    child: Text(
                                      activeProgram.difficulty,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                activeProgram.title,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/squat.svg",
                                      value:
                                          '${activeProgram.exercises.length}',
                                      label: 'Exercises',
                                    ),
                                  ),
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/clock.svg",
                                      value: '${activeProgram.durationMinutes}',
                                      label: 'min',
                                    ),
                                  ),
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/fire.svg",
                                      value:
                                          '${activeProgram.estimatedCalories}',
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

                  // Routine Description / Focus
                  if (activeProgram.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: const Color(0xFF191823),
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedTarget02,
                              color: AppColors.purpleBright,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                activeProgram.description,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: WorkoutListSection(
                      exercises: activeProgram.exercises,
                      title: "WORKOUT FLOW",
                    ),
                  ),
                  const SizedBox(height: 90),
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
                text: 'Start Workout',
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.lg,
                ),
                fontSize: 16,
                radius: AppRadii.lg,
                onTap: () {
                  context.push(
                    AppRoutes.workoutSession,
                    extra: activeProgram,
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
  final String icon;
  final String value;
  final String label;

  const _WorkoutStat({
    required this.icon,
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
            SvgPicture.asset(icon, width: 16, height: 16),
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
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'ClashDisplay',
          ),
        ),
      ],
    );
  }
}
