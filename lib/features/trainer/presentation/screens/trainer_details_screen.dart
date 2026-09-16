import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_header.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/trainer_stat_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class TrainerDetailsScreen extends StatelessWidget {
  const TrainerDetailsScreen({super.key});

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
          'Trainer',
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
            spacing: AppSpacing.xxl,
            children: [
              ProfileHeader(
                imageUrl: 'https://i.pravatar.cc/300?img=12',
                name: 'Georgia',
                email: 'georgia@fitness.com',
                phone: '+91 9876543210',
                badgeText: "Strength & Conditioning",
                badgeIcon: Icons.fitness_center,
                showEditButton: false,
              ),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
                childAspectRatio: 1.15,
                children: const [
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedFire,
                    title: 'EXPERIENCE',
                    value: '6+ years',
                  ),
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedBodyPartMuscle,
                    title: 'SPECIALIZATION',
                    value: 'Strength & Conditionig',
                  ),
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedTarget02,
                    title: 'TRAINING FOCUS',
                    value: 'Muscle Growth',
                  ),
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedFileEmpty02,
                    title: 'Muscle Growth',
                    value: 'Certified PT (ACE)',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
