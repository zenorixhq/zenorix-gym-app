import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/goal_stat_card.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/shared/widgets/icon_text_badge.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class GoalPhysiqueSection extends StatelessWidget {
  const GoalPhysiqueSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<InBodyRecord>(
      valueListenable: InbodyService.latestRecordNotifier,
      builder: (context, record, _) {
        final weightDiff = (record.weight - record.targetWeight).abs().toStringAsFixed(1);
        final weightFooter = record.weight > record.targetWeight
            ? '$weightDiff KG to Goal'
            : 'Goal Achieved!';

        final fatDiff = (record.bodyFatPercent - record.targetBodyFat).abs().toStringAsFixed(1);
        final fatFooter = record.bodyFatPercent > record.targetBodyFat
            ? '$fatDiff% to Goal'
            : 'Goal Achieved!';

        final muscleDiff = (record.targetMuscle - record.muscleMass).clamp(0.0, 50.0).toStringAsFixed(1);
        final muscleFooter = record.muscleMass < record.targetMuscle
            ? '$muscleDiff KG to Goal'
            : 'Goal Achieved!';

        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedTarget03,
                    size: 14.0,
                    color: AppColors.textMuted,
                    strokeWidth: 1.5,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'GOAL PHYSIQUE',
                    style: AppTypography.labelSmall,
                  ),
                  const Spacer(),
                  const IconTextBadge(text: '12 week'),
                ],
              ),
              GoalStatCard(
                title: 'Target Weight',
                value: record.weight.toStringAsFixed(1),
                unit: 'kg',
                progress: ((record.weight - 60) / (record.targetWeight - 60)).clamp(0.1, 1.0),
                footerText: weightFooter,
                badgeText: '${record.targetWeight.toStringAsFixed(0)}kg',
              ),
              const Divider(height: AppSpacing.xxl, thickness: 1, color: AppColors.divider),
              GoalStatCard(
                title: 'Target Body Fat',
                value: record.bodyFatPercent.toStringAsFixed(1),
                unit: '%',
                progress: (1.0 - ((record.bodyFatPercent - record.targetBodyFat) / 20.0)).clamp(0.1, 1.0),
                footerText: fatFooter,
                badgeText: '${record.targetBodyFat.toStringAsFixed(0)}%',
              ),
              const Divider(height: AppSpacing.xxl, thickness: 1, color: AppColors.divider),
              GoalStatCard(
                title: 'Muscle to Gain',
                value: record.muscleMass.toStringAsFixed(1),
                unit: 'kg',
                progress: (record.muscleMass / record.targetMuscle).clamp(0.1, 1.0),
                footerText: muscleFooter,
                badgeText: '${record.targetMuscle.toStringAsFixed(1)}kg',
              ),
            ],
          ),
        );
      },
    );
  }
}
