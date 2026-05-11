import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/core/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';

import 'package:hugeicons/hugeicons.dart';

class UpgradeProCard extends StatelessWidget {
  const UpgradeProCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12),

                Text(
                  'Become a PRO Member',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AppColors.purpleDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'All features unlocked!'.toUpperCase(),
                  style: TextStyle(
                    color: AppColors.purple,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 16),
                ProActionButton(
                  icon: HugeIcons.strokeRoundedCircleArrowUpDouble,
                  text: 'Upgrade to PRO',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Image.asset(
            'assets/images/proIcon.png',
            height: 140,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
