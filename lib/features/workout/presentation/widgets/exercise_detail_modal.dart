import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_progression_modal.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class ExerciseDetailModal extends StatefulWidget {
  final WorkoutExercise exercise;
  final bool isCoachAssigned;

  const ExerciseDetailModal({
    super.key,
    required this.exercise,
    this.isCoachAssigned = false,
  });

  static Future<void> show(
    BuildContext context,
    WorkoutExercise exercise, {
    bool isCoachAssigned = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExerciseDetailModal(
        exercise: exercise,
        isCoachAssigned: isCoachAssigned,
      ),
    );
  }

  @override
  State<ExerciseDetailModal> createState() => _ExerciseDetailModalState();
}

class _ExerciseDetailModalState extends State<ExerciseDetailModal> {
  int _selectedTab = 0; // 0: Overview, 1: Technique
  bool _isExecutionExpanded = false;
  bool _isMistakesExpanded = false;
  bool _isAddingToPlan = false;
  bool _justAddedToPlan = false;

  @override
  Widget build(BuildContext context) {
    // Resolve full master exercise data if custom or partially populated
    final masterEx = WorkoutLibraryService.allExercises
        .cast<WorkoutExercise?>()
        .firstWhere(
          (e) =>
              e!.title.toLowerCase().trim() ==
              widget.exercise.title.toLowerCase().trim(),
          orElse: () => null,
        );

    final ex = masterEx != null
        ? widget.exercise.copyWith(
            setupSteps: widget.exercise.setupSteps.isNotEmpty
                ? widget.exercise.setupSteps
                : masterEx.setupSteps,
            executionSteps: widget.exercise.executionSteps.isNotEmpty
                ? widget.exercise.executionSteps
                : masterEx.executionSteps,
            commonMistakes: widget.exercise.commonMistakes.isNotEmpty
                ? widget.exercise.commonMistakes
                : masterEx.commonMistakes,
            proTip: widget.exercise.proTip.isNotEmpty
                ? widget.exercise.proTip
                : masterEx.proTip,
            equipment: widget.exercise.equipment.isNotEmpty
                ? widget.exercise.equipment
                : masterEx.equipment,
          )
        : widget.exercise;

    final isCoachAssigned = widget.isCoachAssigned ||
        widget.exercise.category == 'Coach Prescribed' ||
        widget.exercise.recommendedWeight.toLowerCase().contains('coach');

    return ValueListenableBuilder<Map<String, ExerciseProgression>>(
      valueListenable: ProgressiveOverloadService.progressionsNotifier,
      builder: (context, _, _) {
        // Resolve effective weight if custom coach plan or upcoming workouts has set an updated weight
        String effectiveWeight = widget.exercise.recommendedWeight;
        final members = CoachStudioService.membersNotifier.value;
        if (isCoachAssigned && members.isNotEmpty && members[0].customPlan != null) {
          final customEx = members[0].customPlan!.exercises.firstWhere(
            (ce) =>
                ce.name.toLowerCase().trim() == widget.exercise.title.toLowerCase().trim() ||
                widget.exercise.title.toLowerCase().contains(ce.name.toLowerCase()) ||
                ce.name.toLowerCase().contains(widget.exercise.title.toLowerCase()),
            orElse: () => const CoachExercise(name: '', target: '', weight: ''),
          );
          if (customEx.weight.trim().isNotEmpty && customEx.weight.trim().toLowerCase() != 'bodyweight') {
            effectiveWeight = customEx.weight.toLowerCase().contains('kg')
                ? customEx.weight.trim()
                : '${customEx.weight.trim()} kg Recommended';
          }
        } else if (isCoachAssigned && members.isNotEmpty && members[0].upcomingWorkouts.isNotEmpty) {
          final upcomingMatch = members[0].upcomingWorkouts.firstWhere(
            (uw) =>
                uw.name.toLowerCase().trim() == widget.exercise.title.toLowerCase().trim() ||
                widget.exercise.title.toLowerCase().contains(uw.name.toLowerCase()),
            orElse: () => const CoachUpcomingWorkout(name: '', date: '', sets: '', reps: '', weight: ''),
          );
          if (upcomingMatch.weight.trim().isNotEmpty && upcomingMatch.weight.trim().toLowerCase() != 'bodyweight') {
            effectiveWeight = upcomingMatch.weight.toLowerCase().contains('kg')
                ? upcomingMatch.weight.trim()
                : '${upcomingMatch.weight.trim()} kg Recommended';
          }
        }

        final rawSetsStr = ex.sets.replaceAll(RegExp(r'[^0-9/]'), '').split('/').last.trim();
        final defaultSets = int.tryParse(rawSetsStr) ?? 3;
        final rawRepsStr = ex.reps.replaceAll(RegExp(r'[^0-9]'), '').trim();
        final defaultReps = int.tryParse(rawRepsStr) ?? 10;
        final defaultWeight = double.tryParse(effectiveWeight.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

        final progression = ProgressiveOverloadService.getProgression(
          ex.title,
          targetWeight: defaultWeight > 0 ? defaultWeight : null,
          targetSets: defaultSets,
          targetReps: defaultReps,
          preferExisting: !isCoachAssigned,
        );

        final hasUserOverride = !isCoachAssigned &&
            ProgressiveOverloadService.hasCustomTarget(ex.title);

        final double displayW = hasUserOverride && progression.currentWeight > 0
            ? progression.currentWeight
            : (defaultWeight > 0 ? defaultWeight : progression.currentWeight);
        final int displayS = hasUserOverride && progression.currentSets > 0
            ? progression.currentSets
            : defaultSets;
        final int displayR = hasUserOverride && progression.currentReps > 0
            ? progression.currentReps
            : defaultReps;

        final displaySet = '1 of $displayS';
        final displayReps = '$displayR';

        return DraggableScrollableSheet(
          initialChildSize: 0.90,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Top Drag Handle & Close Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 14, 4),
                    child: Row(
                      children: [
                        const SizedBox(width: 36),
                        Expanded(
                          child: Center(
                            child: Container(
                              width: 44,
                              height: 4,
                              decoration: BoxDecoration(
                                color: const Color(0xFFCBD5E1),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 22,
                            color: Color(0xFF334155),
                          ),
                          splashRadius: 20,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),

                  // Exercise Title & Subtitle Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex.title,
                            style: const TextStyle(
                              fontFamily: 'ClashDisplay',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${ex.category} · ${ex.difficulty}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // In Technique tab: Tab bar is anchored directly beneath subtitle
                  if (_selectedTab == 1) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildTabBar(),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Scrollable Tab View Content
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        if (_selectedTab == 0) ...[
                          // =================== OVERVIEW TAB ===================
                          _buildOverviewContent(
                            context,
                            ex,
                            progression,
                            displaySet,
                            displayReps,
                            isCoachAssigned,
                            displayW,
                            displayS,
                            displayR,
                          ),
                        ] else ...[
                          // =================== TECHNIQUE TAB ===================
                          _buildTechniqueContent(ex),
                        ],
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // Bottom Sticky Action Bar: Add to Plan + Log Workout
                  Builder(
                    builder: (context) {
                      final now = DateTime.now();
                      final todayStr =
                          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                      final currentMember = members.isNotEmpty
                          ? members.firstWhere((m) => m.id == 0,
                              orElse: () => members.first)
                          : null;
                      final alreadyInPlanToday = _justAddedToPlan ||
                          (currentMember?.upcomingWorkouts.any((u) =>
                                  u.name.toLowerCase().trim() ==
                                      ex.title.toLowerCase().trim() &&
                                  (u.date.isEmpty || u.date == todayStr)) ??
                              false);

                      return Container(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, -3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!isCoachAssigned && _justAddedToPlan) ...[
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: const Color(0xFFA7F3D0)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded,
                                        size: 16, color: Color(0xFF059669)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Added "${ex.title}" to your Upcoming Plans!',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            isCoachAssigned
                                ? Row(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: OutlinedButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(
                                                color: Color(0xFFE2E8F0),
                                                width: 1.5),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 15),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                          child: const Text(
                                            'Close',
                                            style: TextStyle(
                                              fontFamily: 'ClashDisplay',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 6,
                                        child: ElevatedButton.icon(
                                          onPressed: () => _openLogWorkoutDialog(
                                            context,
                                            ex,
                                            progression,
                                            displayW,
                                            displayS,
                                            displayR,
                                          ),
                                          icon: const Icon(
                                              Icons.check_circle_outline_rounded,
                                              size: 18),
                                          label: const Text(
                                            'Log Workout',
                                            style: TextStyle(
                                              fontFamily: 'ClashDisplay',
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF4C1D95),
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 15),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: OutlinedButton.icon(
                                          onPressed: (alreadyInPlanToday ||
                                                  _isAddingToPlan)
                                              ? null
                                              : () async {
                                                  setState(() =>
                                                      _isAddingToPlan = true);
                                                  final formattedW = displayW > 0
                                                      ? (displayW % 1 == 0
                                                          ? '${displayW.toInt()}'
                                                          : displayW
                                                              .toStringAsFixed(1))
                                                      : 'Bodyweight';
                                                  await CoachStudioService
                                                      .addUpcomingWorkout(
                                                    memberId: 0,
                                                    name: ex.title,
                                                    date: todayStr,
                                                    sets: '$displayS',
                                                    reps: '$displayR',
                                                    weight: formattedW,
                                                    isCoachPrescribed: false,
                                                    useExplicitTargets: true,
                                                  );
                                                  if (mounted) {
                                                    setState(() {
                                                      _isAddingToPlan = false;
                                                      _justAddedToPlan = true;
                                                    });
                                                  }
                                                },
                                          icon: Icon(
                                            alreadyInPlanToday
                                                ? Icons.check_circle_rounded
                                                : Icons.playlist_add_rounded,
                                            size: 20,
                                            color: alreadyInPlanToday
                                                ? const Color(0xFF059669)
                                                : const Color(0xFF7C3AED),
                                          ),
                                          label: Text(
                                            alreadyInPlanToday
                                                ? 'Added to Plan'
                                                : 'Add to Plan',
                                            style: TextStyle(
                                              fontFamily: 'ClashDisplay',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: alreadyInPlanToday
                                                  ? const Color(0xFF059669)
                                                  : const Color(0xFF7C3AED),
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: alreadyInPlanToday
                                                ? const Color(0xFFECFDF5)
                                                : Colors.white,
                                            disabledBackgroundColor:
                                                const Color(0xFFECFDF5),
                                            side: BorderSide(
                                              color: alreadyInPlanToday
                                                  ? const Color(0xFFA7F3D0)
                                                  : const Color(0xFFDDD6FE),
                                              width: 1.5,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 15),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 6,
                                        child: ElevatedButton.icon(
                                          onPressed: () => _openLogWorkoutDialog(
                                            context,
                                            ex,
                                            progression,
                                            displayW,
                                            displayS,
                                            displayR,
                                          ),
                                          icon: const Icon(
                                              Icons.check_circle_outline_rounded,
                                              size: 18),
                                          label: const Text(
                                            'Log Workout',
                                            style: TextStyle(
                                              fontFamily: 'ClashDisplay',
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF4C1D95),
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 15),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openLogWorkoutDialog(
    BuildContext context,
    WorkoutExercise ex,
    ExerciseProgression progression,
    double weight,
    int sets,
    int reps,
  ) async {
    final weightStr = weight > 0
        ? '${weight % 1 == 0 ? weight.toInt() : weight.toStringAsFixed(1)} kg'
        : 'Bodyweight';
    final estCalories = (sets * 35).clamp(60, 280);
    final estMinutes = (sets * 5).clamp(10, 45);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'LOG WORKOUT SESSION',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ex.title,
              style: const TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w700,
                fontSize: 19,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF5FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE9D5FF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$sets sets × $reps reps @ $weightStr',
                    style: const TextStyle(
                      fontFamily: 'ClashDisplay',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4C1D95),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Est. $estCalories kcal · $estMinutes min',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            if (progression.history.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'RECENT HISTORY',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 6),
              ...progression.history.reversed.take(3).map((rec) {
                final wLabel = rec.weight % 1 == 0
                    ? rec.weight.toInt().toString()
                    : rec.weight.toStringAsFixed(1);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${rec.date.day}/${rec.date.month}/${rec.date.year}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      Text(
                        '$wLabel kg × ${rec.reps} reps (${rec.sets} sets)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text(
              'Confirm & Log',
              style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await WorkoutService.saveWorkoutLog(
        title: ex.title,
        caloriesBurnt: estCalories,
        durationMinutes: estMinutes,
        exercisesCompleted: 1,
      );
      await ProgressiveOverloadService.recordCompletedSession(
        ex.title,
        weight: weight,
        reps: reps,
        sets: sets,
      );
      await CoachStudioService.completeWorkoutFromClient(
        memberId: CoachStudioService.resolveClientMember()?.id ?? 0,
        workoutTitle: ex.title,
        calories: estCalories,
        durationMinutes: estMinutes,
        exercisesCount: 1,
      );
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logged "${ex.title}" ($sets×$reps @ $weightStr) to your workout history!'),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ==========================================
  // TAB BAR SWITCHER (Overview / Technique)
  // ==========================================
  Widget _buildTabBar() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _selectedTab = 0),
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedTab == 0
                            ? const Color(0xFFF3E8FF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: _selectedTab == 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedTab == 0
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 2.5,
                      width: 80,
                      decoration: BoxDecoration(
                        color: _selectedTab == 0
                            ? const Color(0xFF7C3AED)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _selectedTab = 1),
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedTab == 1
                            ? const Color(0xFFF3E8FF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Technique',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: _selectedTab == 1
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedTab == 1
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 2.5,
                      width: 80,
                      decoration: BoxDecoration(
                        color: _selectedTab == 1
                            ? const Color(0xFF7C3AED)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
      ],
    );
  }

  // ==========================================
  // TAB 1: OVERVIEW CONTENT
  // ==========================================
  Widget _buildOverviewContent(
    BuildContext context,
    WorkoutExercise ex,
    ExerciseProgression progression,
    String displaySet,
    String displayReps,
    bool isCoachAssigned,
    double displayW,
    int displayS,
    int displayR,
  ) {
    final equipmentText = ex.equipment.isNotEmpty
        ? ex.equipment.toLowerCase()
        : 'olympic barbell & flat bench';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Hero Visual Photo Card
        Container(
          width: double.infinity,
          height: 215,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Image.asset(
            ex.image,
            width: double.infinity,
            height: 215,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Image.asset(
              'assets/images/workout/exercise_card_image.png',
              width: double.infinity,
              height: 215,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Equipment Tag Line
        Row(
          children: [
            const HugeIcon(
              icon: HugeIcons.strokeRoundedDumbbell01,
              size: 16,
              color: Color(0xFF7C3AED),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                equipmentText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 2. 3-Column Stats Row (SET | TARGET REPS | REST)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Color(0xFFF1F5F9)),
              bottom: BorderSide(color: Color(0xFFF1F5F9)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'SET',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displaySet,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'TARGET REPS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displayReps,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'REST',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${ex.restSeconds} s',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Working Weight & Progressive Overload Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF5FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE9D5FF)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedWeightScale,
                    size: 20,
                    color: Color(0xFF7C3AED),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Working weight',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        if (progression.hasProgression && progression.isOverload) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              progression.deltaBadgeText,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF16A34A),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayW > 0
                          ? '${displayW % 1 == 0 ? displayW.toInt() : displayW} kg × $displayR reps'
                          : 'Bodyweight × $displayR reps',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              if (isCoachAssigned)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFDDD6FE)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFF7C3AED)),
                      SizedBox(width: 4),
                      Text(
                        'Coach Set',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF7C3AED),
                        ),
                      ),
                    ],
                  ),
                )
              else
                InkWell(
                  onTap: () => ExerciseProgressionModal.show(
                    context,
                    ex.title,
                    initialWeight: displayW,
                    initialSets: displayS,
                    initialReps: displayR,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFDDD6FE)),
                    ),
                    child: const Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 4. Tab Switcher (Overview / Technique)
        _buildTabBar(),
        const SizedBox(height: 16),

        // 5. Target Muscles Section
        const Text(
          'Target muscles',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Primary',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      ex.primaryMuscle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: Color(0xFFF1F5F9)),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Secondary',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      ex.secondaryMuscles.isNotEmpty
                          ? ex.secondaryMuscles.join(', ')
                          : 'Anterior deltoids, triceps',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 2: TECHNIQUE CONTENT
  // ==========================================
  Widget _buildTechniqueContent(WorkoutExercise ex) {
    final setupSteps = ex.setupSteps.isNotEmpty
        ? ex.setupSteps
        : [
            'Lie back with eyes under the bar.',
            'Plant your feet and set your shoulder blades.',
            'Grip just outside shoulder width.',
          ];

    final executionSteps = ex.executionSteps.isNotEmpty
        ? ex.executionSteps
        : [
            'Inhale and unrack the weight with straight arms.',
            'Lower the bar under control to your mid-chest.',
            'Drive your feet into the floor and press up to full lockout.',
          ];

    final commonMistakes = ex.commonMistakes.isNotEmpty
        ? ex.commonMistakes
        : [
            'Bouncing the barbell abruptly off your chest.',
            'Flaring your elbows out at 90 degrees relative to your torso.',
            'Lifting your hips and lower back excessively off the bench.',
          ];

    final proTipText = ex.proTip.isNotEmpty
        ? ex.proTip
        : 'Keep your elbows roughly 45° from your torso.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Starting Position & Setup
        const Text(
          'Starting position & setup',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 14),
        ...setupSteps.asMap().entries.map((entry) {
          final idx = entry.key + 1;
          final step = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3E8FF),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$idx',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    step,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1E293B),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 10),

        // 2. Repetition Execution Accordion
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => setState(() => _isExecutionExpanded = !_isExecutionExpanded),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Repetition execution',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isExecutionExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 22,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isExecutionExpanded) ...[
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: executionSteps.map((step) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '• ',
                              style: TextStyle(
                                color: Color(0xFF7C3AED),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                step,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF334155),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Common Form Mistakes Accordion
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => setState(() => _isMistakesExpanded = !_isMistakesExpanded),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Common form mistakes',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isMistakesExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 22,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isMistakesExpanded) ...[
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: commonMistakes.map((mistake) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: Color(0xFFEF4444),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                mistake,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF334155),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Coach Georgia's Tip Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF5FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE9D5FF), width: 0.8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3E8FF),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedWorkoutSport,
                    size: 18,
                    color: Color(0xFF7C3AED),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'COACH GEORGIA\'S TIP',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      proTipText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF1E293B),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
