import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutReportCard extends StatelessWidget {
  const WorkoutReportCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        children: [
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
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: DropdownButton<String>(
                  value: 'This Week',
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
                  onChanged: (value) {},
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          SizedBox(
            height: 284,
            child: Image.asset(
              "assets/images/workout/humen_muscles.png",
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          const Divider(height: 1, color: AppColors.divider),

          const SizedBox(height: AppSpacing.lg),

          const _BodyAnalysisIndicator(),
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
          'HIGH',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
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
                  child: Container(height: 10, color: const Color(0xFFBE123C)),
                ),
                Expanded(
                  child: Container(height: 10, color: const Color(0xBFBE123C)),
                ),
                Expanded(
                  child: Container(height: 10, color: const Color(0x80BE123C)),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        const Text(
          'LOW',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
