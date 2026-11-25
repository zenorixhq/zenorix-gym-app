import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/nutrition/services/water_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class WaterIntakeCard extends StatefulWidget {
  const WaterIntakeCard({super.key});

  @override
  State<WaterIntakeCard> createState() => _WaterIntakeCardState();
}

class _WaterIntakeCardState extends State<WaterIntakeCard> {
  final TextEditingController _customAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WaterService.fetchTodayWater();
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  void _addCustomAmount() async {
    final text = _customAmountController.text.trim();
    final amount = int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), ''));
    if (amount != null && amount > 0) {
      final prev = WaterService.todayWaterMl;
      await WaterService.addWater(amount);
      final current = WaterService.todayWaterMl;

      _customAmountController.clear();
      FocusScope.of(context).unfocus();
      _showAddedSnack('$amount ml added!');

      _checkWaterMilestones(prev, current);
    }
  }

  void _checkWaterMilestones(int prev, int current) {
    if (!mounted) return;
    final target = WaterService.dailyTargetMl;

    if (prev < 2000 && current >= 2000) {
      AchievementNotificationService.notifyWaterMaster(context);
    }
    if (prev < target && current >= target) {
      AchievementNotificationService.notifyDailyHydrationGoal(context, target);
    }
  }

  void _showAddedSnack(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.water_drop, color: Color(0xFF67E8F9), size: 18),
            const SizedBox(width: 8),
            Text(
              message,
              style: const TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E1B4B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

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
      child: ValueListenableBuilder<int>(
        valueListenable: WaterService.dailyTargetMlNotifier,
        builder: (context, targetMl, _) {
          return ValueListenableBuilder<int>(
            valueListenable: WaterService.todayWaterMlNotifier,
            builder: (context, todayMl, _) {
              final currentLiters = (todayMl / 1000).toStringAsFixed(1);
              final targetLiters = (targetMl % 1000 == 0)
                  ? '${targetMl ~/ 1000}L'
                  : '${(targetMl / 1000).toStringAsFixed(1)}L';
              final widthFactor = (targetMl > 0 ? todayMl / targetMl : 0.0).clamp(0.0, 1.0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: currentLiters,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                                color: Color(0xCC000000),
                              ),
                            ),
                            TextSpan(
                              text: ' /$targetLiters',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'ClashDisplay',
                                color: Color(0x80000000),
                              ),
                            ),
                          ],
                        ),
                      ),
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedDroplet,
                    size: 19.0,
                    color: Color(0x99000000),
                    strokeWidth: 2,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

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
                      AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        widthFactor: widthFactor,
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

              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: _WaterQuickAddButton(
                      amount: 250,
                      onPressed: () async {
                        final prev = WaterService.todayWaterMl;
                        await WaterService.addWater(250);
                        final current = WaterService.todayWaterMl;
                        _showAddedSnack('+250ml added!');
                        _checkWaterMilestones(prev, current);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.smd),
                  Expanded(
                    child: _WaterQuickAddButton(
                      amount: 500,
                      onPressed: () async {
                        final prev = WaterService.todayWaterMl;
                        await WaterService.addWater(500);
                        final current = WaterService.todayWaterMl;
                        _showAddedSnack('+500ml added!');
                        _checkWaterMilestones(prev, current);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customAmountController,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: false,
                      ),
                      onSubmitted: (_) => _addCustomAmount(),
                      decoration: InputDecoration(
                        hintText: 'e.g. 350ml',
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
                          borderSide: const BorderSide(
                            color: Color(0xFF7C3AED),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.smd),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: TextButton(
                      onPressed: _addCustomAmount,
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF630ED4),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                      ),
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedPlusSign,
                        size: 16,
                        strokeWidth: 3,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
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
          const HugeIcon(
            icon: HugeIcons.strokeRoundedPlusSign,
            size: 9,
            strokeWidth: 3,
            color: Color(0xFF121C2A),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '${amount}ml',
            style: const TextStyle(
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
