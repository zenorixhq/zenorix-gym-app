import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/core/utils/icon_mapper.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/shared/widgets/inbody_card.dart';
import 'package:flutter/material.dart';

class InbodySection extends StatelessWidget {
  final VoidCallback onNavigateToInbody;
  const InbodySection({super.key, required this.onNavigateToInbody});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<InBodyRecord>(
      valueListenable: InbodyService.latestRecordNotifier,
      builder: (context, record, _) {
        final items = [
          {'title': 'Body Fat', 'value': record.bodyFatPercent.toStringAsFixed(1), 'unit': '%'},
          {'title': 'muscle mass', 'value': record.muscleMass.toStringAsFixed(1), 'unit': 'kg'},
          {'title': 'water content', 'value': record.waterContent.toStringAsFixed(1), 'unit': '%'},
          {'title': 'skeletal mass', 'value': record.skeletalMass.toStringAsFixed(1), 'unit': 'kg'},
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'INBODY OVERVIEW',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                fontFamily: 'Satoshi',
                color: Color(0xFF777777),
                letterSpacing: 0.8,
              ),
            ),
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
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        onTap: onNavigateToInbody,
                        child: InbodyCard(
                          title: item['title']!,
                          iconWidget: IconMapper.inbodyIcon(index),
                          value: item['value']!,
                          unit: item['unit']!,
                        ),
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
