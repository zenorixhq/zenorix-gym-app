import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_session_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:flutter/material.dart';

class CoachAlertsDialog extends StatelessWidget {
  const CoachAlertsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (ctx) => const CoachAlertsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Session Reminders',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<List<CoachSession>>(
                valueListenable: CoachStudioService.sessionsNotifier,
                builder: (context, sessions, _) {
                  final pending = sessions.where((s) => !s.isCompleted).toList();
                  final members = CoachStudioService.membersNotifier.value;

                  if (pending.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'You have completed all sessions scheduled for today!',
                              style: TextStyle(fontSize: 13, color: Color(0xFF16A34A), fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: pending.map((s) {
                      final sIdx = sessions.indexOf(s);
                      final clientName = s.clientName.isNotEmpty
                          ? s.clientName
                          : (s.memberIndex == 2
                              ? 'Group Class (8 booked)'
                              : members.firstWhere((m) => m.id == s.memberIndex, orElse: () => members.first).name);
                      final planTitle = s.title.isNotEmpty
                          ? s.title
                          : (s.customPlan?.title ??
                              CoachStudioService.templatePlans[s.memberIndex.clamp(0, 2)].title);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            CoachSessionDialog.show(
                              context,
                              sessionIndex: sIdx,
                              session: s,
                              clientName: clientName,
                            );
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  s.time,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        planTitle,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                                      ),
                                      Text(
                                        '$clientName · ${s.duration}',
                                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1EAFA),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    s.type,
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64419D)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
