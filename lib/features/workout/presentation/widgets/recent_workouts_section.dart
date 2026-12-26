import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/services/recovery_schedule_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class RecentWorkoutsSection extends StatefulWidget {
  const RecentWorkoutsSection({super.key});

  @override
  State<RecentWorkoutsSection> createState() => _RecentWorkoutsSectionState();
}

class _RecentWorkoutsSectionState extends State<RecentWorkoutsSection> {
  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  void _loadWorkouts() {
    WorkoutService.fetchRecentWorkouts(limit: 50);
  }

  bool _isSameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _shortDayLabel(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  String _formatDate(dynamic createdAt) {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt.toString()).toLocal();
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 60) {
        return diff.inMinutes <= 1 ? 'Just now' : '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24 && date.day == now.day) {
        return 'Today, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      } else if (diff.inDays < 2) {
        return 'Yesterday';
      } else {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        return '${date.day} ${months[date.month - 1]}';
      }
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder<DateTime>(
          valueListenable: RecoveryScheduleService.selectedDateNotifier,
          builder: (context, selectedDate, _) {
            final today = DateTime.now();
            final isTodaySelected = _isSameCalendarDay(selectedDate, today);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isTodaySelected
                              ? 'LOGGED WORKOUTS'
                              : 'WORKOUTS · ${_shortDayLabel(selectedDate).toUpperCase()}',
                          style: AppTypography.sectionLabel,
                        ),
                        if (!isTodaySelected) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {
                              RecoveryScheduleService.selectedDateNotifier.value =
                                  DateTime.now();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3E8FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Show Recent',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF7C3AED),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ValueListenableBuilder<List<Map<String, dynamic>>>(
                          valueListenable: WorkoutService.recentWorkoutsNotifier,
                          builder: (_, list, _) {
                            if (list.isEmpty) return const SizedBox.shrink();
                            return TextButton(
                              onPressed: () => WorkoutService.clearAllLogs(),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Clear',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const HugeIcon(
                            icon: HugeIcons.strokeRoundedReload,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          onPressed: _loadWorkouts,
                          tooltip: 'Refresh cloud logs',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ValueListenableBuilder<List<Map<String, dynamic>>>(
                  valueListenable: WorkoutService.recentWorkoutsNotifier,
                  builder: (context, allWorkouts, _) {
                    final workouts = isTodaySelected
                        ? allWorkouts
                        : allWorkouts.where((w) {
                            final rawDt = DateTime.tryParse(
                              w['created_at']?.toString() ?? '',
                            )?.toLocal();
                            return rawDt != null &&
                                _isSameCalendarDay(rawDt, selectedDate);
                          }).toList();

                    if (workouts.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.xxl,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(AppRadii.xl),
                          border: Border.all(color: AppColors.divider, width: 1),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF3E8FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedDumbbell01,
                                  size: 24,
                                  color: Color(0xFF7C3AED),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              isTodaySelected
                                  ? 'No Cloud Workouts Yet'
                                  : 'No Workouts on ${_shortDayLabel(selectedDate)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              isTodaySelected
                                  ? 'Complete a workout session and tap "Log Progress" to sync your achievements to Supabase.'
                                  : 'No completed workouts were logged for this date.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: workouts.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final item = workouts[index];
                final title = item['title'] as String? ?? 'Workout Session';
                final calories = item['calories_burnt'] ?? 0;
                final duration = item['duration_minutes'] ?? 0;
                final exercises = item['exercises_completed'] ?? 0;
                final pr = item['personal_record'] as String?;
                final dateStr = _formatDate(item['created_at']);

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    onTap: () {
                      final prog = WorkoutLibraryService.programs.firstWhere(
                        (p) =>
                            p.title.toLowerCase() == title.toLowerCase() ||
                            title.toLowerCase().contains(p.category.toLowerCase()),
                        orElse: () => WorkoutLibraryService.defaultWorkout,
                      );
                      context.push(AppRoutes.workoutDetails, extra: prog);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        border: Border.all(color: AppColors.divider, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'ClashDisplay',
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (dateStr.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: AppSpacing.xs,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.full),
                                      ),
                                      child: Text(
                                        dateStr,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    onPressed: () {
                                      final id = item['id']?.toString() ?? '';
                                      if (id.isNotEmpty) {
                                        WorkoutService.deleteWorkoutLog(id);
                                      }
                                    },
                                    tooltip: 'Delete this log',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          _StatChip(
                            icon: HugeIcons.strokeRoundedFire,
                            label: '$calories kcal',
                            iconColor: const Color(0xFFEF4444),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          _StatChip(
                            icon: HugeIcons.strokeRoundedClock01,
                            label: '$duration min',
                            iconColor: const Color(0xFF3B82F6),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          _StatChip(
                            icon: HugeIcons.strokeRoundedBodyPartMuscle,
                            label: '$exercises exercises',
                            iconColor: const Color(0xFF10B981),
                          ),
                        ],
                      ),
                      if (pr != null && pr.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: const Color(0xFFFDE68A),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.emoji_events,
                                size: 16,
                                color: Color(0xFFD97706),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  'PR: $pr',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
            );
          },
        ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String label;
  final Color iconColor;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(
          icon: icon,
          size: 14,
          color: iconColor,
          strokeWidth: 2.0,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }
}
