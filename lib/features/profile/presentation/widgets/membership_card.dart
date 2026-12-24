import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/freeze_membership_modal.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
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
    return AnimatedBuilder(
      animation: Listenable.merge([
        MembershipService.currentTierNotifier,
        MembershipService.currentBillingPeriodNotifier,
        MembershipService.isFrozenNotifier,
        MembershipService.renewalDateNotifier,
        MembershipService.frozenUntilNotifier,
        MembershipService.activeEnrollmentNotifier,
      ]),
      builder: (context, _) {
        final activeTier = MembershipService.currentTier.isNotEmpty
            ? MembershipService.currentTier
            : tier;
        final cleanTier = activeTier.toLowerCase();
        final isPro = cleanTier == 'pro';
        final isElite = cleanTier == 'elite';
        final enrollment = MembershipService.activeEnrollmentNotifier.value;

        final String title = enrollment != null &&
                !enrollment.isPending &&
                enrollment.packageType.isNotEmpty
            ? enrollment.packageType
            : (isElite
                ? 'Elite VIP Membership'
                : (isPro ? 'Pro Membership' : 'Basic Membership'));

        final String subtitle = enrollment != null
            ? [
                enrollment.gymBranch,
                if (enrollment.trainerName.isNotEmpty)
                  'Trainer: ${enrollment.trainerName}',
                if (enrollment.freezeDays > 0)
                  'Freeze: ${enrollment.freezeDays}d',
              ].join(' • ')
            : (isElite
                ? '#U45-98241 • VIP Gym & Spa • 1-on-1 Coaching Active'
                : (isPro
                    ? '#U45-98241 • Pro Features Unlocked • AI Guidance Active'
                    : '#U45-98241 • Standard Gym Access • Renews Monthly'));

        final String perks = isElite
            ? 'VIP All-Access Pass • Personal Trainer & Nutritionist'
            : (isPro
                ? 'AI Guidance & Smart Watch Active • Advanced Analytics'
                : 'Get Access to Trainer, AI and more');

        final String buttonLabel = isPro || isElite ? 'Manage' : 'Upgrade';

        final List<Color> gradientColors = isElite
            ? const [Color(0xFF3B0764), Color(0xFF6B21A8), Color(0xFF9333EA)]
            : const [Color(0xFF6000F0), Color(0xFF973DFA)];

        final isFrozen = MembershipService.isFrozen;
        final frozenDays = MembershipService.frozenDaysRemaining;
        final reason = MembershipService.freezeReason ?? 'Personal Pause';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isFrozen
                  ? const [Color(0xFF1E293B), Color(0xFF334155)]
                  : gradientColors,
            ),
            borderRadius: BorderRadius.circular(AppRadii.xl),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title & Badges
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
                  if (isFrozen)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        border: Border.all(
                          color: const Color(0xFFFBBF24),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pause, size: 10, color: Color(0xFFFDE68A)),
                          SizedBox(width: 3),
                          Text(
                            'PAUSED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFFFDE68A),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (isElite || isPro)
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

              const SizedBox(height: 8),

              // Live Renewal / Freeze Countdown Badge
              if (isFrozen)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.pause_circle_filled, size: 16, color: Color(0xFFB45309)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$reason • $frozenDays days left',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF92400E),
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.access_time_filled, size: 12, color: AppColors.white),
                      const SizedBox(width: 5),
                      Text(
                        MembershipService.renewalSummary,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'ClashDisplay',
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFDDB1FF)),
              const SizedBox(height: AppSpacing.md),

              // Bottom Actions Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      isFrozen
                          ? 'Pass is on hold. Resume anytime to reactivate gate entry.'
                          : perks,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),

                  const SizedBox(width: AppSpacing.sm),

                  if (isFrozen) ...[
                    // Resume Button
                    ElevatedButton.icon(
                      onPressed: () async {
                        await MembershipService.unfreezeMembership();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Color(0xFF10B981), size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'Membership resumed! Gate pass active.',
                                    style: TextStyle(
                                      fontFamily: 'ClashDisplay',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: Color(0xFF0F172A),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: AppColors.white,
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
                      icon: const Icon(Icons.play_arrow_rounded, size: 16),
                      label: const Text(
                        'Resume',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                    ),
                  ] else ...[
                    // Gate Pass Button
                    OutlinedButton.icon(
                      onPressed: () => MemberQrPassModal.show(context),
                      icon: const HugeIcon(
                        icon: HugeIcons.strokeRoundedQrCode,
                        size: 14,
                        color: AppColors.white,
                      ),
                      label: const Text(
                        'Pass',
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

                    // Pause Button
                    OutlinedButton.icon(
                      onPressed: () => FreezeMembershipModal.show(context),
                      icon: const Icon(Icons.pause, size: 13, color: AppColors.white),
                      label: const Text(
                        'Pause',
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

                    // Manage/Upgrade Button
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
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF6D28D9),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
