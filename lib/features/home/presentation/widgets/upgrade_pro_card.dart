import 'dart:ui';

import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:fitnessapp/core/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class UpgradeProCard extends StatelessWidget {
  const UpgradeProCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),

        // outer shadow
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(240, 220, 255, 0.13),
            offset: Offset(4.25, 8.75),
            blurRadius: 7,
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),

          child: Container(
            padding: const EdgeInsets.only(left: 12, bottom: 12),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),

              // main figma gradient
              gradient: const LinearGradient(
                begin: Alignment(-0.2, -1),
                end: Alignment(1, 1),

                colors: [
                  Color.fromRGBO(255, 255, 255, 0.3),

                  Color.fromRGBO(248, 250, 255, 0.8),

                  Color.fromRGBO(245, 248, 255, 0.9),

                  Color.fromRGBO(255, 255, 255, 0.2),
                ],

                stops: [0.1139, 0.3285, 0.4943, 0.7641],
              ),

              border: Border.all(
                width: 0.5,

                color: const Color.fromRGBO(255, 255, 255, 0.2),
              ),

              boxShadow: [
                // simulated inner glow
                BoxShadow(
                  color: const Color.fromRGBO(236, 209, 255, 0.5),

                  blurRadius: 20,
                  spreadRadius: -6,
                  offset: const Offset(2, 2),
                ),

                // top inner light
                BoxShadow(
                  color: Colors.white.withValues(alpha: 1),

                  blurRadius: 9.07,
                  spreadRadius: -4,
                  offset: const Offset(-1, -3.25),
                ),
              ],
            ),

            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const SizedBox(height: 12),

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

                // const SizedBox(width: 16),
                Image.asset(
                  'assets/images/proIcon.png',
                  height: 140,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
