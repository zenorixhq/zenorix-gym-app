import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/profile_header.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/booking_bottom_sheet.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/gym_class_card.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/trainer_stat_card.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/upcoming_bookings_section.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class TrainerDetailsScreen extends StatefulWidget {
  const TrainerDetailsScreen({super.key});

  @override
  State<TrainerDetailsScreen> createState() => _TrainerDetailsScreenState();
}

class _TrainerDetailsScreenState extends State<TrainerDetailsScreen> {
  @override
  void initState() {
    super.initState();
    BookingService.fetchMyBookings();
  }

  @override
  Widget build(BuildContext context) {
    final ptGeorgia = availableGymClasses.firstWhere(
      (c) => c.id == 'pt-georgia',
      orElse: () => availableGymClasses.first,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.black,
            size: 24,
          ),
        ),
        title: Text(
          'Trainer & Classes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.black.withValues(alpha: 0.8),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xxl,
            children: [
              // Trainer Profile Header
              const ProfileHeader(
                imageUrl:
                    'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=400&q=80',
                name: 'Georgia',
                email: 'georgia@fitness.com',
                phone: '+91 9876543210',
                badgeText: 'Strength & Conditioning',
                badgeIcon: Icons.fitness_center,
                showEditButton: false,
              ),

              // Trainer Stats Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
                childAspectRatio: 1.15,
                children: const [
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedFire,
                    title: 'EXPERIENCE',
                    value: '6+ years',
                  ),
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedBodyPartMuscle,
                    title: 'SPECIALIZATION',
                    value: 'Strength & Conditioning',
                  ),
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedTarget02,
                    title: 'TRAINING FOCUS',
                    value: 'Muscle Growth',
                  ),
                  TrainerStatCard(
                    icon: HugeIcons.strokeRoundedFileEmpty02,
                    title: 'CERTIFICATION',
                    value: 'Certified PT (ACE)',
                  ),
                ],
              ),

              // Book 1-on-1 PT Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    BookingBottomSheet.show(
                      context: context,
                      classItem: ptGeorgia,
                    );
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 20),
                  label: const Text(
                    'Book 1-on-1 PT with Georgia',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'ClashDisplay',
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                  ),
                ),
              ),

              // Active / Upcoming Bookings Section
              const UpcomingBookingsSection(),

              // Class Schedule Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gym Class Schedule',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Reserve your slot in upcoming coach-led group sessions',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Classes List
                  Column(
                    spacing: AppSpacing.md,
                    children: availableGymClasses.map((gymClass) {
                      return GymClassCard(classItem: gymClass);
                    }).toList(),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
