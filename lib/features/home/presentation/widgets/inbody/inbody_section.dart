import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/home/data/inbody_mock_data.dart';
import 'package:fitnessapp/shared/widgets/inbody_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/core/utils/icon_mapper.dart';

class InbodySection extends StatelessWidget {
  final VoidCallback onNavigateToInbody;
  const InbodySection({super.key, required this.onNavigateToInbody});

  @override
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('INBODY OVERVIEW', style: AppTypography.sectionLabel),
        const SizedBox(height: AppSpacing.md),

        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = ((constraints.maxWidth - AppSpacing.md) / 2)
                .clamp(0.0, double.infinity);
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: List.generate(inbodyMockData.length, (index) {
                final item = inbodyMockData[index];

                return SizedBox(
                  width: itemWidth,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    onTap: onNavigateToInbody,
                    child: InbodyCard(
                      title: item.title,
                      iconWidget: IconMapper.inbodyIcon(index),
                      value: item.value,
                      unit: item.unit,
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}
