import 'dart:math';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:flutter/material.dart';

class CoachSessionDialog extends StatelessWidget {
  final int sessionIndex;
  final CoachSession session;
  final String clientName;

  const CoachSessionDialog({
    super.key,
    required this.sessionIndex,
    required this.session,
    required this.clientName,
  });

  static Future<void> show(
    BuildContext context, {
    required int sessionIndex,
    required CoachSession session,
    required String clientName,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => CoachSessionDialog(
        sessionIndex: sessionIndex,
        session: session,
        clientName: clientName,
      ),
    );
  }

  bool get _isPostedSession =>
      session.customPlan == null ||
      session.id.startsWith('class_') ||
      session.id.startsWith('pt_') ||
      session.id.startsWith('admin_sess_');

  GymClassItem? _findMatchedClass(List<GymClassItem> classes) {
    final rawClassId = session.id.startsWith('class_')
        ? session.id.substring('class_'.length)
        : (session.id.startsWith('pt_') ? session.id.substring('pt_'.length) : session.id);
    for (final c in classes) {
      if (c.id == rawClassId) return c;
    }
    final titleLower = session.title.trim().toLowerCase();
    for (final c in classes) {
      if (titleLower.isNotEmpty &&
          c.title.trim().toLowerCase() == titleLower &&
          c.time == session.time) {
        return c;
      }
    }
    return null;
  }

  Widget _buildPostedSessionSummary() {
    return ValueListenableBuilder<List<GymClassItem>>(
      valueListenable: GymClassesService.classesNotifier,
      builder: (context, classes, _) {
        return ValueListenableBuilder<List<BookingModel>>(
          valueListenable: BookingService.myBookingsNotifier,
          builder: (context, bookings, _) {
            final matched = _findMatchedClass(classes);
            final title = session.title.isNotEmpty
                ? session.title
                : (matched?.title ?? session.type);
            final isPt = session.id.startsWith('pt_') ||
                session.type.toLowerCase().contains('pt');
            final titleLower = title.trim().toLowerCase();

            final liveBookings = bookings.where((b) {
              if (!b.isConfirmed) return false;
              final sameTitle = b.title.trim().toLowerCase() == titleLower;
              final sameDate = session.date.isEmpty ||
                  '${b.bookingDate.year}-${b.bookingDate.month.toString().padLeft(2, '0')}-${b.bookingDate.day.toString().padLeft(2, '0')}' ==
                      session.date;
              return sameTitle && sameDate;
            }).length;

            final attendees = GymClassesService.attendeesForClass(title);
            final int maxCap = isPt ? 1 : (matched?.maxCapacity ?? 15);
            final int bookedCount = isPt
                ? max(1, liveBookings)
                : max(matched?.bookedCount ?? 0, max(liveBookings, attendees.length));

            final workoutType = matched != null
                ? '${matched.categoryTag} · ${matched.intensity}'
                : session.type;
            final calories = matched?.caloriesBurn ?? '450–600 kcal';
            final infoText = (matched != null && matched.description.trim().isNotEmpty)
                ? matched.description.trim()
                : (isPt
                    ? '1-on-1 PT session with $clientName.'
                    : 'Scheduled ${session.type} coached by ${session.instructor ?? 'Coach'}.');

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${session.time} · ${session.duration} · ${isPt ? clientName : session.type}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE8E6EE)),
                const SizedBox(height: 12),
                _infoTile(
                  icon: Icons.groups_rounded,
                  label: 'MEMBERS BOOKED (LIVE)',
                  value: '$bookedCount / $maxCap members booked',
                  color: const Color(0xFF7C3AED),
                ),
                if (attendees.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: attendees
                        .map((name) => Chip(
                              label: Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              backgroundColor: const Color(0xFFEDE9FE),
                              visualDensity: VisualDensity.compact,
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 10),
                _infoTile(
                  icon: Icons.fitness_center_rounded,
                  label: 'WORKOUT TYPE',
                  value: workoutType,
                  color: const Color(0xFF0F172A),
                ),
                const SizedBox(height: 10),
                _infoTile(
                  icon: Icons.local_fire_department_rounded,
                  label: 'ESTIMATED CALORIES',
                  value: calories,
                  color: const Color(0xFFEA580C),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    infoText,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEBF2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = session.customPlan ??
        CoachStudioService.templatePlans[session.memberIndex.clamp(0, 2)];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1EAFA),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                    child: Text(
                      'SESSION · ${session.status.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64419D),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Posted session live summary OR 1-on-1 custom workout plan
              if (_isPostedSession)
                Flexible(
                  child: SingleChildScrollView(
                    child: _buildPostedSessionSummary(),
                  ),
                )
              else ...[
                // Title & details
                Text(
                  plan.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${session.time} · ${session.duration} · $clientName',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE8E6EE)),
                const SizedBox(height: 8),

                // Exercises List
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: plan.exercises.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F0F5)),
                    itemBuilder: (context, i) {
                      final ex = plan.exercises[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF3E8FF),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF7C3AED),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ex.target,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  if (ex.cue.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Coach cue · ${ex.cue}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontStyle: FontStyle.italic,
                                        color: Color(0xFF694698),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Action button based on status
              if (session.isCompleted)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded, color: Color(0xFF15803D), size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Session completed',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF15803D),
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await CoachStudioService.advanceSession(sessionIndex);
                      if (context.mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: session.isInProgress
                          ? const Color(0xFF10B981)
                          : const Color(0xFF683AD1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      session.isInProgress ? 'Finish session' : 'Start session',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
