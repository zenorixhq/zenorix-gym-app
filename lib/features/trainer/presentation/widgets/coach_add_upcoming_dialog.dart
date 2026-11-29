import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';

class CoachAddUpcomingDialog extends StatefulWidget {
  final int initialMemberId;
  final String? initialExerciseName;

  const CoachAddUpcomingDialog({
    super.key,
    this.initialMemberId = 0,
    this.initialExerciseName,
  });

  static Future<void> show(
    BuildContext context, {
    int initialMemberId = 0,
    String? initialExerciseName,
    int initialCollectionIndex = 0,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => CoachAddUpcomingDialog(
        initialMemberId: initialMemberId,
        initialExerciseName: initialExerciseName,
      ),
    );
  }

  @override
  State<CoachAddUpcomingDialog> createState() => _CoachAddUpcomingDialogState();
}

class _CoachAddUpcomingDialogState extends State<CoachAddUpcomingDialog> {
  late int _selectedMemberId;
  String _selectedCategory = 'All';
  String? _selectedProgramId;
  late WorkoutExercise _selectedExercise;
  late DateTime _selectedDate;
  final _setsCtrl = TextEditingController(text: '3');
  final _repsCtrl = TextEditingController(text: '10');
  final _weightCtrl = TextEditingController(text: '60');

  static const List<String> _categories = [
    'All',
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
    'HIIT',
  ];

  @override
  void initState() {
    super.initState();
    _selectedMemberId = widget.initialMemberId;
    _selectedDate = DateTime.now();

    final allEx = WorkoutLibraryService.allExercises;
    if (widget.initialExerciseName != null) {
      _selectedExercise = allEx.firstWhere(
        (e) =>
            e.title.toLowerCase() == widget.initialExerciseName!.toLowerCase(),
        orElse: () => allEx.first,
      );
    } else {
      _selectedExercise = allEx.first;
    }

    _applyExerciseDefaults(_selectedExercise);
  }

  void _applyExerciseDefaults(WorkoutExercise ex) {
    _selectedExercise = ex;
    final (defSets, defReps) = CoachStudioService.resolveDefaultSetsRepsForExercise(ex.title);
    final rawSets = ex.sets.replaceAll(RegExp(r'[^0-9/]'), '').split('/').last;
    final rawReps = ex.reps.replaceAll(RegExp(r'[^0-9]'), '');
    final rawWeight = ex.recommendedWeight.split(' ').first;
    final resolvedWeight = rawWeight.isNotEmpty && rawWeight.toLowerCase() != 'bodyweight'
        ? rawWeight
        : CoachStudioService.resolveDefaultWeightForExercise(ex.title);

    _setsCtrl.text = rawSets.isNotEmpty && rawSets != '3' ? rawSets : defSets;
    _repsCtrl.text = rawReps.isNotEmpty && rawReps != '10' ? rawReps : defReps;
    _weightCtrl.text = resolvedWeight;
  }

