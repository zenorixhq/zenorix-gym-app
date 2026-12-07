import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_workout_editor_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_detail_modal.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutDetailsScreen extends StatefulWidget {
  final WorkoutProgram? program;
  final bool isTrainerMode;
  final int? targetMemberId;
  final String? targetMemberName;
  final CoachWorkoutPlan? coachPlan;

  const WorkoutDetailsScreen({
    super.key,
    this.program,
    this.isTrainerMode = false,
    this.targetMemberId,
    this.targetMemberName,
    this.coachPlan,
  });

  @override
  State<WorkoutDetailsScreen> createState() => _WorkoutDetailsScreenState();
}

class _WorkoutDetailsScreenState extends State<WorkoutDetailsScreen> {
  late WorkoutProgram _currentProgram;
  late int _targetMemberId;
  late String _targetMemberName;
  bool _isAssigned = false;

  @override
  void initState() {
    super.initState();
    _currentProgram = widget.program ??
        (widget.coachPlan != null
            ? WorkoutLibraryService.programFromCoachPlan(widget.coachPlan!)
            : WorkoutLibraryService.defaultWorkout);

    _targetMemberId = widget.targetMemberId ?? 0;
    _resolveTargetMember();
    _checkIfAssigned();
  }

  void _resolveTargetMember() {
    final members = CoachStudioService.membersNotifier.value;
    if (widget.targetMemberName != null && widget.targetMemberName!.isNotEmpty) {
      _targetMemberName = widget.targetMemberName!;
    } else if (members.isNotEmpty) {
      final found = members.firstWhere(
        (m) => m.id == _targetMemberId,
        orElse: () => members.first,
      );
      _targetMemberName = found.name;
    } else {
      _targetMemberName = 'Client';
    }
  }

  void _checkIfAssigned() {
    final members = CoachStudioService.membersNotifier.value;
    if (members.isEmpty) {
      _isAssigned = false;
      return;
    }
    final member = members.firstWhere(
      (m) => m.id == _targetMemberId,
      orElse: () => members.first,
    );
    _isAssigned = member.assignedProgramId == _currentProgram.id ||
        (member.customPlan != null &&
            member.customPlan!.title.trim().toLowerCase() ==
                _currentProgram.title.trim().toLowerCase());
  }

  Future<void> _openPlanEditor() async {
    final coachPlan = CoachStudioService.coachPlanFromProgram(_currentProgram);
    final updated = await CoachWorkoutEditorDialog.show(
      context,
      memberId: _targetMemberId,
      memberName: _targetMemberName,
      initialPlan: coachPlan,
    );

    if (updated != null && mounted) {
      setState(() {
        _currentProgram = WorkoutLibraryService.programFromCoachPlan(updated);
        _isAssigned = true;
      });
    }
  }

