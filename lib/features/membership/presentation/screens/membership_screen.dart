import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/billing_period_selector.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/membership_header.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/membership_plan_card.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fitnessapp/features/membership/services/payment_service.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  BillingPeriod selectedPeriod = BillingPeriod.monthly;
  String? _upgradingTier;

  @override
  void initState() {
    super.initState();
    final period = MembershipService.currentBillingPeriod;
    if (period == 'yearly') {
      selectedPeriod = BillingPeriod.yearly;
    } else if (period == 'quarterly') {
      selectedPeriod = BillingPeriod.quarterly;
    } else {
      selectedPeriod = BillingPeriod.monthly;
    }
  }

  Future<void> _handleUpgrade(String targetTier) async {
    if (_upgradingTier != null) return;
    setState(() {
      _upgradingTier = targetTier;
    });

    final periodStr = selectedPeriod == BillingPeriod.yearly
        ? 'yearly'
        : (selectedPeriod == BillingPeriod.quarterly ? 'quarterly' : 'monthly');

    final result = await PaymentService.startMembershipCheckout(
      targetTier: targetTier,
      billingPeriod: periodStr,
    );

    if (!mounted) return;

    setState(() {
      _upgradingTier = null;
    });

    if (result.isSuccess) {
      MembershipService.currentTierNotifier.value = targetTier.toLowerCase();
      MembershipService.currentBillingPeriodNotifier.value = periodStr;
      setState(() {});

      final tierName = MembershipService.tierDisplayName(targetTier);
      final paymentMsg = result.amountInRupees != null && result.amountInRupees! > 0
          ? 'Payment of ₹${result.amountInRupees} verified (ID: ${result.paymentId}). You are now an active $tierName!'
          : 'You are now an active $tierName.';

      if (targetTier.toLowerCase() == 'elite') {
        await AchievementNotificationService.notifyEliteTier(context);
      } else {
        await ActionSuccessToast.show(
          context: context,
          imageAsset: 'assets/images/proIcon.png',
          title: targetTier == 'basic' ? 'Plan Updated!' : 'Payment Successful!',
          message: paymentMsg,
          badgeText:
              targetTier == 'basic' ? 'PLAN SWITCH' : 'RAZORPAY TEST • VERIFIED',
          buttonText: 'Awesome!',
        );
      }
    } else if (result.isDismissed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment checkout cancelled.'),
          duration: Duration(seconds: 2),
        ),
      );
    } else if (result.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment error: ${result.errorMessage}'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.black,
            size: 24,
          ),
        ),
        title: Text(
          'Membership',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.black.withValues(alpha: 0.8),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ValueListenableBuilder<String>(
          valueListenable: MembershipService.currentTierNotifier,
          builder: (context, activeTier, _) {
            final isBasicCurrent = activeTier == 'basic';
            final isProCurrent = activeTier == 'pro';
            final isEliteCurrent = activeTier == 'elite';

            // Dynamic pricing based on billing period
            String basicAmount = '₹499';
            String proAmount = '₹999';
            String eliteAmount = '₹1,499';
            String periodLabel = 'month';

            if (selectedPeriod == BillingPeriod.quarterly) {
              basicAmount = '₹1,270';
              proAmount = '₹2,549';
              eliteAmount = '₹3,820';
              periodLabel = 'quarter';
            } else if (selectedPeriod == BillingPeriod.yearly) {
              basicAmount = '₹4,190';
              proAmount = '₹8,390';
              eliteAmount = '₹12,590';
              periodLabel = 'year';
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                spacing: AppSpacing.xl,
                children: [
                  const MembershipHeader(),
                  BillingPeriodSelector(
                    selectedPeriod: selectedPeriod,
                    onChanged: (period) {
                      setState(() {
                        selectedPeriod = period;
                      });
                    },
                  ),

                  // Basic Plan Card
                  MembershipPlanCard(
                    title: 'Basic',
                    amount: basicAmount,
                    period: periodLabel,
                    features: const [
                      'Workout Plans & History',
                      'Live Nutrition & Calorie Tracking',
                      'Basic Body Weight & Measurements',
                    ],
                    buttonText: isBasicCurrent ? 'Current Plan' : 'Switch to Basic',
                    isCurrent: isBasicCurrent,
                    variant: isBasicCurrent
                        ? MembershipPlanVariant.current
                        : MembershipPlanVariant.standard,
                    isLoading: _upgradingTier == 'basic',
                    onPressed: isBasicCurrent
                        ? null
                        : () => _handleUpgrade('basic'),
                  ),

                  // Pro Plan Card
                  MembershipPlanCard(
                    title: 'Pro',
                    amount: proAmount,
                    period: periodLabel,
                    features: const [
                      'Everything in Basic',
                      'Advanced InBody Composition Tracking',
                      'AI Fitness Guidance',
                      'Smart Watch Integration',
                      'Custom Workout Builder',
                    ],
                    buttonText: isProCurrent
                        ? 'Current Plan'
                        : (isEliteCurrent ? 'Switch to Pro' : 'Upgrade to Pro'),
                    isCurrent: isProCurrent,
                    variant: MembershipPlanVariant.mostPopular,
                    isLoading: _upgradingTier == 'pro',
                    onPressed: isProCurrent
                        ? null
                        : () => _handleUpgrade('pro'),
                  ),

                  // Elite Plan Card
                  MembershipPlanCard(
                    title: 'Elite',
                    amount: eliteAmount,
                    period: periodLabel,
                    features: const [
                      'Everything in Pro',
                      '1-on-1 Dedicated Personal Trainer',
                      'Custom Macro & Nutritionist Plan',
                      'VIP Gym & Spa Locker Access',
                      'Priority Support 24/7',
                    ],
                    buttonText: isEliteCurrent ? 'Current Plan' : 'Upgrade to Elite',
                    isCurrent: isEliteCurrent,
                    variant: isEliteCurrent
                        ? MembershipPlanVariant.current
                        : MembershipPlanVariant.standard,
                    isLoading: _upgradingTier == 'elite',
                    onPressed: isEliteCurrent
                        ? null
                        : () => _handleUpgrade('elite'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
