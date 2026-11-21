import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:flutter/material.dart';

class CoachAddUpcomingDialog extends StatefulWidget {
  final int initialMemberId;
  final int initialCollectionIndex;

  const CoachAddUpcomingDialog({
    super.key,
    this.initialMemberId = 0,
    this.initialCollectionIndex = 0,
  });

  static Future<void> show(
    BuildContext context, {
    int initialMemberId = 0,
    int initialCollectionIndex = 0,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => CoachAddUpcomingDialog(
        initialMemberId: initialMemberId,
        initialCollectionIndex: initialCollectionIndex,
      ),
    );
  }

  @override
  State<CoachAddUpcomingDialog> createState() => _CoachAddUpcomingDialogState();
}

class _CoachAddUpcomingDialogState extends State<CoachAddUpcomingDialog> {
  late int _selectedMemberId;
  late int _selectedCollectionIdx;
  late String _selectedExercise;
  late DateTime _selectedDate;
  final _setsCtrl = TextEditingController(text: '3');
  final _repsCtrl = TextEditingController(text: '12');
  final _weightCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedMemberId = widget.initialMemberId;
    _selectedCollectionIdx = widget.initialCollectionIndex.clamp(
      0,
      CoachStudioService.collections.length - 1,
    );
    _selectedExercise = CoachStudioService
        .collections[_selectedCollectionIdx].exercises.first;
    _selectedDate = DateTime.now();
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

  Future<void> _handleSave() async {
    final sets = _setsCtrl.text.trim().isEmpty ? '3' : _setsCtrl.text.trim();
    final reps = _repsCtrl.text.trim().isEmpty ? '12' : _repsCtrl.text.trim();
    final weight = _weightCtrl.text.trim();

    await CoachStudioService.addUpcomingWorkout(
      memberId: _selectedMemberId,
      name: _selectedExercise,
      date: _formatDate(_selectedDate),
      sets: sets,
      reps: reps,
      weight: weight,
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added $_selectedExercise to upcoming workouts!'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = CoachStudioService.membersNotifier.value
        .where((m) => m.isPTClient)
        .toList();
    final collection = CoachStudioService.collections[_selectedCollectionIdx];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Workout',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF0F172A),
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

                // Select PT Client
                const Text(
                  'PT Client',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  value: members.any((m) => m.id == _selectedMemberId)
                      ? _selectedMemberId
                      : members.first.id,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                  ),
                  items: members.map((m) {
                    return DropdownMenuItem<int>(
                      value: m.id,
                      child: Text(m.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedMemberId = val);
                  },
                ),
                const SizedBox(height: 14),

                // Select Workout Collection
                const Text(
                  'Workout Library',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  value: _selectedCollectionIdx,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                  ),
                  items: CoachStudioService.collections.asMap().entries.map((entry) {
                    return DropdownMenuItem<int>(
                      value: entry.key,
                      child: Text(entry.value.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedCollectionIdx = val;
                        _selectedExercise =
                            CoachStudioService.collections[val].exercises.first;
                      });
                    }
                  },
                ),
                const SizedBox(height: 14),

                // Select Exercise
                const Text(
                  'Exercise',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: collection.exercises.contains(_selectedExercise)
                      ? _selectedExercise
                      : collection.exercises.first,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                  ),
                  items: collection.exercises.map((name) {
                    return DropdownMenuItem<String>(
                      value: name,
                      child: Text(name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedExercise = val);
                  },
                ),
                const SizedBox(height: 14),

                // Date Picker
                const Text(
                  'Workout Date',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDate(_selectedDate)),
                        const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF7C3AED)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Prescription Row: Sets, Reps, Weight
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sets', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _setsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                          const Text('Reps', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _repsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                          const Text('Target kg', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              hintText: 'Optional',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Save button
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
                      'Add to upcoming workouts',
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
      ),
    );
  }
}
