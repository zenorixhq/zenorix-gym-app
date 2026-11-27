import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/progressive_overload_badge.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';

class ExerciseProgressionModal extends StatefulWidget {
  final String exerciseTitle;

  const ExerciseProgressionModal({
    super.key,
    required this.exerciseTitle,
  });

  static Future<void> show(BuildContext context, String exerciseTitle) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExerciseProgressionModal(exerciseTitle: exerciseTitle),
    );
  }

  @override
  State<ExerciseProgressionModal> createState() =>
      _ExerciseProgressionModalState();
}

class _ExerciseProgressionModalState extends State<ExerciseProgressionModal> {
  late ExerciseProgression _progression;

  @override
  void initState() {
    super.initState();
    _loadProgression();
  }

  void _loadProgression() {
    _progression =
        ProgressiveOverloadService.getProgression(widget.exerciseTitle);
  }

  void _adjustWeight(double delta) {
    final newWeight = (_progression.currentWeight + delta).clamp(2.5, 300.0);
    ProgressiveOverloadService.updateWeight(
      widget.exerciseTitle,
      newWeight,
      newReps: _progression.currentReps,
    );
    setState(() {
      _loadProgression();
    });
  }

  void _adjustReps(int delta) {
    final newReps = (_progression.currentReps + delta).clamp(1, 50);
    ProgressiveOverloadService.updateWeight(
      widget.exerciseTitle,
      _progression.currentWeight,
      newReps: newReps,
    );
    setState(() {
      _loadProgression();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _progression;
    final isOverload = p.isOverload;
    final isRegression = p.isRegression;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.xxl),
          topRight: Radius.circular(AppRadii.xxl),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top drag bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Title and close
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'PROGRESSIVE OVERLOAD',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: !p.hasProgression
                                    ? const Color(0xFFF1F5F9)
                                    : (isOverload
                                        ? const Color(0xFFECFDF5)
                                        : isRegression
                                            ? const Color(0xFFFEF2F2)
                                            : const Color(0xFFF1F5F9)),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                              ),
                              child: Text(
                                !p.hasProgression
                                    ? 'BASELINE 🎯'
                                    : (isOverload
                                        ? 'ACTIVE ↗'
                                        : isRegression
                                            ? 'DELOAD ↘'
                                            : 'MAINTAINED ='),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: !p.hasProgression
                                      ? const Color(0xFF64748B)
                                      : (isOverload
                                          ? const Color(0xFF059669)
                                          : isRegression
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFF64748B)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.exerciseTitle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Lift Comparison Hero Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1E1B4B),
                      const Color(0xFF311042),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Previous Lift
                        _SessionLiftColumn(
                          label: 'PREVIOUS SESSION',
                          weight: p.previousWeight,
                          reps: p.previousReps,
                          estimated1RM: p.previous1RM,
                          isTarget: false,
                          isBaseline: !p.hasProgression,
                        ),

                        // Delta indicator icon
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: !p.hasProgression
                                    ? const Color(0xFF64748B).withValues(alpha: 0.25)
                                    : (isOverload
                                        ? const Color(0xFF059669).withValues(alpha: 0.25)
                                        : const Color(0xFF64748B).withValues(alpha: 0.25)),
                              ),
                              child: Icon(
                                !p.hasProgression
                                    ? Icons.flag_rounded
                                    : (isOverload
                                        ? Icons.arrow_forward_rounded
                                        : Icons.compare_arrows_rounded),
                                color: !p.hasProgression
                                    ? const Color(0xFFA78BFA)
                                    : (isOverload
                                        ? const Color(0xFF34D399)
                                        : Colors.white70),
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (p.hasProgression)
                              ProgressiveOverloadBadge(
                                progression: p,
                                compact: true,
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(AppRadii.full),
                                ),
                                child: const Text(
                                  'Baseline',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white70,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        // Current Target
                        _SessionLiftColumn(
                          label: 'CURRENT TARGET',
                          weight: p.currentWeight,
                          reps: p.currentReps,
                          estimated1RM: p.current1RM,
                          isTarget: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Interactive Micro-Loading Adjuster
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'QUICK WEIGHT ADJUSTMENT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        Text(
                          '${p.currentWeight % 1 == 0 ? p.currentWeight.toStringAsFixed(0) : p.currentWeight.toStringAsFixed(1)} kg × ${p.currentReps} reps',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF7C3AED),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _MicroAdjustButton(
                          label: '-5 kg',
                          onTap: () => _adjustWeight(-5.0),
                        ),
                        const SizedBox(width: 8),
                        _MicroAdjustButton(
                          label: '-2.5 kg',
                          onTap: () => _adjustWeight(-2.5),
                        ),
                        const SizedBox(width: 8),
                        _MicroAdjustButton(
                          label: '+2.5 kg',
                          isPositive: true,
                          onTap: () => _adjustWeight(2.5),
                        ),
                        const SizedBox(width: 8),
                        _MicroAdjustButton(
                          label: '+5 kg',
                          isPositive: true,
                          onTap: () => _adjustWeight(5.0),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text(
                          'Reps:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _RepButton(
                          label: '-1 rep',
                          onTap: () => _adjustReps(-1),
                        ),
                        const SizedBox(width: 8),
                        _RepButton(
                          label: '+1 rep',
                          onTap: () => _adjustReps(1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Estimated 1RM Stat Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(color: const Color(0xFFDDD6FE)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: const Icon(
                        Icons.fitness_center_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${p.current1RM.toStringAsFixed(1)} kg',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                  color: Color(0xFF4C1D95),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Est. 1 Rep Max',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6D28D9),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.previous1RM > 0
                                ? '${(p.current1RM - p.previous1RM) >= 0 ? "+" : ""}${(p.current1RM - p.previous1RM).toStringAsFixed(1)} kg vs previous 1RM (${p.previous1RM.toStringAsFixed(1)} kg)'
                                : 'Calculated via Epley formula: w × (1 + r/30)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Session History Log
              const Text(
                'HISTORICAL SESSIONS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textDarkMuted,
                ),
              ),
              const SizedBox(height: 8),

              if (p.history.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: const Center(
                    child: Text(
                      'No prior session recorded. Complete this workout to establish your baseline!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                )
              else
                ...p.history.reversed.map((record) {
                final formattedDate = _formatRecordDate(record.date);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF7C3AED),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${record.weight.toStringAsFixed(1)} kg × ${record.reps} reps',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'ClashDisplay',
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE9FE),
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Text(
                          '1RM: ${record.estimated1RM.toStringAsFixed(1)}k',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6D28D9),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: AppSpacing.xl),

              // Done button
              ProActionButton(
                text: 'Apply & Close',
                onTap: () => Navigator.of(context).pop(),
                fontSize: 15,
                radius: AppRadii.lg,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatRecordDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inHours < 12) return 'Today (Current)';
    if (diff.inDays < 2) return 'Yesterday';
    if (diff.inDays <= 7) return '${diff.inDays} days ago';
    if (diff.inDays <= 14) return '2 weeks ago';
    if (diff.inDays <= 21) return '3 weeks ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _SessionLiftColumn extends StatelessWidget {
  final String label;
  final double weight;
  final int reps;
  final double estimated1RM;
  final bool isTarget;
  final bool isBaseline;

  const _SessionLiftColumn({
    required this.label,
    required this.weight,
    required this.reps,
    required this.estimated1RM,
    required this.isTarget,
    this.isBaseline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isTarget ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: isTarget ? const Color(0xFFA78BFA) : const Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 4),
        if (isBaseline || weight <= 0) ...[
          const Text(
            '—',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: Colors.white60,
            ),
          ),
          const Text(
            'Initial Lift',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white60,
            ),
          ),
        ] else ...[
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: weight % 1 == 0
                      ? weight.toStringAsFixed(0)
                      : weight.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: Colors.white,
                  ),
                ),
                const TextSpan(
                  text: ' kg',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$reps reps',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isTarget ? const Color(0xFF34D399) : Colors.white60,
            ),
          ),
        ],
      ],
    );
  }
}

class _MicroAdjustButton extends StatelessWidget {
  final String label;
  final bool isPositive;
  final VoidCallback onTap;

  const _MicroAdjustButton({
    required this.label,
    this.isPositive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isPositive
                ? const Color(0xFFECFDF5)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(
              color: isPositive
                  ? const Color(0xFFA7F3D0)
                  : const Color(0xFFCBD5E1),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: isPositive
                  ? const Color(0xFF059669)
                  : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }
}

class _RepButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RepButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFEDE9FE),
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(color: const Color(0xFFDDD6FE)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF6D28D9),
          ),
        ),
      ),
    );
  }
}
