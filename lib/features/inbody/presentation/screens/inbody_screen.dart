import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/goal_physique_section.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/inbody_analysis_section.dart';

class InbodyScreen extends StatelessWidget {
  const InbodyScreen({super.key});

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
              InbodyAnalysisSection(),
              const SizedBox(height: AppSpacing.xl),
              GoalPhysiqueSection(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
