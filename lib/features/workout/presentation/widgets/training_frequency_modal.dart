import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/dynamic_muscle_diagram.dart';
import 'package:fitnessapp/features/workout/services/training_frequency_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class TrainingFrequencyModal extends StatefulWidget {
  final FrequencyTimeframe initialTimeframe;

  const TrainingFrequencyModal({
    super.key,
    this.initialTimeframe = FrequencyTimeframe.thisWeek,
  });

  static Future<void> show(
    BuildContext context, {
    FrequencyTimeframe timeframe = FrequencyTimeframe.thisWeek,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TrainingFrequencyModal(initialTimeframe: timeframe),
    );
  }

  @override
  State<TrainingFrequencyModal> createState() => _TrainingFrequencyModalState();
}

class _TrainingFrequencyModalState extends State<TrainingFrequencyModal> {
  late FrequencyTimeframe _timeframe;

  @override
  void initState() {
    super.initState();
    _timeframe = widget.initialTimeframe;
  }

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
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadii.xxl),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),

              // Title Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedTapeMeasure,
                        size: 22,
                        color: AppColors.purpleDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Training Frequency Report',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Hypertrophy stimulus & weekly consistency',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 22),
                      color: AppColors.textMuted,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.divider),

              // Scrollable Report Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timeframe Toggle
                      _buildTimeframeSelector(),
                      const SizedBox(height: AppSpacing.lg),

                      // High-Level KPI Summary Card
                      _buildKpiSummary(report),
                      const SizedBox(height: AppSpacing.xl),

                      // 7-Day Consistency Matrix (for week view)
                      if (_timeframe == FrequencyTimeframe.thisWeek) ...[
                        _buildWeeklyScheduleMatrix(report),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Visual Muscle Heatmap
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(AppRadii.xl),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: DynamicMuscleDiagram(
                          muscleSplits: report.muscleSplits,
                          granularMuscles: report.granularMuscles,
                          height: 210,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Muscle Group Frequency Distribution
                      _buildMuscleGroupSection(report),
                      const SizedBox(height: AppSpacing.xl),

                      // Hypertrophy Coaching Recommendation Card
                      _buildScienceGuidanceCard(),
                      const SizedBox(height: AppSpacing.xl),

                      // Close Action Button
                      SizedBox(
                        width: double.infinity,
                        child: ProActionButton(
                          text: 'Back to Workout Dashboard',
                          onTap: () => Navigator.of(context).pop(),
                          radius: AppRadii.lg,
                        ),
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

  Widget _buildTimeframeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TimeframePill(
              title: 'This Week',
              isSelected: _timeframe == FrequencyTimeframe.thisWeek,
              onTap: () => setState(() {
                _timeframe = FrequencyTimeframe.thisWeek;
              }),
            ),
          ),
          Expanded(
            child: _TimeframePill(
              title: 'This Month',
              isSelected: _timeframe == FrequencyTimeframe.thisMonth,
              onTap: () => setState(() {
                _timeframe = FrequencyTimeframe.thisMonth;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiSummary(TrainingFrequencyReport report) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF5FF),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFFE9D5FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _KpiItem(
                label: 'SESSIONS',
                value: '${report.totalSessions}',
                icon: Icons.fitness_center_rounded,
                color: const Color(0xFF7C3AED),
              ),
              _KpiItem(
                label: 'ACTIVE DAYS',
                value: '${report.uniqueDaysTrained}/${report.targetDays}',
                icon: Icons.calendar_today_rounded,
                color: const Color(0xFF0284C7),
              ),
              _KpiItem(
                label: 'CONSISTENCY',
                value: '${(report.frequencyPercentage * 100).round()}%',
                icon: Icons.trending_up_rounded,
                color: const Color(0xFF10B981),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: const Color(0xFFDDD6FE)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: Color(0xFF7C3AED),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    report.summaryInsight,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4C1D95),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyScheduleMatrix(TrainingFrequencyReport report) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'WEEKLY TRAINING CADENCE',
          style: AppTypography.sectionLabel,
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final weekday = index + 1;
              final isTrained = report.weekDayTrained[weekday] ?? false;

              return Column(
                children: [
                  Text(
                    days[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isTrained
                          ? AppColors.purpleDark
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isTrained
                          ? const Color(0xFF7C3AED)
                          : const Color(0xFFF1F5F9),
                      border: Border.all(
                        color: isTrained
                            ? const Color(0xFF6D28D9)
                            : const Color(0xFFE2E8F0),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: isTrained
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            )
                          : const Icon(
                              Icons.remove_rounded,
                              size: 14,
                              color: Color(0xFF94A3B8),
                            ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMuscleGroupSection(TrainingFrequencyReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'MUSCLE GROUP STIMULATION',
              style: AppTypography.sectionLabel,
            ),
            const Text(
              'Target: 2x/wk',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7C3AED),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: report.muscleSplits.map((muscle) {
              final optimalCount = (_timeframe == FrequencyTimeframe.thisWeek) ? 2 : 6;
              final progress = (muscle.sessionCount / optimalCount).clamp(0.0, 1.0);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          muscle.muscleName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: muscle.intensityColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                muscle.intensity,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: (muscle.intensity == 'LIGHT' ||
                                          muscle.intensity == 'LOW')
                                      ? const Color(0xFFA16207)
                                      : muscle.intensityColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${muscle.sessionCount}x',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                fontFamily: 'ClashDisplay',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          muscle.intensityColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildScienceGuidanceCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 20,
            color: Color(0xFF16A34A),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hypertrophy Science Guideline',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF166534),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Sports science research demonstrates that training each major muscle group 2 times per week accelerates muscle protein synthesis and strength progression over single-session splits.',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF15803D),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeframePill extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeframePill({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.full),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: color,
          ),
        ),
      ],
    );
  }
}
