import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum BillingPeriod { monthly, quarterly, yearly }

class BillingPeriodSelector extends StatelessWidget {
  final BillingPeriod selectedPeriod;
  final ValueChanged<BillingPeriod> onChanged;

  const BillingPeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PeriodButton(
              label: 'Monthly',
              isSelected: selectedPeriod == BillingPeriod.monthly,
              onTap: () => onChanged(BillingPeriod.monthly),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _PeriodButton(
              label: 'Quarterly',
              savingText: 'Save 15%',
              isSelected: selectedPeriod == BillingPeriod.quarterly,
              onTap: () => onChanged(BillingPeriod.quarterly),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _PeriodButton(
              label: 'Yearly',
              savingText: 'Save 30%',
              isSelected: selectedPeriod == BillingPeriod.yearly,
              onTap: () => onChanged(BillingPeriod.yearly),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final String? savingText;
  final VoidCallback onTap;

  const _PeriodButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.savingText,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF9132DB) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.full),
        ),
        alignment: Alignment.center,
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? AppColors.white
                    : AppColors.black.withValues(alpha: 0.8),
              ),
            ),
            if (savingText != null) ...[
              const SizedBox(height: 2),
              Text(
                savingText!,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF059669),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
