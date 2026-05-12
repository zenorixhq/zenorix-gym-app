import 'dart:ui';
import 'package:fitnessapp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TodaysWorkoutSection extends StatelessWidget {
  const TodaysWorkoutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),

            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0x4DFFFFFF),
                Color(0xCCF8FAFF),
                Color(0xE6F5F8FF),
                Color(0x33FFFFFF),
              ],
              stops: const [0.11, 0.32, 0.49, 0.76],
            ),

            border: Border.all(width: 0.5, color: Colors.white24),
          ),

          child: Stack(
            children: [
              Positioned.fill(
                child: SvgPicture.asset(
                  'assets/images/line.svg',
                  fit: BoxFit.cover,
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(
                  left: 12,
                  // right: 12,
                  bottom: 12,
                ),

                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),

                          Text(
                            'today’s workout plan'.toUpperCase(),
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Start your Upper Body Workout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'ClashDisplay',
                              color: AppColors.pinkDark,
                            ),
                          ),

                          const SizedBox(height: 12),

                          ElevatedButton.icon(
                            onPressed: () {},

                            icon: const Icon(
                              Icons.play_circle_fill_outlined,
                              size: 18,
                            ),

                            label: const Text(
                              'Begin Workout',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'ClashDisplay',
                              ),
                            ),

                            style: ElevatedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              backgroundColor: AppColors.pinkDark,

                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),

                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // const SizedBox(width: 16),
                    Image.asset(
                      'assets/images/dumbell.png',
                      height: 140,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
