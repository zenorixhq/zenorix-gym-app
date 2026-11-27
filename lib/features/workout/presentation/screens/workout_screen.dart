import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/recent_workouts_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/rest_day_recovery_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_report_section.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workouts_library_section.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:fitnessapp/shared/widgets/icon_text_badge.dart';
import 'package:fitnessapp/shared/widgets/weekly_calendar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  static String _formatStartButton(String title) {
    final clean = title.trim();
    final words = clean.split(' ');
    if (words.length >= 3 && (words[1] == '&' || words[1].toLowerCase() == 'and')) {
      return 'Start ${words[0]} ${words[1]} ${words[2]}';
    }
    return 'Start ${words.take(2).join(' ')}';
  }

  @override
  Widget build(BuildContext context) {
    final currentMonth = _months[DateTime.now().month - 1];

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            CoachStudioService.membersNotifier,
            CoachStudioService.completedMembersTodayNotifier,
            WorkoutService.isTodayWorkoutCompletedNotifier,
          ]),
          builder: (context, _) {
            final members = CoachStudioService.membersNotifier.value;
            final client = members.isNotEmpty
                ? members.firstWhere((m) => m.id == 0,
                    orElse: () => members.first)
                : null;
            final customPlan = client?.customPlan;
            final assignedProgId = client?.assignedProgramId;
            final hasAssignedProg = assignedProgId != null && assignedProgId.isNotEmpty;
            final activeCoachPlan = customPlan ??
                (hasAssignedProg
                    ? CoachStudioService.coachPlanFromProgram(
                        WorkoutLibraryService.getProgramById(assignedProgId))
                    : null);
            final upcomingList = client?.upcomingWorkouts ?? [];

            final upcomingExercises = upcomingList.isNotEmpty
                ? upcomingList.map((w) {
                    final match = WorkoutLibraryService.allExercises.cast<WorkoutExercise?>().firstWhere(
                      (e) =>
                          e!.title.toLowerCase().trim() == w.name.toLowerCase().trim() ||
                          e.title.toLowerCase().contains(w.name.toLowerCase()) ||
                          w.name.toLowerCase().contains(e.title.toLowerCase()),
                      orElse: () => null,
                    );

                    final hasExplicitWeight = w.weight.isNotEmpty && w.weight.toLowerCase() != 'bodyweight';
                    final resolvedWeight = hasExplicitWeight
                        ? (w.weight.toLowerCase().contains('kg')
                            ? w.weight
                            : '${w.weight} kg Recommended')
                        : (match != null && match.recommendedWeight.isNotEmpty
                            ? match.recommendedWeight
                            : (CoachStudioService.resolveDefaultWeightForExercise(w.name) != 'Bodyweight'
                                ? '${CoachStudioService.resolveDefaultWeightForExercise(w.name)} kg Recommended'
                                : 'Bodyweight'));

                    final (defSets, defReps) = CoachStudioService.resolveDefaultSetsRepsForExercise(w.name);
                    final isGeneric3x10 = (w.sets == '3' && w.reps == '10') || w.sets.isEmpty || w.reps.isEmpty;
                    final setsVal = isGeneric3x10 && match != null
                        ? match.sets
                        : (w.sets.isNotEmpty ? (w.sets.contains('Set') ? w.sets : '${w.sets} Sets') : '$defSets Sets');
                    final repsVal = isGeneric3x10 && match != null
                        ? match.reps
                        : (w.reps.isNotEmpty ? (w.reps.contains('Rep') ? w.reps : '${w.reps} Reps') : '$defReps Reps');

                    final isCoachItem = w.isCoachPrescribed;

                    if (match != null) {
                      return match.copyWith(
                        sets: setsVal,
                        reps: repsVal,
                        recommendedWeight: resolvedWeight,
                        category: isCoachItem ? 'Coach Prescribed' : match.category,
                      );
                    }

                    return WorkoutExercise(
                      title: w.name,
                      image: 'assets/images/workout/exercise_card_image.png',
                      sets: setsVal,
                      reps: repsVal,
                      recommendedWeight: resolvedWeight,
                      primaryMuscle: 'Strength',
                      equipment: 'Gym',
                      difficulty: 'Intermediate',
                      category: isCoachItem ? 'Coach Prescribed' : 'Custom Workout',
                    );
                  }).toList()
                : (activeCoachPlan != null
                    ? activeCoachPlan.exercises.map((e) {
                        final match = WorkoutLibraryService.allExercises.cast<WorkoutExercise?>().firstWhere(
                          (ex) =>
                              ex!.title.toLowerCase().trim() == e.name.toLowerCase().trim() ||
                              ex.title.toLowerCase().contains(e.name.toLowerCase()) ||
                              e.name.toLowerCase().contains(ex.title.toLowerCase()),
                          orElse: () => null,
                        );

                        final (defSets, defReps) = CoachStudioService.resolveDefaultSetsRepsForExercise(
                          e.name,
                          explicitTarget: e.target,
                        );

                        final resolvedWeight = e.weight.isNotEmpty && e.weight.toLowerCase() != 'bodyweight'
                            ? (e.weight.toLowerCase().contains('kg')
                                ? e.weight
                                : '${e.weight} kg Recommended')
                            : (match != null && match.recommendedWeight.isNotEmpty
                                ? match.recommendedWeight
                                : (CoachStudioService.resolveDefaultWeightForExercise(e.name) != 'Bodyweight'
                                    ? '${CoachStudioService.resolveDefaultWeightForExercise(e.name)} kg Recommended'
                                    : 'Bodyweight'));

                        if (match != null) {
                          return match.copyWith(
                            sets: '$defSets Sets',
                            reps: '$defReps Reps',
                            recommendedWeight: resolvedWeight,
                            category: 'Coach Prescribed',
                          );
                        }

                        return WorkoutExercise(
                          title: e.name,
                          image: 'assets/images/workout/exercise_card_image.png',
                          sets: '$defSets Sets',
                          reps: '$defReps Reps',
                          recommendedWeight: resolvedWeight,
                          primaryMuscle: 'Strength',
                          equipment: 'Gym',
                          difficulty: 'Intermediate',
                          category: 'Coach Prescribed',
                        );
                      }).toList()
                    : <WorkoutExercise>[]);

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        currentMonth,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          fontFamily: "ClashDisplay",
                        ),
                      ),
                      const IconTextBadge(
                        text: '12 week',
                        backgroundColor: AppColors.white,
                        borderColor: AppColors.divider,
                        icon: HugeIcons.strokeRoundedStarCircle,
                        iconColor: AppColors.purpleDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const WeeklyCalendar(),
                  const SizedBox(height: AppSpacing.lg),
                  const RestDayRecoveryCard(),
                  const SizedBox(height: AppSpacing.xxl),

                  // Report Section
                  WorkoutReportSection(),
                  const SizedBox(height: AppSpacing.xxl),

                  // Upcoming Plans Section (Coach Assigned Routines)
                  WorkoutListSection(
                    title: upcomingExercises.isNotEmpty
                        ? "Upcoming plans (${upcomingExercises.length} scheduled)"
                        : "Upcoming plans",
                    exercises: upcomingExercises,
                    isCoachAssigned: true,
                    startButtonText: activeCoachPlan != null
                        ? _formatStartButton(activeCoachPlan.title)
                        : 'Start Plan',
                    onStart: upcomingExercises.isNotEmpty
                        ? () {
                            final prog = (customPlan != null
                                ? WorkoutLibraryService.programFromCoachPlan(customPlan)
                                : (hasAssignedProg
                                    ? WorkoutLibraryService.getProgramById(assignedProgId)
                                    : WorkoutLibraryService.defaultWorkout));
                            context.push(AppRoutes.workoutDetails, extra: prog);
                          }
                        : null,
                    onLogProgress: upcomingExercises.isNotEmpty
                        ? () async {
                            final planTitle = activeCoachPlan?.title ??
                                (upcomingList.isNotEmpty
                                    ? upcomingList.first.name
                                    : 'Coach Assigned Workout');
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: const Text(
                                  'Log Workout Progress?',
                                  style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.bold),
                                ),
                                content: Text('Log "$planTitle" as completed today? This will record 360 kcal and sync directly with your coach.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF10B981),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    child: const Text('Log Progress', style: TextStyle(fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await WorkoutService.saveWorkoutLog(
                                title: planTitle,
                                caloriesBurnt: 360,
                                durationMinutes: 45,
                                exercisesCompleted: upcomingExercises.length,
                              );
                              await CoachStudioService.completeWorkoutFromClient(
                                memberId: 0,
                                workoutTitle: planTitle,
                                calories: 360,
                                durationMinutes: 45,
                                exercisesCount: upcomingExercises.length,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Logged "$planTitle" to your workout history!'),
                                    backgroundColor: const Color(0xFF10B981),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          }
                        : null,
                    onDelete: upcomingList.isNotEmpty
                        ? (index) async {
                            final wName = upcomingList[index].name;
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: const Text('Delete Workout Plan?', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.bold)),
                                content: Text('Are you sure you want to delete "$wName" from your upcoming plans?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFDC2626),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await CoachStudioService.deleteUpcomingWorkout(
                                memberId: 0,
                                workoutIndex: index,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Removed "$wName" from upcoming plans'),
                                    backgroundColor: const Color(0xFFDC2626),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          }
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Logged Workouts Section (Syncs with client logs)
                  const RecentWorkoutsSection(),
                  const SizedBox(height: AppSpacing.xxl),
                  const WorkoutsLibrarySection(),
                  const SizedBox(height: 140),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
