import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/shared/widgets/inbody_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/core/utils/icon_mapper.dart';
import 'package:fitnessapp/features/home/data/inbody_mock_data.dart';

class InbodyAnalysisSection extends StatelessWidget {
  const InbodyAnalysisSection({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('INBODY ANALYSIS', style: AppTypography.sectionLabel),
        const SizedBox(height: AppSpacing.md),

        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = ((constraints.maxWidth - AppSpacing.md) / 2).clamp(
              0.0,
              double.infinity,
            );
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: List.generate(inbodyMockData.length, (index) {
                final item = inbodyMockData[index];

                return SizedBox(
                  width: itemWidth,
                  child: InbodyCard(
                    title: item.title,
                    iconWidget: IconMapper.inbodyIcon(index),
                    value: item.value,
                    unit: item.unit,
                    changeValue: "2.1",
                    isPositive: true,
                    progress: 0.65,
                    footerText: "24",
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
