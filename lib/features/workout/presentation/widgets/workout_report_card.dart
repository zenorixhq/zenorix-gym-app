import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/dynamic_muscle_diagram.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/training_frequency_modal.dart';
import 'package:fitnessapp/features/workout/services/training_frequency_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutReportCard extends StatefulWidget {
  const WorkoutReportCard({super.key});

  @override
  State<WorkoutReportCard> createState() => _WorkoutReportCardState();
}

class _WorkoutReportCardState extends State<WorkoutReportCard> {
  FrequencyTimeframe _timeframe = FrequencyTimeframe.thisWeek;
  MuscleReportMode _mode = MuscleReportMode.weekly;
  bool _includeSecondary = true;
  int _selectedWorkoutIndex = 0;
  String? _selectedMuscle;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: WorkoutService.recentWorkoutsNotifier,
      builder: (context, workouts, _) {
        final report = TrainingFrequencyService.generateReport(
          workouts,
          timeframe: _timeframe,
          mode: _mode,
          includeSecondary: _includeSecondary,
          selectedWorkoutIndex: _selectedWorkoutIndex,
        );

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadii.xl),
          ),
          child: Column(
            children: [
              // Header with Title and Timeframe Dropdown
              Row(
                children: [
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedTapeMeasure,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Text(
                    'TRAINING FREQUENCY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: DropdownButton<String>(
                      value: _timeframe == FrequencyTimeframe.thisWeek
                          ? 'This Week'
                          : 'This Month',
                      isDense: true,
                      padding: EdgeInsets.zero,
                      underline: const SizedBox(),
                      icon: const HugeIcon(
                        icon: HugeIcons.strokeRoundedArrowDown01,
                        size: 14,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'This Week',
                          child: Text(
                            'This Week',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'This Month',
                          child: Text(
                            'This Month',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _timeframe = value == 'This Week'
                                ? FrequencyTimeframe.thisWeek
                                : FrequencyTimeframe.thisMonth;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // KPI Metric Badges
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _QuickStatBadge(
                    label: '${report.totalSessions} Sessions',
                    icon: Icons.fitness_center_rounded,
                    color: const Color(0xFF7C3AED),
                  ),
                  const SizedBox(width: 8),
                  _QuickStatBadge(
                    label: '${report.uniqueDaysTrained}/${report.targetDays} Days',
                    icon: Icons.calendar_today_rounded,
                    color: const Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 8),
                  _QuickStatBadge(
                    label: '${(report.frequencyPercentage * 100).round()}% Goal',
                    icon: Icons.trending_up_rounded,
                    color: const Color(0xFF10B981),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Mode & Secondary muscle controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ModePill(
                    label: 'Weekly',
                    selected: _mode == MuscleReportMode.weekly,
                    onTap: () => setState(() => _mode = MuscleReportMode.weekly),
                  ),
                  const SizedBox(width: 6),
                  _ModePill(
                    label: 'By Workout',
                    selected: _mode == MuscleReportMode.workout,
                    onTap: () => setState(() {
                      _mode = MuscleReportMode.workout;
                      _selectedWorkoutIndex = 0;
                    }),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () =>
                        setState(() => _includeSecondary = !_includeSecondary),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _includeSecondary
                            ? const Color(0xFFFAF5FF)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        border: Border.all(
                          color: _includeSecondary
                              ? const Color(0xFF7C3AED)
                              : AppColors.divider,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _includeSecondary
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            size: 12,
                            color: _includeSecondary
                                ? const Color(0xFF7C3AED)
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Secondary',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _includeSecondary
                                  ? const Color(0xFF7C3AED)
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              if (_mode == MuscleReportMode.workout &&
                  report.filteredLogs.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 28,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: report.filteredLogs.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, idx) {
                      final log = report.filteredLogs[idx];
                      final title = log['title']?.toString() ?? 'Workout';
                      final isSel = idx ==
                          _selectedWorkoutIndex.clamp(
                            0,
                            report.filteredLogs.length - 1,
                          );
                      return InkWell(
                        onTap: () =>
                            setState(() => _selectedWorkoutIndex = idx),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isSel
                                ? const Color(0xFF7C3AED)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(AppRadii.full),
                          ),
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isSel ? Colors.white : AppColors.textMuted,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.md),

              // Dynamic Anatomical Muscle Heatmap (18-group SVG overlay)
              DynamicMuscleDiagram(
                muscleSplits: report.muscleSplits,
                granularMuscles: report.granularMuscles,
                height: 270,
                selectedMuscle: _selectedMuscle,
                onMuscleSelected: (muscle) {
                  setState(() {
                    _selectedMuscle = muscle;
                  });
                },
              ),

              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: AppSpacing.md),

              // Intensity Legend
              _BodyAnalysisIndicator(isWorkoutMode: _mode == MuscleReportMode.workout),

              const SizedBox(height: AppSpacing.lg),

              // View Detailed Report Action
              InkWell(
                onTap: () => TrainingFrequencyModal.show(
                  context,
                  timeframe: _timeframe,
                ),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF5FF),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: const Color(0xFFE9D5FF)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        size: 16,
                        color: Color(0xFF7C3AED),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'View Detailed Frequency Report',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7C3AED),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 11,
                        color: Color(0xFF7C3AED),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF7C3AED) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(AppRadii.full),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _QuickStatBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _QuickStatBadge({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyAnalysisIndicator extends StatelessWidget {
  final bool isWorkoutMode;

  const _BodyAnalysisIndicator({this.isWorkoutMode = false});

  @override
  Widget build(BuildContext context) {
    final labels = isWorkoutMode
        ? const ['0 None', 'Light', 'Mod', 'Intense']
        : const ['0x', '1x', '2x', '3+x'];
    const colors = [
      Color(0xFFD9D9DD),
      Color(0xFFFACC15),
      Color(0xFFFB923C),
      Color(0xFFEF4444),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: colors[i],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                labels[i],
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
