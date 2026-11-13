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
        final items = [
          {
            'title': 'Body Fat',
            'value': record.bodyFatPercent.toStringAsFixed(1),
            'unit': '%',
            'iconIndex': 0,
            'change': '1.4',
            'isPositive': true,
            'progress': (record.bodyFatPercent / 40.0).clamp(0.0, 1.0),
            'footer': '24%',
          },
          {
            'title': 'Muscle Mass',
            'value': record.muscleMass.toStringAsFixed(1),
            'unit': 'kg',
            'iconIndex': 1,
            'change': '0.8',
            'isPositive': true,
            'progress': (record.muscleMass / 50.0).clamp(0.0, 1.0),
            'footer': '35kg',
          },
          {
            'title': 'Water Content',
            'value': record.waterContent.toStringAsFixed(1),
            'unit': '%',
            'iconIndex': 2,
            'change': '0.5',
            'isPositive': true,
            'progress': (record.waterContent / 100.0).clamp(0.0, 1.0),
            'footer': '60%',
          },
          {
            'title': 'Skeletal Mass',
            'value': record.skeletalMass.toStringAsFixed(1),
            'unit': 'kg',
            'iconIndex': 3,
            'change': '0.6',
            'isPositive': true,
            'progress': (record.skeletalMass / 45.0).clamp(0.0, 1.0),
            'footer': '33kg',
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
