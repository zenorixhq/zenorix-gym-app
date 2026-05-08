import 'package:fitnessapp/features/home/data/inbody_mock_data.dart';
import 'package:fitnessapp/core/widgets/inbody_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/core/theme/app_text_styles.dart';
import 'package:fitnessapp/core/utils/icon_mapper.dart';

class InbodySection extends StatelessWidget {
  final VoidCallback onNavigateToInbody;
  const InbodySection({super.key, required this.onNavigateToInbody});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('INBODY OVERVIEW', style: AppTextStyles.sectionLabel),
        const SizedBox(height: 12),

        GridView.builder(
          itemCount: inbodyMockData.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,

            childAspectRatio: 2,
          ),
          itemBuilder: (context, index) {
            final item = inbodyMockData[index];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onNavigateToInbody,
              child: InbodyCard(
                title: item.title,
                iconWidget: IconMapper.inbodyIcon(index),
                value: item.value,
                unit: item.unit,
              ),
            );
          },
        ),
      ],
    );
  }
}
