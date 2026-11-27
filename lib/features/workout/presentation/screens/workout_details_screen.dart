import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_workout_editor_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_list_section.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.white,
            size: 24,
          ),
        ),
        title: widget.isTrainerMode
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_outline_rounded,
                        size: 14, color: Color(0xFFC4B5FD)),
                    const SizedBox(width: 5),
                    Text(
                      'For $_targetMemberName',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            : null,
        centerTitle: true,
        actions: [
          if (widget.isTrainerMode) ...[
            TextButton.icon(
              onPressed: _openPlanEditor,
              icon: const Icon(Icons.edit_note_rounded,
                  size: 18, color: Colors.white),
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
                backgroundColor: const Color(0xFF7C3AED),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
            ),
            const SizedBox(width: 8),
          ] else ...[
            ValueListenableBuilder<Set<String>>(
              valueListenable: WorkoutLibraryService.bookmarkedIdsNotifier,
              builder: (context, bookmarked, _) {
                final isBookmarked =
                    bookmarked.contains(_currentProgram.id);
                return IconButton(
                  onPressed: () {
                    WorkoutLibraryService.toggleBookmark(_currentProgram.id);
                  },
                  icon: HugeIcon(
                    icon: isBookmarked
                        ? HugeIcons.strokeRoundedBookmark02
                        : HugeIcons.strokeRoundedBookmark01,
                    size: 22,
                    color:
                        isBookmarked ? AppColors.purpleBright : Colors.white,
                  ),
                  tooltip: isBookmarked ? 'Bookmarked' : 'Bookmark routine',
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 426,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      image: DecorationImage(
                        image: AssetImage(_currentProgram.imageBanner),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black],
                              stops: [0.0, 0.9123],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                            horizontal: AppSpacing.xxl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Spacer(),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.purpleBright,
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.sm),
                                    ),
                                    child: Text(
                                      _currentProgram.category,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.sm),
                                      border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.15)),
                                    ),
                                    child: Text(
                                      _currentProgram.difficulty,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _currentProgram.title,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'ClashDisplay',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/squat.svg",
                                      value:
                                          '${_currentProgram.exercises.length}',
                                      label: 'Exercises',
                                    ),
                                  ),
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/clock.svg",
                                      value:
                                          '${_currentProgram.durationMinutes}',
                                      label: 'min',
                                    ),
                                  ),
                                  Expanded(
                                    child: _WorkoutStat(
                                      icon: "assets/icons/fire.svg",
                                      value:
                                          '${_currentProgram.estimatedCalories}',
                                      label: 'kcal',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Routine Description / Focus
                  if (_currentProgram.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(
                              color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedTarget02,
                              color: AppColors.purpleBright,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _currentProgram.description,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: WorkoutListSection(
                      exercises: _currentProgram.exercises,
                      title: "WORKOUT FLOW",
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          Positioned(
            left: 30,
            right: 30,
            bottom: 30,
            child: SafeArea(
              top: false,
              child: widget.isTrainerMode
                  ? ProActionButton(
                      text: _isAssigned
                          ? 'Assigned to $_targetMemberName (Active)'
                          : 'Assign to $_targetMemberName',
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl,
                        vertical: AppSpacing.lg,
                      ),
                      fontSize: 16,
                      radius: AppRadii.lg,
                      onTap: _assignPlan,
                    )
                  : Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await CoachStudioService.addProgramToUpcoming(_currentProgram);
                              if (mounted) {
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
                            icon: const Icon(Icons.playlist_add_rounded, size: 20, color: Color(0xFF7C3AED)),
                            label: const Text(
                              'Add to Plans',
                              style: TextStyle(
                                fontFamily: 'ClashDisplay',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFDDD6FE), width: 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadii.lg),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: ProActionButton(
                            text: 'Start Workout',
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.lg,
                            ),
                            fontSize: 15,
                            radius: AppRadii.lg,
                            onTap: () {
                              context.push(
                                AppRoutes.workoutSession,
                                extra: _currentProgram,
                              );
                            },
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
}

class _WorkoutStat extends StatelessWidget {
  final String icon;
  final String value;
  final String label;

  const _WorkoutStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(icon, width: 16, height: 16),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.surfaceLight,
                fontWeight: FontWeight.w600,
                fontSize: 18,
                fontFamily: 'ClashDisplay',
              ),
            ),
          ],
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'ClashDisplay',
          ),
        ),
      ],
    );
  }
}
