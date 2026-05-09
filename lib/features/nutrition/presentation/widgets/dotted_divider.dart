import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class DottedDivider extends StatelessWidget {
  final int dashCount;
  final double dashHeight;
  final double dashSpacing;
  final Color color;

  const DottedDivider({
    super.key,
    this.dashCount = 40,
    this.dashHeight = 1,
    this.dashSpacing = 2,
    this.color = AppColors.divider,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        dashCount,
        (index) => Expanded(
          child: Container(
            height: dashHeight,

            margin: EdgeInsets.symmetric(horizontal: dashSpacing),

            color: color,
          ),
        ),
      ),
    );
  }
}
