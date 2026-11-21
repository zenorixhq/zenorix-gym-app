import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/trainer_chat_screen.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';

class UpcomingBookingsSection extends StatelessWidget {
  const UpcomingBookingsSection({super.key});

  String _formatDateShort(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today · ${date.day} ${months[date.month - 1]}';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year && date.month == tomorrow.month && date.day == tomorrow.day) {
      return 'Tomorrow · ${date.day} ${months[date.month - 1]}';
    }
    return '${date.day} ${months[date.month - 1]}';
  }

  TrainerProfile _findTrainer(String instructorName) {
    return gymTrainers.firstWhere(
      (t) =>
          instructorName.toLowerCase().contains(t.shortName.toLowerCase()) ||
          t.name.toLowerCase().contains(instructorName.toLowerCase()),
      orElse: () => gymTrainers.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<BookingModel>>(
      valueListenable: BookingService.myBookingsNotifier,
      builder: (context, allBookings, _) {
        final activeBookings =
            allBookings.where((b) => b.isConfirmed).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'My Bookings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: activeBookings.isNotEmpty
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  child: Text(
                    '${activeBookings.length} ACTIVE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: activeBookings.isNotEmpty
                          ? const Color(0xFF16A34A)
                          : const Color(0xFF64748B),
                      fontFamily: 'ClashDisplay',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            if (activeBookings.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 28,
                      color: Color(0xFF94A3B8),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'No Upcoming Bookings',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF334155),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Book a 1-on-1 personal session or join a group class below.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: activeBookings.map((booking) {
                  final trainer = _findTrainer(booking.instructor);

                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(
                        color: const Color(0xFFC084FC).withValues(alpha: 0.5),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.03),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Left Calendar date icon box
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: const Icon(
                            Icons.event_available_rounded,
                            color: Color(0xFF7C3AED),
                            size: 22,
                          ),
                        ),

                        const SizedBox(width: AppSpacing.md),

                        // Title & time details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ClashDisplay',
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_formatDateShort(booking.bookingDate)} • ${booking.timeSlot}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                'Coach: ${booking.instructor}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF7C3AED),
                                ),
                              ),
                              if (booking.notes != null &&
                                  booking.notes!.trim().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Note: ${booking.notes}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontStyle: FontStyle.italic,
                                      color: Color(0xFF475569),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Chat with Coach Button
                        IconButton(
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 20,
                            color: Color(0xFF7C3AED),
                          ),
                          tooltip: 'Chat with ${booking.instructor}',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    TrainerChatScreen(trainer: trainer),
                              ),
                            );
                          },
                        ),

                        // Cancel action button
                        IconButton(
                          icon: const Icon(
                            Icons.cancel_outlined,
                            size: 20,
                            color: Color(0xFF94A3B8),
                          ),
                          tooltip: 'Cancel booking',
                          onPressed: () {
                            ConfirmationDialog.show(
                              context: context,
                              imagePath: 'assets/images/toast/logout.png',
                              title: 'Cancel Booking?',
                              description:
                                  'Are you sure you want to cancel your ${booking.title} slot on ${_formatDateShort(booking.bookingDate)} at ${booking.timeSlot}?',
                              primaryButtonText: 'Keep Slot',
                              secondaryButtonText: 'Yes, Cancel',
                              onPrimary: () {},
                              onSecondary: () async {
                                if (booking.id != null) {
                                  await BookingService.cancelBooking(booking.id!);
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }
}
