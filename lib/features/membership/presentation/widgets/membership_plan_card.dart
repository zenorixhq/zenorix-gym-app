import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

enum MembershipPlanVariant { standard, current, mostPopular }

class MembershipPlanCard extends StatelessWidget {
  final String title;
  final String amount;
  final String period;
  final List<String> features;
  final String buttonText;
  final VoidCallback? onPressed;
  final MembershipPlanVariant variant;
  final bool? isCurrent;
  final bool isLoading;

  const MembershipPlanCard({
    super.key,
    required this.title,
    required this.amount,
    required this.period,
    required this.features,
    required this.buttonText,
    this.onPressed,
    this.variant = MembershipPlanVariant.standard,
    this.isCurrent,
    this.isLoading = false,
  });

  bool get isCurrentPlan => isCurrent ?? (variant == MembershipPlanVariant.current);

  bool get isMostPopular => variant == MembershipPlanVariant.mostPopular;

  @override
  Widget build(BuildContext context) {
    final textColor = isMostPopular
        ? AppColors.white
        : AppColors.black.withValues(alpha: 0.8);

    final secondaryTextColor = isMostPopular
        ? AppColors.white.withValues(alpha: 0.8)
        : AppColors.black.withValues(alpha: 0.5);

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: isMostPopular ? null : AppColors.white,
          gradient: isMostPopular
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF6000F0), Color(0xFF973DFA)],
                )
              : null,
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitleRow(textColor),

            const SizedBox(height: AppSpacing.sm),

            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  amount,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'ClashDisplay',
                    color: textColor,
                  ),
                ),
                Text(
                  '/ $period',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'ClashDisplay',
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            Column(
              spacing: AppSpacing.smd,
              children: features.map((feature) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFeatureIcon(),
                    const SizedBox(width: AppSpacing.smd),
                    Expanded(
                      child: Text(
                        feature,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),

            if (!isCurrentPlan || onPressed != null) ...[
              const SizedBox(height: AppSpacing.lg),

              SizedBox(width: double.infinity, child: _buildButton()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTitleRow(Color textColor) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: textColor,
            ),
          ),
        ),

        if (isCurrentPlan) _PlanBadge(text: 'Current Plan', isPopular: isMostPopular),

        if (isMostPopular && !isCurrentPlan)
          const _PlanBadge(
            text: 'Most Popular',
            icon: HugeIcons.strokeRoundedCrown03,
            isPopular: true,
          ),
      ],
    );
  }

  Widget _buildButton() {
    if (isMostPopular) {
      return ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: const Color(0xFF7628B3),
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF7628B3),
                ),
              )
            : Text(
                buttonText,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                ),
              ),
      );
    }

    if (isLoading) {
      return Container(
        height: 48,
        alignment: Alignment.center,
        child: const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.purple,
          ),
        ),
      );
    }

    return ProActionButton(
      text: buttonText,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.lg,
      ),
      fontSize: 16,
      radius: AppRadii.lg,
      onTap: onPressed ?? () {},
    );
  }

  Widget _buildFeatureIcon() {
    if (isMostPopular) {
      return Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.check, size: 10, color: AppColors.white),
      );
    }

    return const Icon(Icons.check, size: 16, color: Color(0xFF50C536));
  }
}

class _PlanBadge extends StatelessWidget {
  final String text;
  final dynamic icon;
  final bool isPopular;

  const _PlanBadge({required this.text, this.icon, required this.isPopular});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isPopular
            ? AppColors.white.withValues(alpha: 0.3)
            : Color(0xFF0284C7).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.full),
        border: Border.all(
          color: isPopular
              ? AppColors.white.withValues(alpha: 0.6)
              : const Color(0xFF0284C7).withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            HugeIcon(
              icon: icon,
              size: 14.0,
              color: Color(0xFFFCD34D),
              strokeWidth: 2.5,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: isPopular ? 10 : 12,
              fontWeight: FontWeight.w500,
              fontFamily: isPopular ? "ClashDisplay" : null,
              color: isPopular ? AppColors.white : const Color(0xFF0284C7),
            ),
          ),
        ],
      ),
    );
  }
}