  @override
  void dispose() {
    _setsCtrl.dispose();
    _repsCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  List<WorkoutExercise> _getFilteredExercises() {
    if (_selectedProgramId != null && _selectedProgramId != 'all') {
      final prog = WorkoutLibraryService.getProgramById(_selectedProgramId!);
      return prog.exercises;
    }

    if (_selectedCategory == 'All') {
      return WorkoutLibraryService.allExercises;
    }

    return WorkoutLibraryService.searchExercises(category: _selectedCategory);
  }

  Future<void> _handleSave() async {
    final sets = _setsCtrl.text.trim().isEmpty ? '3' : _setsCtrl.text.trim();
    final reps = _repsCtrl.text.trim().isEmpty ? '10' : _repsCtrl.text.trim();
    final weight = _weightCtrl.text.trim().isEmpty
        ? 'Bodyweight'
        : _weightCtrl.text.trim();

    await CoachStudioService.addUpcomingWorkout(
      memberId: _selectedMemberId,
      name: _selectedExercise.title,
      date: _formatDate(_selectedDate),
      sets: sets,
      reps: reps,
      weight: weight,
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added "${_selectedExercise.title}" ($sets sets × $reps reps @ $weight) to upcoming plans!',
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ptClients = CoachStudioService.membersNotifier.value
        .where((m) => m.isPTClient)
        .toList();
    final filteredExercises = _getFilteredExercises();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WORKOUT LIBRARY SCHEDULER',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64419D),
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Add Upcoming Plan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close,
                        size: 20, color: Color(0xFF64748B)),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Select PT Client
                      const Text(
                        'PT Client',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<int>(
                        value: ptClients.any((m) => m.id == _selectedMemberId)
                            ? _selectedMemberId
                            : (ptClients.isNotEmpty ? ptClients.first.id : 0),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.md)),
                        ),
                        items: ptClients.map((m) {
                          return DropdownMenuItem<int>(
                            value: m.id,
                            child: Text(m.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedMemberId = val);
                          }
                        },
                      ),
                      const SizedBox(height: 14),

                      // Select Source: By Program OR By Muscle Group
                      const Text(
                        'Filter by Workout Program (Optional)',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<String?>(
                        value: _selectedProgramId,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.md)),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Workout Programs (Central Library)'),
                          ),
                          ...WorkoutLibraryService.programs.map((p) {
                            return DropdownMenuItem<String?>(
                              value: p.id,
                              child: Text(p.title),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedProgramId = val;
                            final list = _getFilteredExercises();
                            if (list.isNotEmpty) {
                              _applyExerciseDefaults(list.first);
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),

                      // Muscle Group Chips
                      if (_selectedProgramId == null) ...[
                        const Text(
                          'MUSCLE GROUP',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.8),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _categories.map((cat) {
                              final isSel = _selectedCategory == cat;
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(cat),
                                  selected: isSel,
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedCategory = cat;
                                      final list = _getFilteredExercises();
                                      if (list.isNotEmpty) {
                                        _applyExerciseDefaults(list.first);
                                      }
                                    });
                                  },
                                  selectedColor: const Color(0xFF7039C9),
                                  backgroundColor: const Color(0xFFF1F5F9),
                                  labelStyle: TextStyle(
                                    color: isSel
                                        ? Colors.white
                                        : const Color(0xFF334155),
                                    fontWeight: isSel
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Select Exercise
                      const Text(
                        'Select Movement / Exercise',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<WorkoutExercise>(
                        value: filteredExercises.any(
                                (e) => e.title == _selectedExercise.title)
                            ? filteredExercises.firstWhere(
                                (e) => e.title == _selectedExercise.title)
                            : (filteredExercises.isNotEmpty
                                ? filteredExercises.first
                                : null),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.md)),
                        ),
                        items: filteredExercises.map((e) {
                          return DropdownMenuItem<WorkoutExercise>(
                            value: e,
                            child: Text(
                              '${e.title} (${e.category})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _applyExerciseDefaults(val));
                          }
                        },
                      ),
                      const SizedBox(height: 14),

                      // Date Picker
                      const Text(
                        'Scheduled Date',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () async {
                          final now = DateTime.now();
                          final today = DateTime(now.year, now.month, now.day);
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
                            firstDate: today,
                            lastDate: today.add(const Duration(days: 60)),
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDate(_selectedDate),
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              const Icon(Icons.calendar_today,
                                  size: 16, color: Color(0xFF7C3AED)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Prescription Targets (Sets / Reps / Weight)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Sets',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: _setsCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: '3',
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.md)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Reps',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: _repsCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: '10',
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.md)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Weight (kg)',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: _weightCtrl,
                                  decoration: InputDecoration(
                                    hintText: '60 / Bodyweight',
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.md)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Coach Cue Tip Preview
                      if (_selectedExercise.proTip.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F3FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFDDD6FE)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.tips_and_updates_rounded,
                                  size: 16, color: Color(0xFF7C3AED)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Library Cue: ${_selectedExercise.proTip}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF5B21B6),
                                      fontStyle: FontStyle.italic),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(color: Color(0xFF64748B))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF683AD1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Add Plan',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay'),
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
