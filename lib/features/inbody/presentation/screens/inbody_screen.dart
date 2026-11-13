import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/goal_physique_section.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/inbody_analysis_section.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/log_inbody_dialog.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class InbodyScreen extends StatefulWidget {
  const InbodyScreen({super.key});

  @override
  State<InbodyScreen> createState() => _InbodyScreenState();
}

class _InbodyScreenState extends State<InbodyScreen> {
  @override
  void initState() {
    super.initState();
    InbodyService.fetchLatestInBody();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => LogInbodyDialog.show(context),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: AppColors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.full),
        ),
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedActivity03,
          size: 18,
          color: AppColors.white,
        ),
        label: const Text(
          'Log Scan',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            fontFamily: 'ClashDisplay',
            color: AppColors.white,
          ),
        ),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InbodyAnalysisSection(),
              SizedBox(height: AppSpacing.xl),
              GoalPhysiqueSection(),
              SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
