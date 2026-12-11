import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:go_router/go_router.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/goal_physique_section.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/inbody_ai_summary_card.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/inbody_analysis_section.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/inbody_complete_report_section.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/log_inbody_dialog.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class InbodyScreen extends StatefulWidget {
  const InbodyScreen({super.key});

  @override
  State<InbodyScreen> createState() => _InbodyScreenState();
}

class _InbodyScreenState extends State<InbodyScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    InbodyService.fetchLatestInBody();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _checkInbodyMilestones(BuildContext context) {
    if (!mounted) return;
    final targetContext =
        AppRoutes.rootNavigatorKey.currentContext ?? context;
    final cur = InbodyService.current;

    // 1. Always celebrate logging the machine scan (+350 XP)
    AchievementNotificationService.notifyInbodyScan(
      targetContext,
      weight: cur.weight,
      bodyFat: cur.bodyFatPercent,
    );

    // 2. Also register Pioneer badge
    AchievementNotificationService.notifyInbodyPioneer(targetContext);

    // 3. If target body fat is achieved / beaten (+500 XP)
    if (cur.bodyFatPercent <= cur.targetBodyFat) {
      AchievementNotificationService.notifyBodyFatGoal(
        targetContext,
        targetFat: cur.targetBodyFat,
        actualFat: cur.bodyFatPercent,
      );
    }

    // 4. If target weight is achieved (+400 XP)
    if ((cur.weight - cur.targetWeight).abs() <= 0.5) {
      AchievementNotificationService.notifyPhysiqueGoal(
        targetContext,
        message:
            'Goal Achieved! You reached your target weight of ${cur.weight.toStringAsFixed(1)}kg!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and quick log button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'InBody',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                      Text(
                        'Composition & Physique Goals',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  ProActionButton(
                    icon: HugeIcons.strokeRoundedActivity03,
                    text: 'Log Scan',
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 8,
                    ),
                    onTap: () async {
                      final logged = await LogInbodyDialog.show(context);
                      if (logged == true && context.mounted) {
                        _checkInbodyMilestones(context);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const InbodyAnalysisSection(),
              const SizedBox(height: AppSpacing.xl),
              const InBodyAiSummaryCard(),
              const SizedBox(height: AppSpacing.xl),
              const InBodyCompleteReportSection(),
              const SizedBox(height: AppSpacing.xl),
              const GoalPhysiqueSection(),
              const SizedBox(height: AppSpacing.xl),
              _buildProgressPhotosBanner(context),
              const SizedBox(height: AppSpacing.xl),

              // Bottom secondary action button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final logged = await LogInbodyDialog.show(context);
                    if (logged == true && context.mounted) {
                      _checkInbodyMilestones(context);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7C3AED),
                    side: const BorderSide(color: Color(0xFFDDD6FE)),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                  ),
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedActivity03,
                    size: 18,
                    color: Color(0xFF7C3AED),
                  ),
                  label: const Text(
                    'Record New Machine Scan',
                    style: TextStyle(
                      fontFamily: 'ClashDisplay',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressPhotosBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: const Icon(
                  Icons.photo_camera_front_rounded,
                  color: Color(0xFF2563EB),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress Photos Vault',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Before/After slider & private visual transformation',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_rounded, size: 10, color: Color(0xFF7C3AED)),
                    SizedBox(width: 3),
                    Text(
                      'ENCRYPTED',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6D28D9),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Action button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.progressPhotos),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
                side: const BorderSide(color: Color(0xFFBFDBFE)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
              icon: const Icon(Icons.compare_arrows_rounded, size: 18),
              label: const Text(
                'Open Before & After Slider',
                style: TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
