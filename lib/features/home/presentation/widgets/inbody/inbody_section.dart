import 'package:fitnessapp/features/home/data/inbody_mock_data.dart';
import 'package:fitnessapp/core/widgets/inbody_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/core/theme/app_text_styles.dart';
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
        const Text('INBODY OVERVIEW', style: AppTextStyles.sectionLabel),
        const SizedBox(height: 12),

        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = ((constraints.maxWidth - 12) / 2).clamp(
              0.0,
              double.infinity,
            );
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(inbodyMockData.length, (index) {
                final item = inbodyMockData[index];

                return SizedBox(
                  width: itemWidth,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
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
