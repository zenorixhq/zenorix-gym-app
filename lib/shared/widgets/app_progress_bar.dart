import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppProgressBar extends StatelessWidget {
  final double progress;

  final Color progressColor;
  final Color backgroundColor;

  final double height;
  final double radius;

  const AppProgressBar({
    super.key,
    required this.progress,
    this.progressColor = AppColors.progressGreen,
    this.backgroundColor = AppColors.surfaceLighter,
    this.height = 14,
    this.radius = 4,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),

      child: SizedBox(
        height: height,

        child: LayoutBuilder(
          builder: (context, constraints) {
            final progressWidth = (constraints.maxWidth * progress).clamp(
              0.0,
              constraints.maxWidth,
            );

            return Stack(
              children: [
                // Background
                Container(
                  width: double.infinity,

                  decoration: BoxDecoration(
                    color: backgroundColor,

                    image: const DecorationImage(
                      image: AssetImage('assets/images/progress_pattern.png'),
                      fit: BoxFit.contain,
                      repeat: ImageRepeat.repeat,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                ),

                // Progress Fill
                Container(
                  width: progressWidth > 3 ? progressWidth - 3 : progressWidth,

                  decoration: BoxDecoration(
                    color: progressColor,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                ),

                // End Indicator
                if (progress > 0 && progress < 1)
                  Positioned(
                    left: progressWidth > 2 ? progressWidth - 2 : 0,

                    child: Container(
                      width: 1.5,
                      height: height,

                      decoration: BoxDecoration(
                        color: progressColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
