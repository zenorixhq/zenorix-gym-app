import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/booking_bottom_sheet.dart';
import 'package:flutter/material.dart';

class GymClassCard extends StatelessWidget {
  final GymClassItem classItem;

  const GymClassCard({super.key, required this.classItem});

  Color _getCategoryColor(String tag) {
    switch (tag.toLowerCase()) {
      case 'hiit':
        return const Color(0xFFEF4444);
      case 'yoga':
        return const Color(0xFF10B981);
      case 'cycling':
        return const Color(0xFF3B82F6);
      case 'boxing':
        return const Color(0xFFF97316);
      case 'strength':
      default:
        return const Color(0xFF7C3AED);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPT = classItem.category.toUpperCase() == 'PT';
    final categoryColor = _getCategoryColor(classItem.categoryTag);
    final capacityPercent = (classItem.bookedCount / classItem.maxCapacity).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(
          color: isPT ? const Color(0xFFC084FC) : const Color(0xFFE2E8F0),
          width: isPT ? 1.5 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            offset: Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  classItem.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPT
                      ? const Color(0xFFF3E8FF)
                      : categoryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Text(
                  isPT ? '1-ON-1 PT' : classItem.categoryTag.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isPT ? const Color(0xFF7E22CE) : categoryColor,
                    fontFamily: 'ClashDisplay',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          Text(
            'Instructor: ${classItem.instructor} • ${classItem.durationMinutes} mins',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            classItem.description,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF475569),
              height: 1.35,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Capacity Bar for Group Classes
          if (!isPT) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.groups_rounded,
                      size: 14,
                      color: classItem.isFillingFast
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${classItem.bookedCount}/${classItem.maxCapacity} Booked',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
                if (classItem.isFillingFast)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                    child: Text(
                      '🔥 Only ${classItem.remainingSpots} left!',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB91C1C),
                      ),
                    ),
                  )
                else
                  Text(
                    '${classItem.remainingSpots} spots available',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.full),
              child: LinearProgressIndicator(
                value: capacityPercent,
                minHeight: 5,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(
                  classItem.isFillingFast
                      ? const Color(0xFFEF4444)
                      : categoryColor,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          Row(
            children: [
              // Intensity chip
              Row(
                children: [
                  const Icon(Icons.flash_on_rounded, size: 14, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 4),
                  Text(
                    classItem.intensity,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: AppSpacing.lg),

              // Calories chip
              Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded, size: 14, color: Color(0xFFEF4444)),
                  const SizedBox(width: 4),
                  Text(
                    classItem.caloriesBurn,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Book Slot Button
              ElevatedButton(
                onPressed: () {
                  BookingBottomSheet.show(context: context, classItem: classItem);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPT ? const Color(0xFF7C3AED) : const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
                child: Text(
                  isPT ? 'Book PT' : 'Reserve Spot',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
