import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/core/widgets/icon_text_badge.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/goal_stat_card.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class GoalPhysiqueSection extends StatelessWidget {
  const GoalPhysiqueSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedTarget03,
                size: 12.0,
                color: AppColors.textMuted,
                strokeWidth: 1.5,
              ),
              // Icon(
              //   Icons.mode_standby_outlined,
              //   size: 12,
              //   color: AppColors.textMuted,
              // ),
              Text(
                ' goal physique'.toUpperCase(),
                style: TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
              const Spacer(),
              IconTextBadge(text: '12 week', 
              // icon: Icons.ads_click_outlined
              ),
            ],
          ),
          GoalStatCard(
            title: 'Target Weight',
            value: '78.4',
            unit: 'kg',
            progress: 0.7,
            footerText: '3.4 KG to Goal',

            badgeText: '75kg',
          ),
          const Divider(height: 24, thickness: 1, color: Color(0xFFEFEFF4)),
          GoalStatCard(
            title: 'target body fat',
            value: '22.6',
            unit: '%',
            progress: 0.5,
            footerText: '4.4% to Goal',

            badgeText: '18%',
          ),
          const Divider(height: 24, thickness: 1, color: Color(0xFFEFEFF4)),
          GoalStatCard(
            title: 'muscle to gain',
            value: '36.1',
            unit: 'kg',
            progress: 0.7,
            footerText: '2.4 KG to Goal',

            badgeText: '38.5kg',
          ),
        ],
      ),
    );
  }
}
