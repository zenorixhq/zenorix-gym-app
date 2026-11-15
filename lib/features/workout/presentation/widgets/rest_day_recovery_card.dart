import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/nutrition/services/water_service.dart';
import 'package:fitnessapp/features/workout/services/recovery_schedule_service.dart';
import 'package:flutter/material.dart';

class RestDayRecoveryCard extends StatelessWidget {
  const RestDayRecoveryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: RecoveryScheduleService.selectedDateNotifier,
      builder: (context, selectedDate, _) {
        return ValueListenableBuilder<Set<String>>(
          valueListenable: RecoveryScheduleService.restDatesNotifier,
          builder: (context, restDays, _) {
            final isRestDay = RecoveryScheduleService.isRestDay(selectedDate);

            if (!isRestDay) {
              return _buildTrainingDayBanner(context, selectedDate);
            }

            return _buildRestDayActiveCard(context, selectedDate);
          },
        );
      },
    );
  }

  /// Banner when current day is a scheduled training day
  Widget _buildTrainingDayBanner(BuildContext context, DateTime selectedDate) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: const Text('🏋️', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Training Day Active',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Need time off to recover?',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          InkWell(
            onTap: () => RecoveryScheduleService.toggleRestDay(selectedDate),
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(AppRadii.full),
                border: Border.all(color: const Color(0xFFDDD6FE)),
              ),
              child: const Row(
                children: [
                  Text('💤', style: TextStyle(fontSize: 12)),
                  SizedBox(width: 4),
                  Text(
                    'Mark Rest Day',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6D28D9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Full rich active recovery card when rest day is scheduled
  Widget _buildRestDayActiveCard(BuildContext context, DateTime selectedDate) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1E1B4B), // Deep Indigo
            Color(0xFF311042), // Rich Plum
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF311042).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  border: Border.all(
                    color: const Color(0xFF34D399).withValues(alpha: 0.5),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('💤', style: TextStyle(fontSize: 11)),
                    SizedBox(width: 4),
                    Text(
                      'REST & RECOVERY ACTIVE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFF6EE7B7),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => RecoveryScheduleService.toggleRestDay(selectedDate),
                borderRadius: BorderRadius.circular(AppRadii.full),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.fitness_center_rounded,
                          size: 11, color: Colors.white70),
                      SizedBox(width: 4),
                      Text(
                        'Switch to Workout',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          const Text(
            'Muscle Repair & Growth Phase',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Hypertrophy happens during deep rest. Complete your recovery protocols below to optimize repair.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFCBD5E1),
              height: 1.35,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Recovery Protocols Checklist
          ValueListenableBuilder<Set<String>>(
            valueListenable:
                RecoveryScheduleService.completedProtocolsNotifier,
            builder: (context, completed, _) {
              return Column(
                children: RecoveryScheduleService.recoveryProtocols.map((p) {
                  final isDone = completed.contains(p.id);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDone
                          ? const Color(0xFF059669).withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color: isDone
                            ? const Color(0xFF34D399).withValues(alpha: 0.4)
                            : Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () =>
                              RecoveryScheduleService.toggleProtocol(p.id),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDone
                                  ? const Color(0xFF059669)
                                  : Colors.white.withValues(alpha: 0.1),
                              border: Border.all(
                                color: isDone
                                    ? const Color(0xFF34D399)
                                    : Colors.white38,
                              ),
                            ),
                            child: isDone
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(p.icon, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isDone
                                            ? const Color(0xFF6EE7B7)
                                            : Colors.white,
                                        decoration: isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.sm),
                                    ),
                                    child: Text(
                                      p.duration,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                p.benefit,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (p.id == 'hydration') ...[
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () async {
                              await WaterService.addWater(500);
                              RecoveryScheduleService.toggleProtocol(p.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Added +500ml water to hydration tracker! 💧'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF38BDF8)
                                    .withValues(alpha: 0.25),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.sm),
                                border: Border.all(
                                  color: const Color(0xFF38BDF8),
                                ),
                              ),
                              child: const Text(
                                '+500ml',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFBAE6FD),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
