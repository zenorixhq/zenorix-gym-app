import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_detail_modal.dart';
import 'package:fitnessapp/features/workout/viewmodels/workout_session_view_model.dart';
import 'package:flutter/material.dart';

class WorkoutLogExerciseCard extends StatelessWidget {
  final int exerciseIndex;
  final WorkoutExercise exercise;
  final WorkoutSessionViewModel viewModel;

  const WorkoutLogExerciseCard({
    super.key,
    required this.exerciseIndex,
    required this.exercise,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final sets = viewModel.getSetLogsForExercise(exerciseIndex);
    final restSeconds = viewModel.getExerciseRestSeconds(exerciseIndex);
    final note = viewModel.getExerciseNote(exerciseIndex);
    final validRestOptions = const [0, 30, 45, 60, 90, 120, 180];
    final currentRest =
        validRestOptions.contains(restSeconds) ? restSeconds : 90;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Thumb + Title/Meta + ⓘ Info Button
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  exercise.image,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Image.asset(
                    'assets/images/workout/exercise.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => ExerciseDetailModal.show(context, exercise),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${exercise.equipment} · ${exercise.primaryMuscle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => ExerciseDetailModal.show(context, exercise),
                tooltip: 'About ${exercise.title}',
                icon: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.purpleBright,
                  ),
                ),
              ),
            ],
          ),

          if (note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                'Note: $note',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF475569),
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Table Header: Set | Previous | kg | Reps | Done
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    'Set',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Previous',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Center(
                    child: Text(
                      'kg',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 56,
                  child: Center(
                    child: Text(
                      'Reps',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Center(
                    child: Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 8, color: Color(0xFFF1F5F9)),

          // Set Rows
          ...List.generate(sets.length, (j) {
            final row = sets[j];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: row.done
                    ? AppColors.purpleBright.withValues(alpha: 0.06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text(
                      '${j + 1}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      row.previous,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    height: 32,
                    child: _KeypadValuePill(
                      key: ValueKey('kg_${exerciseIndex}_$j'),
                      value: row.weight % 1 == 0
                          ? row.weight.toStringAsFixed(0)
                          : row.weight.toStringAsFixed(1),
                      onTap: () => _openKeypad(
                        context,
                        setIndex: j,
                        isWeight: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 56,
                    height: 32,
                    child: _KeypadValuePill(
                      key: ValueKey('reps_${exerciseIndex}_$j'),
                      value: '${row.reps}',
                      onTap: () => _openKeypad(
                        context,
                        setIndex: j,
                        isWeight: false,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Center(
                      child: InkWell(
                        onTap: () => viewModel.toggleSetDone(exerciseIndex, j),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: row.done
                                ? AppColors.purpleBright
                                : const Color(0xFFF8FAFC),
                            border: Border.all(
                              color: row.done
                                  ? AppColors.purpleBright
                                  : const Color(0xFFCBD5E1),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            row.done ? Icons.check_rounded : Icons.circle_outlined,
                            size: 15,
                            color: row.done
                                ? Colors.white
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 10),

          // Actions Row: + Add set | Rest dropdown | Note
          Row(
            children: [
              TextButton(
                onPressed: () => viewModel.addSetToExercise(exerciseIndex),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.purpleBright,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  backgroundColor: const Color(0xFFF5F3FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  '+ Add set',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              if (sets.length > 1) ...[
                const SizedBox(width: 6),
                TextButton(
                  onPressed: () => viewModel.removeSetFromExercise(
                    exerciseIndex,
                    sets.length - 1,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    backgroundColor: const Color(0xFFF8FAFC),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    '− Set',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(width: 10),
              const Text(
                'Rest',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: DropdownButton<int>(
                  value: currentRest,
                  isDense: true,
                  underline: const SizedBox(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                  items: validRestOptions
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s == 0 ? 'Off' : '$s s'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      viewModel.setExerciseRestSeconds(exerciseIndex, v);
                    }
                  },
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _showNoteDialog(context, note),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF475569),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  backgroundColor: const Color(0xFFF8FAFC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  note.isEmpty ? 'Note' : 'Edit note',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showNoteDialog(BuildContext context, String currentNote) async {
    final ctrl = TextEditingController(text: currentNote);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${exercise.title} Note'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Add form cues or weight notes...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null) {
      viewModel.setExerciseNote(exerciseIndex, res);
    }
  }
  Future<void> _openKeypad(
    BuildContext context, {
    required int setIndex,
    required bool isWeight,
  }) async {
    final logs = viewModel.getSetLogsForExercise(exerciseIndex);
    if (setIndex < 0 || setIndex >= logs.length) return;
    final row = logs[setIndex];
    final initialText = isWeight
        ? (row.weight % 1 == 0
            ? row.weight.toStringAsFixed(0)
            : row.weight.toStringAsFixed(1))
        : '${row.reps}';

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _SetNumericKeypadSheet(
        title: isWeight
            ? '${exercise.title} · Set ${setIndex + 1} (kg)'
            : '${exercise.title} · Set ${setIndex + 1} (Reps)',
        isWeight: isWeight,
        initialValue: initialText,
        onValueChanged: (raw) {
          if (isWeight) {
            final parsed = double.tryParse(raw);
            if (parsed != null && parsed >= 0) {
              viewModel.updateSetValues(
                exerciseIndex,
                setIndex,
                weight: parsed,
              );
            }
          } else {
            final parsed = int.tryParse(raw);
            if (parsed != null && parsed >= 1) {
              viewModel.updateSetValues(
                exerciseIndex,
                setIndex,
                reps: parsed,
              );
            }
          }
        },
      ),
    );
  }
}

class _KeypadValuePill extends StatelessWidget {
  final String value;
  final VoidCallback onTap;

  const _KeypadValuePill({
    super.key,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
      ),
    );
  }
}

class _SetNumericKeypadSheet extends StatefulWidget {
  final String title;
  final bool isWeight;
  final String initialValue;
  final ValueChanged<String> onValueChanged;

  const _SetNumericKeypadSheet({
    required this.title,
    required this.isWeight,
    required this.initialValue,
    required this.onValueChanged,
  });

  @override
  State<_SetNumericKeypadSheet> createState() => _SetNumericKeypadSheetState();
}

class _SetNumericKeypadSheetState extends State<_SetNumericKeypadSheet> {
  late String _buffer;
  bool _replaceOnFirstDigit = true;

  @override
  void initState() {
    super.initState();
    _buffer = widget.initialValue;
  }

  String _formatDouble(double v) {
    if (v <= 0) return '0';
    return v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  void _step(double delta) {
    setState(() {
      _replaceOnFirstDigit = false;
      if (widget.isWeight) {
        final cur = double.tryParse(_buffer) ?? 0.0;
        final next = (cur + delta).clamp(0.0, 999.0);
        _buffer = _formatDouble(next);
      } else {
        final cur = int.tryParse(_buffer) ?? 1;
        final next = (cur + delta.round()).clamp(1, 999);
        _buffer = '$next';
      }
    });
    widget.onValueChanged(_buffer);
  }

  void _append(String ch) {
    setState(() {
      if (ch == '.') {
        if (!widget.isWeight) return;
        if (_replaceOnFirstDigit) {
          _buffer = '0.';
          _replaceOnFirstDigit = false;
        } else if (!_buffer.contains('.')) {
          _buffer = _buffer.isEmpty ? '0.' : '$_buffer.';
        }
        return;
      }

      if (_replaceOnFirstDigit) {
        _buffer = ch;
        _replaceOnFirstDigit = false;
      } else {
        if (_buffer == '0') {
          _buffer = ch;
        } else if (_buffer.length < 6) {
          _buffer = '$_buffer$ch';
        }
      }
    });
    widget.onValueChanged(_buffer);
  }

  void _backspace() {
    setState(() {
      _replaceOnFirstDigit = false;
      if (_buffer.length <= 1) {
        _buffer = widget.isWeight ? '0' : '1';
      } else {
        _buffer = _buffer.substring(0, _buffer.length - 1);
      }
    });
    widget.onValueChanged(_buffer);
  }

  @override
  Widget build(BuildContext context) {
    final stepLabel = widget.isWeight ? '2.5' : '1';
    final stepDelta = widget.isWeight ? 2.5 : 1.0;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 8),
            // Live value + - / + step buttons
            Row(
              children: [
                _StepPill(
                  label: '-$stepLabel',
                  onTap: () => _step(-stepDelta),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F7FB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.purpleBright.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      widget.isWeight ? '$_buffer kg' : '$_buffer reps',
                      style: const TextStyle(
                        fontFamily: 'ClashDisplay',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _StepPill(
                  label: '+$stepLabel',
                  isPrimary: true,
                  onTap: () => _step(stepDelta),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 4x3 Numeric Keypad Grid
            for (final rowKeys in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['.', '0', '⌫'],
            ]) ...[
              Row(
                children: [
                  for (var i = 0; i < rowKeys.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _KeypadButton(
                        label: rowKeys[i],
                        enabled: rowKeys[i] != '.' || widget.isWeight,
                        onTap: () {
                          final k = rowKeys[i];
                          if (k == '⌫') {
                            _backspace();
                          } else {
                            _append(k);
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purpleBright,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    fontFamily: 'ClashDisplay',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _StepPill({
    required this.label,
    this.isPrimary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFFF1EAFB) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPrimary
                ? const Color(0xFFD8B4FE)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'ClashDisplay',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isPrimary ? const Color(0xFF60269A) : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _KeypadButton({
    required this.label,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFF8FAFC) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: enabled ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
          ),
        ),
      ),
    );
  }
}
