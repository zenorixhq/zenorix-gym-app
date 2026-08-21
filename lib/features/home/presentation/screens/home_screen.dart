import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/home/data/mock_user.dart';
import 'package:fitnessapp/features/home/presentation/widgets/home_header.dart';
import 'package:fitnessapp/features/home/presentation/widgets/inbody/inbody_section.dart';
import 'package:fitnessapp/features/home/presentation/widgets/nutrition_overview_section.dart';
import 'package:fitnessapp/features/home/presentation/widgets/todays_workout_section.dart';
import 'package:fitnessapp/features/home/presentation/widgets/upgrade_pro_card.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToInbody;
  final VoidCallback onNavigateToNutrition;
  const HomeScreen({
    super.key,
    required this.onNavigateToInbody,
    required this.onNavigateToNutrition,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool hasNotification = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                hasNotification: hasNotification,
                userName: mockUser.userName,
                profileImage: mockUser.profileImage,
              ),
              const SizedBox(height: AppSpacing.xl),
              InbodySection(onNavigateToInbody: widget.onNavigateToInbody),
              const SizedBox(height: AppSpacing.xl),
              TodaysWorkoutSection(),
              const SizedBox(height: AppSpacing.xl),
              NutritionOverviewSection(
                onNavigateToNutrition: widget.onNavigateToNutrition,
              ),
              const SizedBox(height: AppSpacing.xl),
              UpgradeProCard(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
