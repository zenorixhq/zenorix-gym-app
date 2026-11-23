import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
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

  @override
  void initState() {
    super.initState();
    final ptClients = CoachStudioService.membersNotifier.value
        .where((m) => m.isPTClient)
        .toList();
    if (widget.initialMemberId != null &&
        ptClients.any((m) => m.id == widget.initialMemberId)) {
      _selectedMemberId = widget.initialMemberId!;
    } else if (ptClients.isNotEmpty) {
      _selectedMemberId = ptClients.first.id;
    } else {
      _selectedMemberId = 0;
    }
  }

  Future<void> _handleAssign() async {
    final memberName = CoachStudioService.membersNotifier.value
        .firstWhere((m) => m.id == _selectedMemberId,
            orElse: () => CoachStudioService.membersNotifier.value.first)
        .name;

    await CoachStudioService.assignWorkoutProgram(
      widget.program,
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
    final ptClients = CoachStudioService.membersNotifier.value
        .where((m) => m.isPTClient)
        .toList();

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

              // Exercises List
              const Text(
                'EXERCISE BREAKDOWN',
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
                      child: Row(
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ex.title,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                Text(
                                  '${ex.sets} · ${ex.reps} · ${ex.recommendedWeight}',
                                  style: const TextStyle(
                                      fontSize: 11, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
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
                'ASSIGN TO PT CLIENT',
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
                          value: ptClients.any((m) => m.id == _selectedMemberId)
                              ? _selectedMemberId
                              : (ptClients.isNotEmpty ? ptClients.first.id : 0),
                          isExpanded: true,
                          items: ptClients.map((m) {
                            return DropdownMenuItem<int>(
                              value: m.id,
                              child: Text(
                                m.name,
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
