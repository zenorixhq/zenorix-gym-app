import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/booking_bottom_sheet.dart';
import 'package:flutter/material.dart';

class GymClassCard extends StatelessWidget {
  final GymClassItem classItem;

  const GymClassCard({super.key, required this.classItem});

  @override
  Widget build(BuildContext context) {
    final isPT = classItem.category.toUpperCase() == 'PT';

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
                  color: isPT ? const Color(0xFFF3E8FF) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
                child: Text(
                  isPT ? '1-ON-1 PT' : 'GROUP CLASS',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isPT ? const Color(0xFF7E22CE) : const Color(0xFF475569),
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
                child: const Text(
                  'Book Slot',
                  style: TextStyle(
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
