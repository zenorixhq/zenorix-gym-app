import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/core/utils/icon_mapper.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/shared/widgets/inbody_card.dart';
import 'package:flutter/material.dart';

class InbodyAnalysisSection extends StatelessWidget {
  const InbodyAnalysisSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<InBodyRecord>(
      valueListenable: InbodyService.latestRecordNotifier,
      builder: (context, record, _) {
        // Baseline starting metrics
        const double startingFat = 24.0;
        const double startingMuscle = 35.0;
        const double startingWater = 60.0;
        const double startingSkeletal = 33.0;

        // 1. Body Fat Diff & Arrow
        final fatDiff = (record.bodyFatPercent - startingFat).abs();
        final bool isFatHigher = record.bodyFatPercent > startingFat;
        // User rule: depreciating arrow if lower than starting, increasing arrow if higher
        final bool fatTrendingUp = isFatHigher;
        final bool fatIsGood = !isFatHigher; // Lower or equal fat is green/positive

        // Fat progress towards target (18%)
        final fatProgressRange = (startingFat - record.targetBodyFat).abs();
        final fatProgress = fatProgressRange > 0
            ? (1.0 - ((record.bodyFatPercent - record.targetBodyFat) / fatProgressRange)).clamp(0.05, 1.0)
            : 0.7;

        // 2. Muscle Mass Diff & Arrow
        final muscleDiff = (record.muscleMass - startingMuscle).abs();
        final bool muscleTrendingUp = record.muscleMass >= startingMuscle;
        final bool muscleIsGood = record.muscleMass >= startingMuscle;
        final muscleProgress = (record.muscleMass / record.targetMuscle).clamp(0.05, 1.0);

        // 3. Water Content Diff & Arrow
        final waterDiff = (record.waterContent - startingWater).abs();
        final bool waterTrendingUp = record.waterContent >= startingWater;
        final bool waterIsGood = record.waterContent >= 50.0;
        final waterProgress = (record.waterContent / 100.0).clamp(0.05, 1.0);

        // 4. Skeletal Mass Diff & Arrow
        final skeletalDiff = (record.skeletalMass - startingSkeletal).abs();
        final bool skeletalTrendingUp = record.skeletalMass >= startingSkeletal;
        final bool skeletalIsGood = record.skeletalMass >= startingSkeletal;
        final skeletalProgress = (record.skeletalMass / 45.0).clamp(0.05, 1.0);

        final items = [
          {
            'title': 'Body Fat',
            'value': record.bodyFatPercent.toStringAsFixed(1),
            'unit': '%',
            'iconIndex': 0,
            'change': fatDiff.toStringAsFixed(1),
            'isTrendingUp': fatTrendingUp, // false when lower -> displays depreciating arrow!
            'isPositive': fatIsGood,
            'progress': fatProgress,
            'footer': '24',
          },
          {
            'title': 'Muscle Mass',
            'value': record.muscleMass.toStringAsFixed(1),
            'unit': 'kg',
            'iconIndex': 1,
            'change': muscleDiff.toStringAsFixed(1),
            'isTrendingUp': muscleTrendingUp,
            'isPositive': muscleIsGood,
            'progress': muscleProgress,
            'footer': '35',
          },
          {
            'title': 'Water Content',
            'value': record.waterContent.toStringAsFixed(1),
            'unit': '%',
            'iconIndex': 2,
            'change': waterDiff.toStringAsFixed(1),
            'isTrendingUp': waterTrendingUp,
            'isPositive': waterIsGood,
            'progress': waterProgress,
            'footer': '60',
          },
          {
            'title': 'Skeletal Mass',
            'value': record.skeletalMass.toStringAsFixed(1),
            'unit': 'kg',
            'iconIndex': 3,
            'change': skeletalDiff.toStringAsFixed(1),
            'isTrendingUp': skeletalTrendingUp,
            'isPositive': skeletalIsGood,
            'progress': skeletalProgress,
            'footer': '33',
          },
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('INBODY ANALYSIS', style: AppTypography.sectionLabel),
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = ((constraints.maxWidth - AppSpacing.md) / 2)
                    .clamp(0.0, double.infinity);
                return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: List.generate(items.length, (index) {
                    final item = items[index];

                    return SizedBox(
                      width: itemWidth,
                      child: InbodyCard(
                        title: item['title'] as String,
                        iconWidget: IconMapper.inbodyIcon(item['iconIndex'] as int),
                        value: item['value'] as String,
                        unit: item['unit'] as String,
                        changeValue: item['change'] as String,
                        isTrendingUp: item['isTrendingUp'] as bool,
                        isPositive: item['isPositive'] as bool,
                        progress: item['progress'] as double,
                        footerText: item['footer'] as String,
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
