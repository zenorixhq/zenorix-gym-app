import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/edit_goal_physique_dialog.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/goal_stat_card.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/shared/widgets/icon_text_badge.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class GoalPhysiqueSection extends StatelessWidget {
  final CoachMember? targetMember;

  const GoalPhysiqueSection({super.key, this.targetMember});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        InbodyService.latestRecordNotifier,
        InbodyService.memberGoalsNotifier,
      ]),
      builder: (context, _) {
        final record = targetMember != null
            ? InbodyService.getGoalRecordForMember(targetMember!)
            : InbodyService.latestRecordNotifier.value;
        final weightDiff =
            (record.weight - record.targetWeight).abs().toStringAsFixed(1);
        final weightFooter = record.weight > record.targetWeight
            ? '$weightDiff KG to Goal'
            : (record.weight < record.targetWeight
                ? '$weightDiff KG to Gain'
                : 'Goal Achieved!');

        final fatDiff =
            (record.bodyFatPercent - record.targetBodyFat).abs().toStringAsFixed(1);
        final fatFooter = record.bodyFatPercent > record.targetBodyFat
            ? '$fatDiff% to Goal'
            : 'Goal Achieved!';

        final muscleDiff =
            (record.targetMuscle - record.muscleMass).abs().toStringAsFixed(1);
        final muscleFooter = record.muscleMass < record.targetMuscle
            ? '$muscleDiff KG to Goal'
            : 'Goal Achieved!';

        final weightProgress = record.targetWeight <= 0
            ? 0.5
            : (record.weight == record.targetWeight
                ? 1.0
                : (record.targetWeight < record.weight
                    ? (record.targetWeight / record.weight)
                    : (record.weight / record.targetWeight)))
                .clamp(0.05, 1.0);

        final fatProgress = record.bodyFatPercent <= record.targetBodyFat
            ? 1.0
            : (record.targetBodyFat /
                    (record.bodyFatPercent > 0 ? record.bodyFatPercent : 1.0))
                .clamp(0.05, 1.0);

        final muscleProgress = record.targetMuscle <= 0
            ? 1.0
            : (record.muscleMass >= record.targetMuscle
                ? 1.0
                : (record.muscleMass / record.targetMuscle))
                .clamp(0.05, 1.0);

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
                  GestureDetector(
                    onTap: () => EditGoalPhysiqueDialog.show(
                      context,
                      targetMember: targetMember,
                    ),
                    child: IconTextBadge(text: '${record.targetWeeks} week'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  InkWell(
                    onTap: () => EditGoalPhysiqueDialog.show(
                      context,
                      targetMember: targetMember,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedEdit02,
                            size: 11,
                            color: Color(0xFF7C3AED),
                          ),
                          SizedBox(width: 3),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF7C3AED),
                              fontFamily: 'ClashDisplay',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              GoalStatCard(
                title: 'Target Weight',
                value: record.weight.toStringAsFixed(1),
                unit: 'kg',
                progress: weightProgress,
                footerText: weightFooter,
                badgeText: '${record.targetWeight.toStringAsFixed(1)}kg',
              ),
              const Divider(
                height: AppSpacing.xxl,
                thickness: 1,
                color: AppColors.divider,
              ),
              GoalStatCard(
                title: 'Target Body Fat',
                value: record.bodyFatPercent.toStringAsFixed(1),
                unit: '%',
                progress: fatProgress,
                footerText: fatFooter,
                badgeText: '${record.targetBodyFat.toStringAsFixed(1)}%',
              ),
              const Divider(
                height: AppSpacing.xxl,
                thickness: 1,
                color: AppColors.divider,
              ),
              GoalStatCard(
                title: 'Muscle to Gain',
                value: record.muscleMass.toStringAsFixed(1),
                unit: 'kg',
                progress: muscleProgress,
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
