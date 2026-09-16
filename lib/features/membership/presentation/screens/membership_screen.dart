import 'package:fitnessapp/features/membership/presentation/widgets/billing_period_selector.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/membership_header.dart';
import 'package:fitnessapp/features/membership/presentation/widgets/membership_plan_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  BillingPeriod selectedPeriod = BillingPeriod.monthly;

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            spacing: AppSpacing.xl,
            children: [
              MembershipHeader(),
              BillingPeriodSelector(
                selectedPeriod: selectedPeriod,
                onChanged: (period) {
                  setState(() {
                    selectedPeriod = period;
                  });
                },
              ),
              MembershipPlanCard(
                title: 'Basic',
                amount: '₹499',
                period: 'month',
                features: [
                  'Workout Plans',
                  'Nutrition Tracking',
                  'Basic Body Analysis',
                ],
                buttonText: '',
                variant: MembershipPlanVariant.current,
              ),
              MembershipPlanCard(
                title: 'Pro',
                amount: '₹999',
                period: 'month',
                features: [
                  'Workout Plans',
                  'Nutrition Tracking',
                  'Advanced Body Analysis',
                  'AI Fitness Guidance',
                  'Smart Watch Integration',
                ],
                buttonText: 'Upgrade to Pro',
                variant: MembershipPlanVariant.mostPopular,
                onPressed: () {},
              ),
              MembershipPlanCard(
                title: 'Elite',
                amount: '₹1,499',
                period: 'month',
                features: [
                  'Workout Plans',
                  'Nutrition Tracking',
                  'Basic Body Analysis',
                ],
                buttonText: 'Upgrade to Basic',
                variant: MembershipPlanVariant.standard,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