  Future<void> _assignPlan() async {
    await CoachStudioService.assignWorkoutProgram(
      _currentProgram,
      _targetMemberId,
    );
    if (mounted) {
      setState(() => _isAssigned = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Assigned "${_currentProgram.title}" to $_targetMemberName! Plan is now live on client dashboard.',
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _exerciseSummaryLine(WorkoutExercise ex) {
    final prog = ProgressiveOverloadService.getProgression(ex.title);
    final hasLogged = prog.history.isNotEmpty;

    final rawSets = ex.sets
        .replaceAll(RegExp(r'[^0-9/]'), '')
        .split('/')
        .last
        .trim();
    final setsCount = hasLogged && prog.currentSets > 0
        ? prog.currentSets
        : (int.tryParse(rawSets) ?? 3);

    final rawReps = ex.reps.replaceAll(RegExp(r'[^0-9]'), '').trim();
    final repsCount = hasLogged && prog.highestReps > 0
        ? prog.highestReps
        : (prog.currentReps > 0
            ? prog.currentReps
            : (int.tryParse(rawReps) ?? 10));

    final isBodyweight =
        ex.recommendedWeight.toLowerCase().contains('bodyweight');
    final parsedW =
        double.tryParse(ex.recommendedWeight.replaceAll(RegExp(r'[^0-9.]'), ''));
    final double weightVal = hasLogged && prog.highestWeight > 0
        ? prog.highestWeight
        : (parsedW ?? prog.currentWeight);

    final String weightText;
    if (!hasLogged && isBodyweight && (parsedW == null || parsedW == 0)) {
      weightText = 'Bodyweight';
    } else if (weightVal > 0) {
      final wStr = weightVal % 1 == 0
          ? weightVal.toInt().toString()
          : weightVal.toStringAsFixed(1);
      weightText = '$wStr kg';
    } else {
      weightText = 'Bodyweight';
    }

    return '$setsCount sets · $repsCount reps · $weightText';
  }

  @override
  Widget build(BuildContext context) {
    const pageBg = Color(0xFFF8F7F9);
    const ink = Color(0xFF171523);
    const muted = Color(0xFF6D6877);
    const lavenderBg = Color(0xFFF1EAFB);
    const lavenderInk = Color(0xFF60269A);
    const primaryPurple = Color(0xFF6221A8);

    return Scaffold(
      backgroundColor: pageBg,
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 108),
            children: [
              // Dark Hero Banner matching reference layout (full width)
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 270),
                decoration: BoxDecoration(
                  color: const Color(0xFF161217),
                  image: DecorationImage(
                    image: AssetImage(_currentProgram.imageBanner),
                    fit: BoxFit.cover,
                    alignment: Alignment.topRight,
                  ),
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xB3110E14),
                        Color(0x99161018),
                        Color(0xEB120E16),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top brand / action bar
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => context.pop(),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const Spacer(),
                              if (widget.isTrainerMode) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFF8B5CF6)
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Text(
                                    _targetMemberName,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                TextButton.icon(
                                  onPressed: _openPlanEditor,
                                  icon: const Icon(
                                    Icons.edit_note_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  label: const Text(
                                    'Edit Plan',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'ClashDisplay',
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor: primaryPurple,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ] else
                                ValueListenableBuilder<Set<String>>(
                                  valueListenable: WorkoutLibraryService
                                      .bookmarkedIdsNotifier,
                                  builder: (context, bookmarked, _) {
                                    final isBookmarked =
                                        bookmarked.contains(_currentProgram.id);
                                    return IconButton(
                                      onPressed: () {
                                        WorkoutLibraryService.toggleBookmark(
                                          _currentProgram.id,
                                        );
                                      },
                                      icon: HugeIcon(
                                        icon: isBookmarked
                                            ? HugeIcons.strokeRoundedBookmark02
                                            : HugeIcons.strokeRoundedBookmark01,
                                        size: 22,
                                        color: isBookmarked
                                            ? const Color(0xFFC4A1FF)
                                            : Colors.white,
                                      ),
                                      tooltip: isBookmarked
                                          ? 'Bookmarked'
                                          : 'Bookmark routine',
                                    );
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 36),

                          // Category tag + difficulty (avoid duplicate labels like Custom Custom)
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDE3FF),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _currentProgram.category,
                                  style: const TextStyle(
                                    color: Color(0xFF6326A5),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (_currentProgram.difficulty.trim().isNotEmpty &&
                                  _currentProgram.difficulty
                                          .trim()
                                          .toLowerCase() !=
                                      _currentProgram.category
                                          .trim()
                                          .toLowerCase()) ...[
                                const SizedBox(width: 9),
                                Text(
                                  _currentProgram.difficulty,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Workout Title
                          Text(
                            _currentProgram.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              height: 1.06,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'ClashDisplay',
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Compact Stats Summary
                          Text(
                            '${_currentProgram.exercises.length} exercises  ·  ${_currentProgram.durationMinutes} min  ·  ${_currentProgram.estimatedCalories} kcal',
                            style: const TextStyle(
                              color: Color(0xFFE1DBE6),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Workout Flow Section
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                child: ValueListenableBuilder<Map<String, ExerciseProgression>>(
                  valueListenable:
                      ProgressiveOverloadService.progressionsNotifier,
                  builder: (context, _, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Workout flow',
                          style: TextStyle(
                            fontFamily: 'ClashDisplay',
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_currentProgram.exercises.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(19),
                              border: Border.all(
                                color: const Color(0xFFE7E3EC),
                              ),
                            ),
                            child: const Text(
                              'No exercises added to this routine yet.',
                              style: TextStyle(
                                fontSize: 14,
                                color: muted,
                              ),
                            ),
                          )
                        else
                          ..._currentProgram.exercises.map((ex) {
                            final isCoach =
                                ex.category == 'Coach Prescribed' ||
                                    ex.recommendedWeight
                                        .toLowerCase()
                                        .contains('coach');
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(19),
                                border: Border.all(
                                  color: const Color(0xFFE7E3EC),
                                ),
                              ),
                              child: InkWell(
                                onTap: () => ExerciseDetailModal.show(
                                  context,
                                  ex,
                                  isCoachAssigned: isCoach,
                                ),
                                borderRadius: BorderRadius.circular(19),
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8F7FB),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: Image.asset(
                                            ex.image,
                                            width: 56,
                                            height: 56,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) =>
                                                Image.asset(
                                              'assets/images/workout/exercise.png',
                                              width: 56,
                                              height: 56,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ex.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontFamily: 'ClashDisplay',
                                                fontSize: 17.5,
                                                fontWeight: FontWeight.w600,
                                                color: ink,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              _exerciseSummaryLine(ex),
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w500,
                                                color: muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        onTap: () => ExerciseDetailModal.show(
                                          context,
                                          ex,
                                          isCoachAssigned: isCoach,
                                        ),
                                        customBorder: const CircleBorder(),
                                        child: Container(
                                          width: 38,
                                          height: 38,
                                          decoration: const BoxDecoration(
                                            color: lavenderBg,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.info_outline_rounded,
                                            size: 20,
                                            color: lavenderInk,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),

          // Sticky Full-Width Frosted Bottom Footer
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xF5FFFFFF),
                border: Border(
                  top: BorderSide(color: Color(0xFFE5DFEC)),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: SafeArea(
                top: false,
                child: widget.isTrainerMode
                    ? Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: TextButton(
                                onPressed: _assignPlan,
                                style: TextButton.styleFrom(
                                  backgroundColor: lavenderBg,
                                  foregroundColor: lavenderInk,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: Text(
                                  _isAssigned ? 'Assigned' : 'Assign plan',
                                  style: const TextStyle(
                                    fontFamily: 'ClashDisplay',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {
                                  context.push(
                                    AppRoutes.workoutSession,
                                    extra: {
                                      'program': _currentProgram,
                                      'isTrainerMode': true,
                                      'targetMemberId': _targetMemberId,
                                      'targetMemberName': _targetMemberName,
                                    },
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryPurple,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: const Text(
                                  'Log workout',
                                  style: TextStyle(
                                    fontFamily: 'ClashDisplay',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: TextButton(
                                onPressed: () async {
                                  await CoachStudioService.addProgramToUpcoming(
                                    _currentProgram,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Added "${_currentProgram.title}" to your Upcoming Plans!',
                                        ),
                                        backgroundColor: const Color(0xFF10B981),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor: lavenderBg,
                                  foregroundColor: lavenderInk,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: const Text(
                                  'Add to plans',
                                  style: TextStyle(
                                    fontFamily: 'ClashDisplay',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {
                                  context.push(
                                    AppRoutes.workoutSession,
                                    extra: _currentProgram,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryPurple,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: const Text(
                                  'Start workout',
                                  style: TextStyle(
                                    fontFamily: 'ClashDisplay',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
