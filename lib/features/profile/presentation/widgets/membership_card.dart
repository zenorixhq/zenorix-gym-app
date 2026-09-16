import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class MembershipCard extends StatelessWidget {
  final VoidCallback? onUpgrade;

  const MembershipCard({super.key, this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6000F0), Color(0xFF973DFA)],
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Basic Membership',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: AppColors.white,
            ),
          ),

          const SizedBox(height: AppSpacing.xs),
          Text(
            '#U45-98241 • Valid until 24 Oct 2026 • Standard Gym Access',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.white.withValues(alpha: 0.7),
            ),
          ),

          const SizedBox(height: 10),

          const Divider(height: 1, color: Color(0xFFDDB1FF)),

          const SizedBox(height: AppSpacing.md),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Get Access to Trainer, AI and more',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              ElevatedButton(
                onPressed: onUpgrade,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: Color(0xFF6D28D9),
                  elevation: 0,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
                child: const Text(
                  'Upgrade',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: "ClahDisplay",
                    color: Color(0xFF6D28D9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
