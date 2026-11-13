import 'dart:ui';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class UpgradeProCard extends StatelessWidget {
  const UpgradeProCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: MembershipService.currentTierNotifier,
      builder: (context, activeTier, _) {
        final isPro = activeTier == 'pro';
        final isElite = activeTier == 'elite';

        final title = isElite
            ? 'Elite VIP Active'
            : (isPro ? 'PRO Member Active' : 'Become a PRO Member');

        final subtitle = isElite
            ? '1-ON-1 COACHING & VIP PERKS UNLOCKED'
            : (isPro
                ? 'ALL PRO FEATURES UNLOCKED!'
                : 'ALL FEATURES UNLOCKED!');

        final buttonText =
            isElite || isPro ? 'Manage Membership' : 'Upgrade to PRO';

        final buttonIcon = isElite || isPro
            ? HugeIcons.strokeRoundedCrown03
            : HugeIcons.strokeRoundedCircleArrowUpDouble;

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(240, 220, 255, 0.13),
                offset: Offset(4.25, 8.75),
                blurRadius: 7,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
              child: Container(
                padding: const EdgeInsets.only(
                  left: AppSpacing.md,
                  bottom: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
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
                    const BoxShadow(
                      color: Color.fromRGBO(236, 209, 255, 0.5),
                      blurRadius: 20,
                      spreadRadius: -6,
                      offset: Offset(2, 2),
                    ),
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
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            title,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.purpleDark,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            subtitle.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.purple,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ProActionButton(
                            icon: buttonIcon,
                            text: buttonText,
                            onTap: () {
                              context.push(AppRoutes.membership);
                            },
                          ),
                        ],
                      ),
                    ),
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
      },
    );
  }
}
