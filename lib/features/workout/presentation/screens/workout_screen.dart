import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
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

  Widget _buildCoachPlanCard(
    BuildContext context,
    CoachMember member,
    CoachWorkoutPlan plan,
  ) {
    final isCompleted = WorkoutService.isTodayWorkoutCompleted ||
        CoachStudioService.isMemberWorkoutCompletedToday(member.id);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E1A47), Color(0xFF1B0B2E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4B151), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDAB72E).withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE9E2FA),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        'AS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6941AF),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COACH ASSIGNED PLAN',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD4B151),
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        'Coach A. Shah',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF10B981)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle,
                        size: 10, color: Color(0xFF10B981)),
                    const SizedBox(width: 4),
                    Text(
                      isCompleted ? 'COMPLETED' : 'ACTIVE',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            plan.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${plan.category} · ${plan.duration} · ${plan.exercises.length} Exercises',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          if (member.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Coach cue: "${member.note}"',
                style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFFDFD6C8),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final program = (member.assignedProgramId != null &&
                        member.assignedProgramId!.isNotEmpty)
                    ? WorkoutLibraryService.getProgramById(
                        member.assignedProgramId!)
                    : WorkoutLibraryService.programFromCoachPlan(plan);
                context.push(
                  AppRoutes.workoutDetails,
                  extra: program,
                );
              },
              icon: Icon(
                isCompleted ? Icons.check_circle_rounded : Icons.play_circle_fill,
                size: 18,
              ),
              label: Text(
                isCompleted
                    ? 'Workout Logged Today ✓'
                    : 'Start Today\'s Session',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'ClashDisplay',
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted
                    ? const Color(0xFF10B981)
                    : const Color(0xFFD4B151),
                foregroundColor: isCompleted
                    ? Colors.white
                    : const Color(0xFF1B0B2E),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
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
                    final match = WorkoutLibraryService.allExercises.firstWhere(
                      (e) =>
                          e.title.toLowerCase().trim() ==
                              w.name.toLowerCase().trim() ||
                          e.title.toLowerCase().contains(w.name.toLowerCase()) ||
                          w.name.toLowerCase().contains(e.title.toLowerCase()),
                      orElse: () => WorkoutExercise(
                        title: w.name,
                        image: 'assets/images/workout/exercise_card_image.png',
                        sets: '${w.sets} Sets',
                        reps: '${w.reps} Reps',
                        recommendedWeight: w.weight.isNotEmpty
                            ? (w.weight.toLowerCase().contains('kg') ||
                                    w.weight.toLowerCase() == 'bodyweight'
                                ? w.weight
                                : '${w.weight} kg Recommended')
                            : 'Bodyweight',
                        primaryMuscle: 'Strength',
                        equipment: 'Gym',
                        difficulty: 'Intermediate',
                        category: 'Coach Prescribed',
                      ),
                    );
                    return match.copyWith(
                      sets: '${w.sets} Sets',
                      reps: '${w.reps} Reps',
                      recommendedWeight: w.weight.isNotEmpty
                          ? (w.weight.toLowerCase().contains('kg') ||
                                  w.weight.toLowerCase() == 'bodyweight'
                              ? w.weight
                              : '${w.weight} kg Recommended')
                          : match.recommendedWeight,
                    );
                  }).toList()
                : WorkoutDummyData.chestWorkout;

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

                  // Coach Assigned Plan Card (if available)
                  if (activeCoachPlan != null && client != null) ...[
                    _buildCoachPlanCard(context, client, activeCoachPlan),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  const RestDayRecoveryCard(),
                  const SizedBox(height: AppSpacing.xxl),
                  WorkoutReportSection(),
                  const SizedBox(height: AppSpacing.xxl),
                  const RecentWorkoutsSection(),
                  const SizedBox(height: AppSpacing.xxl),
                  WorkoutListSection(
                    title: upcomingList.isNotEmpty
                        ? "Upcoming plans (${upcomingList.length} scheduled)"
                        : "Upcoming plans",
                    exercises: upcomingExercises,
                    isCoachAssigned: true,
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
