import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/workout/services/recovery_schedule_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';

class WeeklyCalendar extends StatefulWidget {
  const WeeklyCalendar({super.key});

  @override
  State<WeeklyCalendar> createState() => _WeeklyCalendarState();
}

class _WeeklyCalendarState extends State<WeeklyCalendar> {
  late int selectedIndex;
  late final List<DateTime> weekDates;
  static const List<String> _dayNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: 3));
    // End on the 2nd Sunday (or next Sunday if today is Sunday)
    final daysToFirstSunday = (7 - today.weekday) % 7;
    final daysToTargetSunday =
        today.weekday == DateTime.sunday ? 7 : daysToFirstSunday + 7;
    final end = today.add(Duration(days: daysToTargetSunday));
    final totalDays = end.difference(start).inDays + 1;
    weekDates = List.generate(totalDays, (i) => start.add(Duration(days: i)));
    selectedIndex = 3;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      RecoveryScheduleService.selectedDateNotifier.value = now;
      NutritionService.setSelectedDate(now);
    });
  }

  double _calculateProgress(DateTime dayDate) {
    // 1. Check if workout completed on this day
    final hasWorkout = WorkoutService.recentWorkoutsNotifier.value.any((w) {
      final rawDt = DateTime.tryParse(w['created_at']?.toString() ?? '');
      final dt = rawDt?.toLocal();
      return dt != null &&
          dt.year == dayDate.year &&
          dt.month == dayDate.month &&
          dt.day == dayDate.day;
    });

    if (hasWorkout) return 1.0;

    // 2. Check if meals logged on this day
    final hasMeals = NutritionService.mealLogsNotifier.value.any((m) {
      final rawDt = DateTime.tryParse(m['created_at']?.toString() ?? '');
      final dt = rawDt?.toLocal();
      return dt != null &&
          dt.year == dayDate.year &&
          dt.month == dayDate.month &&
          dt.day == dayDate.day;
    });

    if (hasMeals) return 0.65;

    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        RecoveryScheduleService.restDatesNotifier,
        WorkoutService.recentWorkoutsNotifier,
        NutritionService.mealLogsNotifier,
      ]),
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / 7;
            return SizedBox(
              height: 68,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: weekDates.length,
                itemExtent: itemWidth,
                itemBuilder: (context, index) {
                  final dayDate = weekDates[index];
                  final dayName = _dayNames[dayDate.weekday - 1];
                  final isRestDay = RecoveryScheduleService.isRestDay(dayDate);
                  final progress = isRestDay ? 0.0 : _calculateProgress(dayDate);

                  return WeeklyDayItem(
                    dayName: dayName,
                    date: dayDate.day,
                    progress: progress,
                    isRestDay: isRestDay,
                    isSelected: selectedIndex == index,
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                      RecoveryScheduleService.selectedDateNotifier.value =
                          dayDate;
                      NutritionService.setSelectedDate(dayDate);
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class WeeklyDayItem extends StatelessWidget {
  final String dayName;
  final int date;
  final double progress;
  final bool isRestDay;
  final bool isSelected;
  final VoidCallback? onTap;

  const WeeklyDayItem({
    super.key,
    required this.dayName,
    required this.date,
    required this.progress,
    this.isRestDay = false,
    required this.isSelected,
    this.onTap,
  });

  bool get hasValue => progress > 0;

  bool get isCompleted => progress >= 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DayLabel(label: dayName, hasValue: hasValue, isSelected: isSelected),

          const SizedBox(height: 8),

          _ProgressDate(
            date: date,
            progress: progress,
            isCompleted: isCompleted,
            isRestDay: isRestDay,
          ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  final String label;
  final bool hasValue;
  final bool isSelected;

  const _DayLabel({
    required this.label,
    required this.hasValue,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.textPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isSelected
              ? AppColors.white
              : hasValue
              ? AppColors.textPrimary
              : const Color(0xFFBDBDBD),
        ),
      ),
    );
  }
}

class _ProgressDate extends StatelessWidget {
  final int date;
  final double progress;
  final bool isCompleted;
  final bool isRestDay;

  const _ProgressDate({
    required this.date,
    required this.progress,
    required this.isCompleted,
    this.isRestDay = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasProgress = progress > 0;

    return SizedBox(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _ProgressRing(progress: progress, isRestDay: isRestDay),

          Text(
            '$date',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isRestDay
                  ? const Color(0xFF6D28D9)
                  : isCompleted
                      ? const Color(0xFF166534)
                      : hasProgress
                          ? AppColors.textPrimary
                          : const Color(0xFFBDBDBD),
              fontFamily: "ClashDisplay",
            ),
          ),

          if (isRestDay)
            const Positioned(bottom: -4, child: _RestBadge())
          else if (isCompleted)
            const Positioned(bottom: -3, child: _CompletionBadge()),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final double progress;
  final bool isRestDay;

  const _ProgressRing({required this.progress, this.isRestDay = false});

  bool get isCompleted => progress >= 1.0;

  bool get hasProgress => progress > 0 && progress < 1.0;

  @override
  Widget build(BuildContext context) {
    if (isRestDay) {
      return Container(
        width: 42.5,
        height: 42.5,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF5F3FF),
          border: Border.all(color: const Color(0xFFA78BFA), width: 2.5),
        ),
      );
    }

    if (isCompleted) {
      return Container(
        width: 42.5,
        height: 42.5,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF0FDF4),
          border: Border.all(color: const Color(0xFF22C55E), width: 3),
        ),
      );
    }

    if (hasProgress) {
      return SizedBox(
        width: 42.5,
        height: 42.5,
        child: CircularProgressIndicator(
          value: progress,
          strokeWidth: 3,
          backgroundColor: AppColors.divider,
          valueColor: const AlwaysStoppedAnimation(AppColors.notificationDot),
        ),
      );
    }

    return Container(
      width: 42.5,
      height: 42.5,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        border: Border.all(color: AppColors.divider, width: 3),
      ),
    );
  }
}

class _RestBadge extends StatelessWidget {
  const _RestBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF7C3AED),
      ),
      child: const Text('💤', style: TextStyle(fontSize: 7)),
    );
  }
}

class _CompletionBadge extends StatelessWidget {
  const _CompletionBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 13,
      height: 13,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF16A34A),
      ),
      child: const Icon(Icons.star, size: 7, color: AppColors.greenBorder),
    );
  }
}

class WeeklyDayData {
  final String dayName;
  final int date;
  final double progress;

  const WeeklyDayData({
    required this.dayName,
    required this.date,
    required this.progress,
  });
}
