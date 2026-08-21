import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class WeeklyCalendarSection extends StatefulWidget {
  final List<double> progress; // 7 values (Sun → Sat)
  final Function(int index)? onTap;

  const WeeklyCalendarSection({super.key, required this.progress, this.onTap});

  @override
  State<WeeklyCalendarSection> createState() => _WeeklyCalendarSectionState();
}

class _WeeklyCalendarSectionState extends State<WeeklyCalendarSection> {
  final List<String> days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  late DateTime startOfWeek;
  late int todayIndex;

  @override
  void initState() {
    super.initState();
    _calculateWeek();
  }

  void _calculateWeek() {
    final now = DateTime.now();
    final diffToSunday = now.weekday % 7;

    startOfWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: diffToSunday));

    todayIndex = diffToSunday;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final date = startOfWeek.add(Duration(days: index));
        final isToday = index == todayIndex;
        final progress = widget.progress[index];

        return GestureDetector(
          onTap: () => widget.onTap?.call(index),
          child: Column(
            children: [
              // ACTIVE BOX (covers letter + date)
              Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.smd, horizontal: 5),
                decoration: BoxDecoration(
                  color: isToday ? Colors.grey[200] : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Column(
                  children: [
                    // DAY LETTER
                    Text(
                      days[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isToday ? Colors.orange : AppColors.textMuted,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xs),

                    // DATE + PROGRESS
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // PROGRESS ONLY FOR NON-TODAY
                        if (!isToday)
                          SizedBox(
                            height: 38,
                            width: 38,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 1.5,
                              backgroundColor: Colors.grey[100],
                              valueColor: const AlwaysStoppedAnimation(
                                AppColors.blue,
                              ),
                            ),
                          ),
                        if (isToday)
                          Container(
                            height: 38,
                            width: 38,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                        // DATE NUMBER
                        SizedBox(
                          height: 32,
                          width: 32,
                          child: Center(
                            child: Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isToday
                                    ? Colors.orange
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
