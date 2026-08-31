import 'package:flutter/material.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:hugeicons/hugeicons.dart';

class WaterIntakeCard extends StatelessWidget {
  const WaterIntakeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.md),
        boxShadow: const [
          BoxShadow(
            color: Color(0x147C3AED),
            offset: Offset(0, 10),
            blurRadius: 30,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: '1.8',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xCC000000),
                      ),
                    ),
                    TextSpan(
                      text: ' /4L',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'ClashDisplay',
                        color: Color(0x80000000),
                      ),
                    ),
                  ],
                ),
              ),
              HugeIcon(
                icon: HugeIcons.strokeRoundedDroplet,
                size: 19.0,
                color: Color(0x99000000),
                strokeWidth: 2,
              ),
            ],
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: SizedBox(
              height: 12,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFEFF4FF),
                  ),

                  FractionallySizedBox(
                    widthFactor: 0.45,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF6000F0), Color(0xFF973DFA)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Row(
            children: [
              Expanded(
                child: _WaterQuickAddButton(amount: 250, onPressed: () {}),
              ),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: _WaterQuickAddButton(amount: 500, onPressed: () {}),
              ),
            ],
          ),

          Row(
            children: [
              //Todo:need to verify is it a input feild
              Expanded(
                child: TextField(
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    hintText: '500ml',
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: "ClashDisplay",
                    ),
                    filled: true,
                    fillColor: const Color(0xFFFCF8FF),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.smd),

              SizedBox(
                width: 48,
                height: 44,
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFF630ED4),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                  ),
                  child: const HugeIcon(
                    icon: HugeIcons.strokeRoundedPlusSign,
                    size: 14,
                    strokeWidth: 3,
                    color: AppColors.white,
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

class _WaterQuickAddButton extends StatelessWidget {
  final int amount;
  final VoidCallback? onPressed;
  const _WaterQuickAddButton({required this.amount, this.onPressed});
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: const Color(0xFFEDD7FF),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedPlusSign,
            size: 9,
            strokeWidth: 3,
            color: Color(0xFF121C2A),
          ),
          SizedBox(width: AppSpacing.xs),
          Text(
            '${amount}ml',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: "ClashDisplay",
              color: Color(0xFF121C2A),
            ),
          ),
        ],
      ),
    );
  }
}
