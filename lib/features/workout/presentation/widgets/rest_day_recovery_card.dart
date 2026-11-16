import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/services/recovery_schedule_service.dart';
import 'package:flutter/material.dart';

class RestDayRecoveryCard extends StatelessWidget {
  const RestDayRecoveryCard({super.key});

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime d) {
    final dayName = _weekdays[d.weekday - 1];
    final monthName = _months[d.month - 1];
    return '$dayName, ${d.day} $monthName';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: RecoveryScheduleService.selectedDateNotifier,
      builder: (context, selectedDate, _) {
        return ValueListenableBuilder<Set<String>>(
          valueListenable: RecoveryScheduleService.restDatesNotifier,
          builder: (context, restDays, _) {
            final isRestDay = RecoveryScheduleService.isRestDay(selectedDate);
            final dateLabel = _formatDate(selectedDate);

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: isRestDay
                    ? const Color(0xFFFBF8FF)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(
                  color: isRestDay
                      ? const Color(0xFFDDD6FE)
                      : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: isRestDay
                              ? const Color(0xFFEDE9FE)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Text(
                          isRestDay ? '💤' : '🏋️',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateLabel,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'ClashDisplay',
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            isRestDay
                                ? 'Scheduled Recovery Day'
                                : 'Scheduled Training Day',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isRestDay
                                  ? const Color(0xFF7C3AED)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () =>
                        RecoveryScheduleService.toggleRestDay(selectedDate),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isRestDay
                            ? const Color(0xFFEDE9FE)
                            : const Color(0xFF7C3AED),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        border: Border.all(
                          color: isRestDay
                              ? const Color(0xFFC4B5FD)
                              : const Color(0xFF7C3AED),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isRestDay
                                ? Icons.fitness_center_rounded
                                : Icons.bedtime_rounded,
                            size: 13,
                            color: isRestDay
                                ? const Color(0xFF6D28D9)
                                : Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isRestDay ? 'Set Training Day' : 'Mark Rest Day',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: isRestDay
                                  ? const Color(0xFF6D28D9)
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
