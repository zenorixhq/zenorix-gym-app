import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/member_qr_pass_modal.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class MembershipCard extends StatelessWidget {
  final VoidCallback? onUpgrade;
  final String tier;

  const MembershipCard({
    super.key,
    this.onUpgrade,
    this.tier = 'basic',
  });

  @override
  Widget build(BuildContext context) {
    final cleanTier = tier.toLowerCase();
    final isPro = cleanTier == 'pro';
    final isElite = cleanTier == 'elite';

    final String title = isElite
        ? 'Elite VIP Membership'
        : (isPro ? 'Pro Membership' : 'Basic Membership');

    final String subtitle = isElite
        ? '#U45-98241 • VIP Gym & Spa • 1-on-1 Coaching Active'
        : (isPro
            ? '#U45-98241 • Pro Features Unlocked • AI Guidance Active'
            : '#U45-98241 • Standard Gym Access • Renews Monthly');

    final String perks = isElite
        ? 'VIP All-Access Pass • Personal Trainer & Nutritionist'
        : (isPro
            ? 'AI Guidance & Smart Watch Active • Advanced Analytics'
            : 'Get Access to Trainer, AI and more');

    final String buttonLabel = isPro || isElite ? 'Manage' : 'Upgrade';

    final List<Color> gradientColors = isElite
        ? const [Color(0xFF3B0764), Color(0xFF6B21A8), Color(0xFF9333EA)]
        : const [Color(0xFF6000F0), Color(0xFF973DFA)];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AppColors.white,
                  ),
                ),
              ),
              if (isElite || isPro)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isElite
                        ? const Color(0xFFFBBF24).withValues(alpha: 0.25)
                        : AppColors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    border: Border.all(
                      color: isElite
                          ? const Color(0xFFFBBF24)
                          : AppColors.white.withValues(alpha: 0.6),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    isElite ? 'VIP ACTIVE' : 'PRO ACTIVE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: isElite ? const Color(0xFFFDE68A) : AppColors.white,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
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
                  perks,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              OutlinedButton.icon(
                onPressed: () => MemberQrPassModal.show(context),
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedQrCode,
                  size: 14,
                  color: AppColors.white,
                ),
                label: const Text(
                  'Gate Pass',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AppColors.white,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: AppColors.white.withValues(alpha: 0.6),
                    width: 1.2,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.xs),

              ElevatedButton(
                onPressed: onUpgrade,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: const Color(0xFF6D28D9),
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
                child: Text(
                  buttonLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: "ClashDisplay",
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
