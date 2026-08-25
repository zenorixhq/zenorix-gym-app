import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class WeeklyCalendarSection extends StatefulWidget {
  const WeeklyCalendarSection({super.key});

  @override
  State<WeeklyCalendarSection> createState() => _WeeklyCalendarSectionState();
}

class _WeeklyCalendarSectionState extends State<WeeklyCalendarSection> {
  int selectedIndex = 3;

  final List<WeeklyDayData> week = [
    WeeklyDayData(dayName: 'Sun', date: 27, progress: 1.0),
    WeeklyDayData(dayName: 'Mon', date: 28, progress: 0.65),
    WeeklyDayData(dayName: 'Tue', date: 29, progress: 1.0),
    WeeklyDayData(dayName: 'Wed', date: 30, progress: 0.0),
    WeeklyDayData(dayName: 'Thu', date: 31, progress: 0.0),
    WeeklyDayData(dayName: 'Fri', date: 1, progress: 0.0),
    WeeklyDayData(dayName: 'Sat', date: 2, progress: 0.0),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(week.length, (index) {
        final day = week[index];

        return Expanded(
          child: WeeklyDayItem(
            dayName: day.dayName,
            date: day.date,
            progress: day.progress,
            isSelected: selectedIndex == index,
            onTap: () {
              setState(() {
                selectedIndex = index;
              });
            },
          ),
        );
      }),
    );
  }
}

class WeeklyDayItem extends StatelessWidget {
  final String dayName;
  final int date;
  final double progress;
  final bool isSelected;
  final VoidCallback? onTap;

  const WeeklyDayItem({
    super.key,
    required this.dayName,
    required this.date,
    required this.progress,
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

  const _ProgressDate({
    required this.date,
    required this.progress,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasProgress = progress > 0;

    return SizedBox(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _ProgressRing(progress: progress),

          Text(
            '$date',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isCompleted
                  ? Color(0xFF166534)
                  : hasProgress
                  ? AppColors.textPrimary
                  : Color(0xFFBDBDBD),
              fontFamily: "ClashDisplay",
            ),
          ),

          if (isCompleted)
            const Positioned(bottom: -3, child: _CompletionBadge()),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final double progress;

  const _ProgressRing({required this.progress});

  bool get isCompleted => progress >= 1.0;

  bool get hasProgress => progress > 0 && progress < 1.0;

  @override
  Widget build(BuildContext context) {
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
