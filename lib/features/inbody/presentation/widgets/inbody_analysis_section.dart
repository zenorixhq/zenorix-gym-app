import 'package:fitnessapp/core/widgets/inbody_card.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/core/theme/app_text_styles.dart';
import 'package:fitnessapp/core/utils/icon_mapper.dart';
import 'package:fitnessapp/features/home/data/inbody_mock_data.dart';

class InbodyAnalysisSection extends StatelessWidget {
  const InbodyAnalysisSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'inBody analysis'.toUpperCase(),
          style: AppTextStyles.sectionLabel,
        ),
        const SizedBox(height: 12),

        GridView.builder(
          itemCount: inbodyMockData.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,

            childAspectRatio: 1, /////////////////////////////////////////////
          ),
          itemBuilder: (context, index) {
            final item = inbodyMockData[index];
            return InbodyCard(
              title: item.title,
              iconWidget: IconMapper.inbodyIcon(index),
              value: item.value,
              unit: item.unit,
              changeValue: "2.1",
              isPositive: true,
              progress: 0.65,
              footerText: "24",
            );
          },
        ),
      ],
    );
  }
}
