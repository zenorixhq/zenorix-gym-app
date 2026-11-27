import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:flutter/material.dart';

class CoachWorkoutEditorDialog extends StatefulWidget {
  final int memberId;
  final String memberName;
  final CoachWorkoutPlan initialPlan;

  const CoachWorkoutEditorDialog({
    super.key,
    required this.memberId,
    required this.memberName,
    required this.initialPlan,
  });

  static Future<CoachWorkoutPlan?> show(
    BuildContext context, {
    required int memberId,
    required String memberName,
    required CoachWorkoutPlan initialPlan,
  }) {
    return showDialog<CoachWorkoutPlan>(
      context: context,
      builder: (ctx) => CoachWorkoutEditorDialog(
        memberId: memberId,
        memberName: memberName,
        initialPlan: initialPlan,
      ),
    );
  }

  @override
  State<CoachWorkoutEditorDialog> createState() => _CoachWorkoutEditorDialogState();
}

class _CoachWorkoutEditorDialogState extends State<CoachWorkoutEditorDialog> {
  late TextEditingController _titleController;
  late List<_ExerciseRowControllers> _exerciseControllers;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialPlan.title);
    _exerciseControllers = widget.initialPlan.exercises
        .map((e) {
          final resolvedWeight = e.weight.isNotEmpty
              ? e.weight
              : CoachStudioService.resolveDefaultWeightForExercise(e.name);
          return _ExerciseRowControllers(
            nameCtrl: TextEditingController(text: e.name),
            targetCtrl: TextEditingController(text: e.target),
            weightCtrl: TextEditingController(text: resolvedWeight),
            cueCtrl: TextEditingController(text: e.cue),
          );
        })
        .toList();
    if (_exerciseControllers.isEmpty) {
      _addExercise();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final c in _exerciseControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addExercise() {
    setState(() {
      _exerciseControllers.add(_ExerciseRowControllers(
        nameCtrl: TextEditingController(text: ''),
        targetCtrl: TextEditingController(text: '3 × 12'),
        weightCtrl: TextEditingController(text: ''),
        cueCtrl: TextEditingController(text: ''),
      ));
    });
  }

  void _removeExercise(int index) {
    if (_exerciseControllers.length <= 1) return;
    setState(() {
      final removed = _exerciseControllers.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorMsg = 'Please enter a plan name.');
      return;
    }

    final exercises = <CoachExercise>[];
    for (final c in _exerciseControllers) {
      final name = c.nameCtrl.text.trim();
      final target = c.targetCtrl.text.trim();
      final weight = c.weightCtrl.text.trim().isEmpty || c.weightCtrl.text.trim().toLowerCase() == 'bodyweight'
          ? CoachStudioService.resolveDefaultWeightForExercise(name)
          : c.weightCtrl.text.trim();
      final cue = c.cueCtrl.text.trim();
      if (name.isNotEmpty && target.isNotEmpty) {
        exercises.add(CoachExercise(name: name, target: target, weight: weight, cue: cue));

        // Synchronize updated weight, sets & reps directly into ProgressiveOverloadService
        final wNum = double.tryParse(weight.replaceAll(RegExp(r'[^0-9.]'), ''));
        final (parsedSets, parsedReps) = CoachStudioService.resolveDefaultSetsRepsForExercise(
          name,
          explicitTarget: target,
        );
        if (wNum != null && wNum > 0) {
          ProgressiveOverloadService.updateWeight(
            name,
            wNum,
            newSets: int.tryParse(parsedSets) ?? 3,
            newReps: int.tryParse(parsedReps) ?? 10,
          );
        }
      }
    }

    if (exercises.isEmpty) {
      setState(() => _errorMsg = 'Add at least one valid exercise.');
      return;
    }

    final updatedPlan = CoachWorkoutPlan(
      title: title,
      category: widget.initialPlan.category,
      duration: widget.initialPlan.duration,
      exercises: exercises,
    );

    await CoachStudioService.setMemberCustomPlan(widget.memberId, updatedPlan);

    if (mounted) {
      Navigator.pop(context, updatedPlan);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated workout plan for ${widget.memberName}!'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
              // Top title & close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PERSONAL TRAINING · ${widget.memberName.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7C3AED),
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Set Workout Plan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Plan Name Input
              TextField(
                controller: _titleController,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Plan Name',
                  hintText: 'e.g. Upper body strength',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
              ),

              const SizedBox(height: 16),
              const Text(
                'EXERCISES & COACH CUES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),

              // Exercises List
              Expanded(
                child: ListView.separated(
                  itemCount: _exerciseControllers.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final row = _exerciseControllers[i];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Exercise ${i + 1}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF7C3AED),
                                ),
                              ),
                              const Spacer(),
                              if (_exerciseControllers.length > 1)
                                InkWell(
                                  onTap: () => _removeExercise(i),
                                  child: const Text(
                                    'Remove',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFEF4444),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: row.nameCtrl,
                            decoration: InputDecoration(
                              hintText: 'Movement (e.g. Dumbbell press)',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: TextField(
                                  controller: row.targetCtrl,
                                  decoration: InputDecoration(
                                    labelText: 'Sets × Reps',
                                    hintText: '3 × 10',
                                    isDense: true,
                                    contentPadding:
                                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 5,
                                child: TextField(
                                  controller: row.weightCtrl,
                                  decoration: InputDecoration(
                                    labelText: 'Weight',
                                    hintText: '60 / Bodyweight',
                                    isDense: true,
                                    contentPadding:
                                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: row.cueCtrl,
                            decoration: InputDecoration(
                              labelText: 'Coach cue (optional)',
                              hintText: 'e.g. Full lockout, controlled negative',
                              isDense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Add Exercise Button
              OutlinedButton.icon(
                onPressed: _addExercise,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Exercise'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7C3AED),
                  side: const BorderSide(color: Color(0xFFC084FC)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                ),
              ),

              if (_errorMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMsg!,
                  style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                ),
              ],

              const SizedBox(height: 16),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF683AD1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Save Client Plan',
                    style: TextStyle(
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

class _ExerciseRowControllers {
  final TextEditingController nameCtrl;
  final TextEditingController targetCtrl;
  final TextEditingController weightCtrl;
  final TextEditingController cueCtrl;

  _ExerciseRowControllers({
    required this.nameCtrl,
    required this.targetCtrl,
    required this.weightCtrl,
    required this.cueCtrl,
  });

  void dispose() {
    nameCtrl.dispose();
    targetCtrl.dispose();
    weightCtrl.dispose();
    cueCtrl.dispose();
  }
}
