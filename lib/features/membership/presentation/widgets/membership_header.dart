import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class MembershipHeader extends StatelessWidget {
  const MembershipHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            flex: 555,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Upgrade Your Membership",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: Color(0xFF020617),
                  ),
                ),
                const SizedBox(height: AppSpacing.smd),
                Text(
                  "Unlock more tools to reach your fitness goals.",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 455,
            child: Align(
              alignment: Alignment.centerRight,
              child: Transform.rotate(
                angle: -7 * math.pi / 180,
                child: Image.asset(
                  "assets/images/crown.png",
                  width: 100,
                  height: 80,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
