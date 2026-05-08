import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'dart:ui';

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
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),

                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 28.5, sigmaY: 28.5),

                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),

                      decoration: BoxDecoration(
                        color: const Color(0xFF371154),

                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(
                          color: const Color(0xFFC084FC),
                          width: 2,
                        ),

                        boxShadow: const [
                          // outer glow
                          BoxShadow(
                            color: Color.fromRGBO(117, 47, 182, 0.25),
                            blurRadius: 9.33,
                          ),

                          // inset-like glow simulation
                          BoxShadow(
                            color: Color.fromRGBO(159, 96, 219, 0.35),
                            blurRadius: 28,
                            spreadRadius: -4,
                          ),
                        ],
                      ),

                      child: InkWell(
                        onTap: () {},

                        borderRadius: BorderRadius.circular(12),

                        child: const Row(
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedCircleArrowUpDouble,
                              size: 18.0,
                              color: AppColors.white,
                              strokeWidth: 1.5,
                            ),

                            SizedBox(width: 8),

                            Text(
                              'Upgrade to PRO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Image.asset('assets/images/proIcon.png', height: 140),
        ],
      ),
    );
  }
}
