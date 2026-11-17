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
  String? _selectedMuscle;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: WorkoutService.recentWorkoutsNotifier,
      builder: (context, workouts, _) {
        final report = TrainingFrequencyService.generateReport(
          workouts,
          timeframe: _timeframe,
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

              // Dynamic Anatomical Muscle Heatmap matching chip color codes
              DynamicMuscleDiagram(
                muscleSplits: report.muscleSplits,
                height: 270,
                selectedMuscle: _selectedMuscle,
                onMuscleSelected: (muscle) {
                  setState(() {
                    _selectedMuscle = muscle;
                  });
                },
              ),

              const SizedBox(height: AppSpacing.md),

              // Interactive Muscle Group Stimulus Chips
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: report.muscleSplits.map((muscle) {
                  final isSelected = _selectedMuscle?.toLowerCase() ==
                      muscle.muscleName.toLowerCase();

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedMuscle = isSelected ? null : muscle.muscleName;
                      });
                    },
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? muscle.intensityColor.withValues(alpha: 0.22)
                            : muscle.intensityColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        border: Border.all(
                          color: isSelected
                              ? muscle.intensityColor
                              : muscle.intensityColor.withValues(alpha: 0.35),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: muscle.intensityColor
                                      .withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: muscle.intensityColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${muscle.muscleName} • ${muscle.sessionCount}x',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: (muscle.intensity == 'LIGHT' ||
                                      muscle.intensity == 'LOW')
                                  ? const Color(0xFFA16207)
                                  : muscle.intensityColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: AppSpacing.md),

              // Intensity Legend
              const _BodyAnalysisIndicator(),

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
  const _BodyAnalysisIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'HEAVY',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF991B1B),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 140,
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(AppRadii.sm)),
            child: Row(
              children: [
                Expanded(
                  child: Container(height: 10, color: const Color(0xFF991B1B)), // Dark Red (Heavy)
                ),
                Expanded(
                  child: Container(height: 10, color: const Color(0xFFEF4444)), // Red (Medium)
                ),
                Expanded(
                  child: Container(height: 10, color: const Color(0xFFEAB308)), // Yellow (Light)
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Text(
          'LIGHT',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFFA16207),
          ),
        ),
      ],
    );
  }
}
