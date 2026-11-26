import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_add_upcoming_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_assign_program_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_diet_editor_dialog.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class CoachMemberProfileView extends StatefulWidget {
  final int memberId;
  final VoidCallback onBack;

  const CoachMemberProfileView({
    super.key,
    required this.memberId,
    required this.onBack,
  });

  @override
  State<CoachMemberProfileView> createState() => _CoachMemberProfileViewState();
}

class _CoachMemberProfileViewState extends State<CoachMemberProfileView> {
  late TextEditingController _notesCtrl;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    final member = CoachStudioService.membersNotifier.value.firstWhere(
      (m) => m.id == widget.memberId,
      orElse: () => CoachStudioService.membersNotifier.value.first,
    );
    _notesCtrl = TextEditingController(text: member.note);
    NutritionService.fetchTodayMealLogs();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSaveNote() async {
    await CoachStudioService.saveMemberNote(widget.memberId, _notesCtrl.text);
    setState(() => _isSaved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isSaved = false);
    });
  }

  Color _getAvatarBg(int id) {
    if (id == 0) return const Color(0xFFE9E2FA);
    if (id == 1) return const Color(0xFFE1EEEA);
    return const Color(0xFFF7E5D8);
  }

  Color _getAvatarFg(int id) {
    if (id == 0) return const Color(0xFF654799);
    if (id == 1) return const Color(0xFF36665B);
    return const Color(0xFF955C38);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CoachMember>>(
      valueListenable: CoachStudioService.membersNotifier,
      builder: (context, members, _) {
        final member = members.firstWhere(
          (m) => m.id == widget.memberId,
          orElse: () => members.first,
        );

        final plan = member.customPlan ??
            CoachStudioService.templatePlans[member.assignedPlanIndex.clamp(0, 2)];

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Member Profile',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Identity Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _getAvatarBg(member.id),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          member.initials,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: _getAvatarFg(member.id),
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      member.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      member.isPTClient ? '1-on-1 Personal Training · ${member.goal}' : member.goal,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          context.push(
                            AppRoutes.trainerChat,
                            extra: {
                              'trainer': gymTrainers.first,
                              'clientName': member.name,
                            },
                          );
                        },
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: Color(0xFF7039C9)),
                        label: Text(
                          'Direct Message ${member.name.split(' ').first}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7039C9),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFD4B151), width: 1.4),
                          backgroundColor: const Color(0xFFFAF7EE),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Client Segmentation & Subscription Tier Card
              const Text(
                'CLIENT SEGMENTATION & SUBSCRIPTION',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    // Subscription Tier Row
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFD97706), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Subscription Tier',
                                style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                member.subscriptionTier,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _showChangeTierBottomSheet(context, member),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Change', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ),
                    // Training Focus Row
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.track_changes_rounded, color: Color(0xFF2563EB), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Training Focus',
                                style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                member.trainingFocus,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _showChangeFocusBottomSheet(context, member),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Change', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Assigned Workout Section
              const Text(
                'ASSIGNED WORKOUT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...plan.exercises.map((ex) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.name,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                                  ),
                                  Text(ex.target, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                  if (ex.cue.isNotEmpty)
                                    Text(
                                      'Coach cue · ${ex.cue}',
                                      style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF694698)),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    if (member.isPTClient) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showLibraryProgramSelector(context, member),
                              icon: const Icon(Icons.library_books_rounded, size: 16, color: Color(0xFF683AD1)),
                              label: const Text(
                                'Workout Library',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF683AD1)),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFDDD6FE)),
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final prog = (member.assignedProgramId != null && member.assignedProgramId!.isNotEmpty)
                                    ? WorkoutLibraryService.getProgramById(member.assignedProgramId!)
                                    : WorkoutLibraryService.programFromCoachPlan(plan);
                                context.push(
                                  AppRoutes.workoutDetails,
                                  extra: {
                                    'program': prog,
                                    'isTrainerMode': true,
                                    'targetMemberId': member.id,
                                    'targetMemberName': member.name,
                                    'coachPlan': plan,
                                  },
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF683AD1),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text(
                                'View & Edit Plan',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'ClashDisplay'),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (member.customPlan != null || (member.assignedProgramId != null && member.assignedProgramId!.isNotEmpty)) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  title: const Text('Reset Assigned Workout?', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.bold)),
                                  content: Text('Are you sure you want to remove and delete the assigned workout for ${member.name}? The client will revert to standard routine.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFDC2626),
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Delete / Reset'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await CoachStudioService.removeMemberAssignedPlan(member.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Removed assigned workout plan for ${member.name}'),
                                      backgroundColor: const Color(0xFFDC2626),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                            label: const Text(
                              'Delete Assigned Plan',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFFCA5A5)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Assigned Diet Plan Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ASSIGNED DIET & NUTRITION',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.8,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      CoachDietEditorDialog.show(
                        context,
                        memberId: member.id,
                        memberName: member.name,
                        initialDietPlan: member.assignedDietPlan,
                      );
                    },
                    child: const Text(
                      'Customise',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7039C9),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.restaurant_rounded, size: 18, color: Color(0xFFD97706)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${member.assignedDietPlan.calories} kcal / day',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'ClashDisplay',
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const Text('Target daily intake', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '💧 ${member.assignedDietPlan.waterLiters}L Water',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0369A1)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Macro row
                    Row(
                      children: [
                        _buildMacroPill('Protein', '${member.assignedDietPlan.protein}g', const Color(0xFF7039C9), const Color(0xFFF1EAFA)),
                        const SizedBox(width: 8),
                        _buildMacroPill('Carbs', '${member.assignedDietPlan.carbs}g', const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
                        const SizedBox(width: 8),
                        _buildMacroPill('Fat', '${member.assignedDietPlan.fat}g', const Color(0xFFD97706), const Color(0xFFFFFBEB)),
                      ],
                    ),
                    if (member.assignedDietPlan.notes.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          'Coach cue · ${member.assignedDietPlan.notes}',
                          style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF475569)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          CoachDietEditorDialog.show(
                            context,
                            memberId: member.id,
                            memberName: member.name,
                            initialDietPlan: member.assignedDietPlan,
                          );
                        },
                        icon: const Icon(Icons.edit_note_rounded, size: 16, color: Color(0xFF7039C9)),
                        label: const Text(
                          'Edit Macro & Calorie Targets',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7039C9)),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Live Client Calorie & Nutrition Intake Tracker
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'CLIENT CALORIE INTAKE TRACKER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.8,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF10B981), width: 1),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 7, color: Color(0xFF10B981)),
                        SizedBox(width: 4),
                        Text(
                          'LIVE INTAKE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF047857),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildClientIntakeTracker(context, member),

              // ==========================================
              // LOGGED WORKOUTS SECTION
              // ==========================================
              ValueListenableBuilder<List<Map<String, dynamic>>>(
                valueListenable: WorkoutService.recentWorkoutsNotifier,
                builder: (context, recentLogs, _) {
                  final logs = member.id == 0
                      ? (recentLogs.isNotEmpty ? recentLogs : member.loggedWorkouts)
                      : member.loggedWorkouts;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'LOGGED WORKOUTS',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.8,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE9FE),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${logs.length} Logged',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (logs.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF3E8FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: HugeIcon(
                                    icon: HugeIcons.strokeRoundedDumbbell01,
                                    size: 22,
                                    color: Color(0xFF7C3AED),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No logged workouts yet for ${member.name}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Workouts completed and logged by the client from their app will sync and appear here automatically.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        )
                      else
                        ...logs.map((item) {
                          final title = item['title'] as String? ?? 'Workout Session';
                          final calories = item['calories_burnt'] ?? item['calories'] ?? 0;
                          final duration = item['duration_minutes'] ?? item['duration'] ?? 0;
                          final exercises = item['exercises_completed'] ?? item['exercises'] ?? 0;
                          final pr = item['personal_record'] as String?;
                          final dateStr = _formatLogDate(item['created_at']);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'ClashDisplay',
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                    ),
                                    if (dateStr.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          dateStr,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const HugeIcon(
                                          icon: HugeIcons.strokeRoundedFire,
                                          size: 14,
                                          color: Color(0xFFEF4444),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$calories kcal',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 14),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const HugeIcon(
                                          icon: HugeIcons.strokeRoundedClock01,
                                          size: 14,
                                          color: Color(0xFF3B82F6),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$duration min',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 14),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const HugeIcon(
                                          icon: HugeIcons.strokeRoundedBodyPartMuscle,
                                          size: 14,
                                          color: Color(0xFF10B981),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$exercises exercises',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (pr != null && pr.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.emoji_events, size: 14, color: Color(0xFFD97706)),
                                        const SizedBox(width: 4),
                                        Text(
                                          'PR: $pr',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF92400E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),
                    ],
                  );
                },
              ),

              // Upcoming Plans Section (PT Clients)
              if (member.isPTClient) ...[
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'UPCOMING PLANS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                        letterSpacing: 0.8,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        CoachAddUpcomingDialog.show(context, initialMemberId: member.id);
                      },
                      child: const Text(
                        '+ Add plan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7C3AED),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (member.upcomingWorkouts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'No upcoming plans scheduled.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  )
                else
                  ...member.upcomingWorkouts.asMap().entries.map((entry) {
                    final index = entry.key;
                    final w = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.date,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF7C3AED)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  w.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'ClashDisplay',
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Builder(
                                  builder: (context) {
                                    final weightStr = w.weight.trim();
                                    final weightDisplay = weightStr.isEmpty || weightStr.toLowerCase() == 'bodyweight'
                                        ? (CoachStudioService.resolveDefaultWeightForExercise(w.name) != 'Bodyweight'
                                            ? '${CoachStudioService.resolveDefaultWeightForExercise(w.name)} kg'
                                            : 'Bodyweight')
                                        : (weightStr.toLowerCase().contains('kg')
                                            ? weightStr
                                            : '$weightStr kg');
                                    final (defSets, defReps) = CoachStudioService.resolveDefaultSetsRepsForExercise(w.name);
                                    final isGeneric = (w.sets == '3' && w.reps == '10') || w.sets.isEmpty || w.reps.isEmpty;
                                    final displaySets = !isGeneric && w.sets.isNotEmpty ? w.sets : defSets;
                                    final displayReps = !isGeneric && w.reps.isNotEmpty ? w.reps : defReps;
                                    return Row(
                                      children: [
                                        Text(
                                          'Reps/sets: $displayReps / $displaySets',
                                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                        ),
                                        const SizedBox(width: 14),
                                        Text(
                                          'Target: $weightDisplay',
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  title: const Text('Delete Upcoming Plan?', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.bold)),
                                  content: Text('Remove "${w.name}" from ${member.name}\'s upcoming schedule?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFDC2626),
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await CoachStudioService.deleteUpcomingWorkout(
                                  memberId: member.id,
                                  workoutIndex: index,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Deleted "${w.name}" from upcoming plans!'),
                                      backgroundColor: const Color(0xFFDC2626),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFFDC2626)),
                            tooltip: 'Delete workout',
                          ),
                        ],
                      ),
                    );
                  }),
              ],

              const SizedBox(height: 20),

              // Latest Body Analysis (InBody)
              const Text(
                'LATEST BODY ANALYSIS (INBODY)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Body fat', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          const SizedBox(height: 4),
                          Text(
                            '${member.bodyFat}%',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Muscle mass', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          const SizedBox(height: 4),
                          Text(
                            '${member.muscleMass} kg',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Coaching Notes
              const Text(
                'COACHING NOTES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                      decoration: InputDecoration(
                        hintText: 'Add coaching observations and notes for the next session...',
                        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md), borderSide: const BorderSide(color: Color(0xFF7C3AED))),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _handleSaveNote,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF683AD1),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Save note', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                        if (_isSaved) ...[
                          const SizedBox(width: 10),
                          const Row(
                            children: [
                              Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF10B981)),
                              SizedBox(width: 4),
                              Text('Saved', style: TextStyle(fontSize: 12, color: Color(0xFF10B981), fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 120),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMacroPill(String label, String value, Color color, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFamily: 'ClashDisplay',
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }

  void _showLibraryProgramSelector(BuildContext context, CoachMember member) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Choose from Workout Library',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                Text(
                  'Select a central workout routine to assign to ${member.name}:',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.separated(
                    itemCount: WorkoutLibraryService.programs.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final p = WorkoutLibraryService.programs[i];
                      return InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          context.push(
                            AppRoutes.workoutDetails,
                            extra: {
                              'program': p,
                              'isTrainerMode': true,
                              'targetMemberId': member.id,
                              'targetMemberName': member.name,
                            },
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
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDE9FE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                p.category.toUpperCase(),
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.title,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                  ),
                                  Text(
                                    '${p.exercises.length} exercises · ${p.durationMinutes} min',
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                CoachAssignProgramDialog.show(
                                  context,
                                  program: p,
                                  initialMemberId: member.id,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF683AD1),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Assign', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                    );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showChangeTierBottomSheet(BuildContext context, CoachMember member) {
    final tiers = [
      {
        'tier': 'Elite 1-on-1 PT',
        'desc': 'VIP 1-on-1 private training, priority direct messaging & customized daily workouts',
        'icon': Icons.stars_rounded,
        'color': const Color(0xFFD97706),
        'bg': const Color(0xFFFEF3C7),
      },
      {
        'tier': 'Pro Coaching',
        'desc': 'Structured workout programs, nutrition macro assignments & progress reviews',
        'icon': Icons.workspace_premium_rounded,
        'color': const Color(0xFF7C3AED),
        'bg': const Color(0xFFEDE9FE),
      },
      {
        'tier': 'Basic Gym Access',
        'desc': 'General gym floor access, standard workout routines & class schedule booking',
        'icon': Icons.fitness_center_rounded,
        'color': const Color(0xFF475569),
        'bg': const Color(0xFFF1F5F9),
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Change Subscription Tier',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                Text(
                  'Select membership tier for ${member.name}:',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                ...tiers.map((t) {
                  final isSelected = member.subscriptionTier == t['tier'];
                  final color = t['color'] as Color;
                  final bg = t['bg'] as Color;
                  final icon = t['icon'] as IconData;
                  final title = t['tier'] as String;
                  final desc = t['desc'] as String;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () async {
                        Navigator.pop(ctx);
                        await CoachStudioService.updateMemberSegmentation(
                          member.id,
                          subscriptionTier: title,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Updated ${member.name}'s tier to '$title'"),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: const Color(0xFF1E293B),
                            ),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected ? bg : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? color : const Color(0xFFE2E8F0),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : bg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, color: color, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected ? color : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    desc,
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(Icons.check_circle_rounded, color: color, size: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showChangeFocusBottomSheet(BuildContext context, CoachMember member) {
    final focusList = [
      {
        'focus': 'Strength & Hypertrophy',
        'desc': 'Progressive overload, muscle building, lifting volume and mass gains',
        'icon': Icons.fitness_center_rounded,
        'color': const Color(0xFF2563EB),
        'bg': const Color(0xFFEFF6FF),
      },
      {
        'focus': 'Fat Loss & Shred',
        'desc': 'Caloric deficit support, HIIT, metabolic conditioning and toning',
        'icon': Icons.local_fire_department_rounded,
        'color': const Color(0xFFEA580C),
        'bg': const Color(0xFFFFF7ED),
      },
      {
        'focus': 'Mobility & Rehab',
        'desc': 'Joint longevity, range of motion, stretching and injury recovery',
        'icon': Icons.self_improvement_rounded,
        'color': const Color(0xFF0D9488),
        'bg': const Color(0xFFF0FDFA),
      },
      {
        'focus': 'Endurance & Cardio',
        'desc': 'Aerobic capacity, running/rowing pacing, stamina and stamina circuits',
        'icon': Icons.directions_run_rounded,
        'color': const Color(0xFF16A34A),
        'bg': const Color(0xFFF0FDF4),
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Change Training Focus',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                Text(
                  'Select primary training objective for ${member.name}:',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                ...focusList.map((f) {
                  final isSelected = member.trainingFocus == f['focus'];
                  final color = f['color'] as Color;
                  final bg = f['bg'] as Color;
                  final icon = f['icon'] as IconData;
                  final title = f['focus'] as String;
                  final desc = f['desc'] as String;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () async {
                        Navigator.pop(ctx);
                        await CoachStudioService.updateMemberSegmentation(
                          member.id,
                          trainingFocus: title,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Updated ${member.name}'s training focus to '$title'"),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: const Color(0xFF1E293B),
                            ),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected ? bg : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? color : const Color(0xFFE2E8F0),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : bg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, color: color, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected ? color : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    desc,
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(Icons.check_circle_rounded, color: color, size: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatLogDate(dynamic createdAt) {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt.toString()).toLocal();
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 60) {
        return diff.inMinutes <= 1 ? 'Just now' : '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24 && date.day == now.day) {
        return 'Today, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      } else if (diff.inDays < 2) {
        return 'Yesterday';
      } else {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        return '${date.day} ${months[date.month - 1]}';
      }
    } catch (_) {
      return '';
    }
  }

  Widget _buildClientIntakeTracker(BuildContext context, CoachMember member) {
    if (member.id == 0) {
      // Live client intake from NutritionService
      return AnimatedBuilder(
        animation: Listenable.merge([
          NutritionService.todayTotalsNotifier,
          NutritionService.mealLogsNotifier,
        ]),
        builder: (context, _) {
          final mealLogs = NutritionService.mealLogsNotifier.value;
          final now = DateTime.now();

          final todayLogs = mealLogs.where((m) {
            final rawDt = DateTime.tryParse(m['created_at']?.toString() ?? '');
            if (rawDt != null) {
              final local = rawDt.toLocal();
              return local.year == now.year &&
                  local.month == now.month &&
                  local.day == now.day;
            }
            return true;
          }).toList();

          double computedCals = 0;
          double computedProtein = 0;
          double computedCarbs = 0;
          double computedFat = 0;

          for (final log in todayLogs) {
            computedCals += (log['calories'] as num?)?.toDouble() ?? 0;
            computedProtein += (log['protein'] as num?)?.toDouble() ?? 0;
            computedCarbs += (log['carbs'] as num?)?.toDouble() ?? 0;
            computedFat += (log['fat'] as num?)?.toDouble() ?? 0;
          }

          final totals = NutritionService.todayTotalsNotifier.value;
          final finalCals = computedCals > 0
              ? computedCals.round()
              : (totals['calories'] ?? 0).round();
          final finalProtein = computedProtein > 0
              ? computedProtein.round()
              : (totals['protein'] ?? 0).round();
          final finalCarbs = computedCarbs > 0
              ? computedCarbs.round()
              : (totals['carbs'] ?? 0).round();
          final finalFat = computedFat > 0
              ? computedFat.round()
              : (totals['fat'] ?? 0).round();

          final targetCal = member.assignedDietPlan.calories;

          return _buildIntakeCard(
            targetCal: targetCal,
            consumedCal: finalCals,
            targetProtein: member.assignedDietPlan.protein,
            consumedProtein: finalProtein,
            targetCarbs: member.assignedDietPlan.carbs,
            consumedCarbs: finalCarbs,
            targetFat: member.assignedDietPlan.fat,
            consumedFat: finalFat,
            mealLogs: todayLogs,
            isLive: true,
          );
        },
      );
    } else {
      // Tracked client nutrition intake based on member profile
      final int consumedCal;
      final int consumedProtein;
      final int consumedCarbs;
      final int consumedFat;
      final List<Map<String, dynamic>> mealLogs;

      switch (member.id) {
        case 1: // Sneha Patel
          consumedCal = 1480;
          consumedProtein = 110;
          consumedCarbs = 160;
          consumedFat = 42;
          mealLogs = [
            {'title': 'Greek Yogurt & Berries', 'calories': 320, 'meal_type': 'Breakfast'},
            {'title': 'Grilled Paneer & Quinoa Salad', 'calories': 680, 'meal_type': 'Lunch'},
            {'title': 'Whey Protein & Almonds', 'calories': 480, 'meal_type': 'Snack'},
          ];
          break;
        case 2: // Arjun Menon
          consumedCal = 1920;
          consumedProtein = 138;
          consumedCarbs = 205;
          consumedFat = 56;
          mealLogs = [
            {'title': 'Oats, Peanut Butter & Banana', 'calories': 520, 'meal_type': 'Breakfast'},
            {'title': 'Brown Rice, Dal & Chicken Breast', 'calories': 780, 'meal_type': 'Lunch'},
            {'title': 'Protein Shake & Apple', 'calories': 340, 'meal_type': 'Pre-workout'},
            {'title': 'Boiled Eggs & Toast', 'calories': 280, 'meal_type': 'Dinner'},
          ];
          break;
        case 3: // Rohan Varma
          consumedCal = 1640;
          consumedProtein = 142;
          consumedCarbs = 140;
          consumedFat = 48;
          mealLogs = [
            {'title': 'Egg White Omelette & Avocado', 'calories': 440, 'meal_type': 'Breakfast'},
            {'title': 'Grilled Fish & Steamed Broccoli', 'calories': 650, 'meal_type': 'Lunch'},
            {'title': 'Isolate Whey with Water', 'calories': 150, 'meal_type': 'Post-workout'},
            {'title': 'Tofu Stir-fry', 'calories': 400, 'meal_type': 'Dinner'},
          ];
          break;
        default: // Pooja Hegde & others
          consumedCal = 1250;
          consumedProtein = 95;
          consumedCarbs = 130;
          consumedFat = 36;
          mealLogs = [
            {'title': 'Chia Pudding & Strawberries', 'calories': 380, 'meal_type': 'Breakfast'},
            {'title': 'Chickpea Mediterranean Bowl', 'calories': 570, 'meal_type': 'Lunch'},
            {'title': 'Green Smoothie with Collagen', 'calories': 300, 'meal_type': 'Snack'},
          ];
      }

      return _buildIntakeCard(
        targetCal: member.assignedDietPlan.calories,
        consumedCal: consumedCal,
        targetProtein: member.assignedDietPlan.protein,
        consumedProtein: consumedProtein,
        targetCarbs: member.assignedDietPlan.carbs,
        consumedCarbs: consumedCarbs,
        targetFat: member.assignedDietPlan.fat,
        consumedFat: consumedFat,
        mealLogs: mealLogs,
        isLive: false,
      );
    }
  }

  Widget _buildIntakeCard({
    required int targetCal,
    required int consumedCal,
    required int targetProtein,
    required int consumedProtein,
    required int targetCarbs,
    required int consumedCarbs,
    required int targetFat,
    required int consumedFat,
    required List<Map<String, dynamic>> mealLogs,
    required bool isLive,
  }) {
    final pct = targetCal > 0 ? (consumedCal / targetCal).clamp(0.0, 1.0) : 0.0;
    final diff = targetCal - consumedCal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '$consumedCal',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        ' / $targetCal kcal',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Client Intake Today (${(pct * 100).toInt()}% of target)',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: diff >= 0
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: diff >= 0
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFFECACA),
                  ),
                ),
                child: Text(
                  diff >= 0 ? '$diff kcal left' : '+${-diff} kcal surplus',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: diff >= 0
                        ? const Color(0xFF047857)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Calorie progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(
                pct > 1.0
                    ? const Color(0xFFDC2626)
                    : (pct >= 0.8
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Macro Intake Row
          Row(
            children: [
              Expanded(
                child: _buildMiniMacroTrack(
                  'Protein',
                  '$consumedProtein / ${targetProtein}g',
                  targetProtein > 0 ? (consumedProtein / targetProtein).clamp(0.0, 1.0) : 0.0,
                  const Color(0xFF7039C9),
                  const Color(0xFFF1EAFA),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniMacroTrack(
                  'Carbs',
                  '$consumedCarbs / ${targetCarbs}g',
                  targetCarbs > 0 ? (consumedCarbs / targetCarbs).clamp(0.0, 1.0) : 0.0,
                  const Color(0xFF2563EB),
                  const Color(0xFFEFF6FF),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniMacroTrack(
                  'Fat',
                  '$consumedFat / ${targetFat}g',
                  targetFat > 0 ? (consumedFat / targetFat).clamp(0.0, 1.0) : 0.0,
                  const Color(0xFFD97706),
                  const Color(0xFFFFFBEB),
                ),
              ),
            ],
          ),
          if (mealLogs.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'TODAY\'S LOGGED MEALS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            ...mealLogs.take(6).map((m) {
              final title = m['food_name'] ?? m['title'] ?? m['name'] ?? 'Meal';
              final cal = (m['calories'] as num?)?.toInt() ?? 0;
              final rawType = (m['meal_type'] ?? 'Snack').toString();
              final mealType = rawType.isNotEmpty
                  ? '${rawType[0].toUpperCase()}${rawType.substring(1)}'
                  : 'Snack';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded, size: 14, color: Color(0xFF10B981)),
                        const SizedBox(width: 6),
                        Text(
                          '$mealType · $title',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155)),
                        ),
                      ],
                    ),
                    Text(
                      '$cal kcal',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              );
            }),
          ] else ...[
            const SizedBox(height: 10),
            Text(
              isLive
                  ? 'Client has not logged any meals in their app today yet.'
                  : 'No client meal entries recorded for today.',
              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF94A3B8)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniMacroTrack(String label, String value, double progress, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.6),
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
        ],
      ),
    );
  }
}

