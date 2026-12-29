import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:flutter/material.dart';

class CoachAssignProgramDialog extends StatefulWidget {
  final WorkoutProgram program;
  final int? initialMemberId;

  const CoachAssignProgramDialog({
    super.key,
    required this.program,
    this.initialMemberId,
  });

  static Future<void> show(
    BuildContext context, {
    required WorkoutProgram program,
    int? initialMemberId,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => CoachAssignProgramDialog(
        program: program,
        initialMemberId: initialMemberId,
      ),
    );
  }

  @override
  State<CoachAssignProgramDialog> createState() =>
      _CoachAssignProgramDialogState();
}

class _CoachAssignProgramDialogState extends State<CoachAssignProgramDialog> {
  late int _selectedMemberId;
  late final List<TextEditingController> _setsCtrls;
  late final List<TextEditingController> _repsCtrls;
  late final List<TextEditingController> _weightCtrls;

  @override
  void initState() {
    super.initState();
    final allMembers = CoachStudioService.membersNotifier.value;
    if (widget.initialMemberId != null &&
        allMembers.any((m) => m.id == widget.initialMemberId)) {
      _selectedMemberId = widget.initialMemberId!;
    } else if (allMembers.isNotEmpty) {
      _selectedMemberId = allMembers.first.id;
    } else {
      _selectedMemberId = 0;
    }
    _setsCtrls = widget.program.exercises
        .map((ex) => TextEditingController(text: ex.sets))
        .toList();
    _repsCtrls = widget.program.exercises
        .map((ex) => TextEditingController(text: ex.reps))
        .toList();
    _weightCtrls = widget.program.exercises
        .map((ex) => TextEditingController(text: ex.recommendedWeight))
        .toList();
  }

  @override
  void dispose() {
    for (final c in _setsCtrls) {
      c.dispose();
    }
    for (final c in _repsCtrls) {
      c.dispose();
    }
    for (final c in _weightCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  WorkoutProgram _buildCustomizedProgram() {
    final p = widget.program;
    final customizedExercises = List.generate(p.exercises.length, (i) {
      final ex = p.exercises[i];
      final setsVal = _setsCtrls[i].text.trim();
      final repsVal = _repsCtrls[i].text.trim();
      final weightVal = _weightCtrls[i].text.trim();
      return WorkoutExercise(
        id: ex.id,
        title: ex.title,
        subtitle: ex.subtitle,
        sets: setsVal.isNotEmpty ? setsVal : ex.sets,
        reps: repsVal.isNotEmpty ? repsVal : ex.reps,
        durationSeconds: ex.durationSeconds,
        recommendedWeight:
            weightVal.isNotEmpty ? weightVal : ex.recommendedWeight,
        muscleGroup: ex.muscleGroup,
        iconPath: ex.iconPath,
        videoUrl: ex.videoUrl,
        thumbnailUrl: ex.thumbnailUrl,
        instructions: ex.instructions,
        tips: ex.tips,
        restSeconds: ex.restSeconds,
        equipment: ex.equipment,
        difficulty: ex.difficulty,
        caloriesPerSet: ex.caloriesPerSet,
        category: ex.category,
        targetMuscleImage: ex.targetMuscleImage,
        isCompleted: ex.isCompleted,
      );
    });
    return WorkoutProgram(
      id: p.id,
      title: p.title,
      category: p.category,
      description: p.description,
      durationMinutes: p.durationMinutes,
      estimatedCalories: p.estimatedCalories,
      difficulty: p.difficulty,
      imageUrl: p.imageUrl,
      targetMuscles: p.targetMuscles,
      equipment: p.equipment,
      exercises: customizedExercises,
      isCoachAssigned: true,
    );
  }

  Future<void> _handleAssign() async {
    final memberName = CoachStudioService.membersNotifier.value
        .firstWhere((m) => m.id == _selectedMemberId,
            orElse: () => CoachStudioService.membersNotifier.value.first)
        .name;

    await CoachStudioService.assignWorkoutProgram(
      _buildCustomizedProgram(),
      _selectedMemberId,
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Assigned "${widget.program.title}" to $memberName! Plan is now live on client dashboard.',
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.program;
    final allClients = CoachStudioService.membersNotifier.value;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title & Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1EAFA),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                    child: Text(
                      'WORKOUT LIBRARY · ${p.category.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64419D),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close,
                        size: 20, color: Color(0xFF64748B)),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Program Title & Meta
              Text(
                p.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'ClashDisplay',
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${p.exercises.length} exercises · ${p.durationMinutes} min · ${p.estimatedCalories} kcal · ${p.difficulty}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 10),

              Text(
                p.description,
                style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 14),
              const Divider(color: Color(0xFFE8E6EE)),

              // Exercises List (editable sets, reps & weights before assigning)
              const Text(
                'EXERCISE BREAKDOWN · EDIT SETS, REPS & WEIGHT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: ListView.separated(
                  itemCount: p.exercises.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final ex = p.exercises[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEDE9FE),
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
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  ex.title,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _setsCtrls[i],
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    labelText: 'Sets',
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _repsCtrls[i],
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    labelText: 'Reps',
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _weightCtrls[i],
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    labelText: 'Weight',
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    border: OutlineInputBorder(),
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
              ),

              const SizedBox(height: 14),
              const Divider(color: Color(0xFFE8E6EE)),
              const SizedBox(height: 8),

              // Assign to Client Section
              const Text(
                'ASSIGN TO CLIENT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),

              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: allClients.any((m) => m.id == _selectedMemberId)
                              ? _selectedMemberId
                              : (allClients.isNotEmpty ? allClients.first.id : 0),
                          isExpanded: true,
                          items: allClients.map((m) {
                            return DropdownMenuItem<int>(
                              value: m.id,
                              child: Text(
                                '${m.name} (${m.subscriptionTier.split(' ').first})',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedMemberId = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _handleAssign,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF683AD1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Assign Plan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
