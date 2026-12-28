import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:flutter/material.dart';

class CoachPostSessionDialog extends StatefulWidget {
  final String trainerName;
  final bool isAdminMode;

  const CoachPostSessionDialog({
    super.key,
    this.trainerName = 'Georgia Miller',
    this.isAdminMode = false,
  });

  static Future<GymClassItem?> show(
    BuildContext context, {
    String trainerName = 'Georgia Miller',
    bool isAdminMode = false,
  }) {
    return showDialog<GymClassItem>(
      context: context,
      builder: (_) => CoachPostSessionDialog(
        trainerName: trainerName,
        isAdminMode: isAdminMode,
      ),
    );
  }

  @override
  State<CoachPostSessionDialog> createState() => _CoachPostSessionDialogState();
}

class _CoachPostSessionDialogState extends State<CoachPostSessionDialog> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _caloriesController = TextEditingController(text: '450–600 kcal');

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 30);
  String _selectedCategory = 'Strength';
  int _durationMinutes = 60;
  String _intensity = 'High';
  int _maxCapacity = 15;
  String? _errorMsg;
  bool _isPosting = false;
  static const String _groupSessionOption = 'Group session';
  String _selectedTarget = _groupSessionOption;
  late String _selectedTrainerName;

  bool get _isAdmin => widget.isAdminMode || AuthService.isAdmin;

  List<String> get _trainerOptions {
    final seen = <String>{};
    final list = <String>[];
    for (final t in GymClassesService.trainersNotifier.value) {
      if (seen.add(t.name.toLowerCase())) list.add(t.name);
    }
    for (final s in AdminService.staffNotifier.value) {
      final n = s.name.trim();
      if (n.isNotEmpty && seen.add(n.toLowerCase())) list.add(n);
    }
    return list;
  }

  final List<String> _categories = [
    'Strength',
    'HIIT',
    'Yoga',
    'Cycling',
    'Boxing',
    'PT',
  ];

  final List<int> _durations = [30, 45, 60, 75, 90];
  final List<String> _intensities = ['Moderate', 'High', 'Very high'];

  /// Returns `'Group session'` followed by eligible client names (scoped to the
  /// trainer's gym branch when logged in as a trainer, or all clients for admin).
  List<String> get _sessionTargetOptions {
    final trainerBranch = GymBranches.shortName(
      UserProfileService.currentProfile.gymBranch,
    );
    final isAdmin = AuthService.isAdmin;
    final seen = <String>{};
    final clients = <String>[];

    for (final m in CoachStudioService.membersNotifier.value) {
      if (!isAdmin && GymBranches.shortName(m.gymBranch) != trainerBranch) {
        continue;
      }
      final name = m.name.trim();
      if (name.isNotEmpty && seen.add(name.toLowerCase())) {
        clients.add(name);
      }
    }
    for (final m in AdminService.membersNotifier.value) {
      if (!isAdmin && GymBranches.shortName(m.gymBranch) != trainerBranch) {
        continue;
      }
      final name = m.name.trim();
      if (name.isNotEmpty && seen.add(name.toLowerCase())) {
        clients.add(name);
      }
    }
    return [_groupSessionOption, ...clients];
  }

  String get _trainerName => _isAdmin
      ? _selectedTrainerName
      : (widget.trainerName.trim().isNotEmpty
          ? widget.trainerName.trim()
          : 'Georgia Miller');

  @override
  void initState() {
    super.initState();
    _selectedTrainerName = widget.trainerName.trim().isNotEmpty
        ? widget.trainerName.trim()
        : 'Georgia Miller';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  String _formatDateLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    if (target == today) {
      return 'Today, ${d.day} ${months[d.month - 1]}';
    }
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
  }

  String _formatDateIso(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String _formatTimeLabel(TimeOfDay t) {
    final hour12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final min = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour12.toString().padLeft(2, '0')}:$min $period';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(firstDate) ? firstDate : _selectedDate,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7C3AED),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7C3AED),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _handlePost() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorMsg = 'Please enter a class / session title.');
      return;
    }

    final time = _formatTimeLabel(_selectedTime);
    final dateIso = _formatDateIso(_selectedDate);
    final isGroupSession = _isAdmin || _selectedTarget == _groupSessionOption;
    final description = _descController.text.trim().isEmpty
        ? 'High energy training session coached by $_trainerName.'
        : _descController.text.trim();

    setState(() {
      _errorMsg = null;
      _isPosting = true;
    });

    final newClass = GymClassItem(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      instructor: _trainerName,
      category: (!isGroupSession || _selectedCategory == 'PT') ? 'PT' : 'Class',
      categoryTag: _selectedCategory,
      time: time,
      durationMinutes: _durationMinutes,
      intensity: _intensity,
      caloriesBurn: _caloriesController.text.trim().isEmpty ? '450–600 kcal' : _caloriesController.text.trim(),
      description: description,
      availableSlots: [time],
      imageTag: _selectedCategory.toLowerCase(),
      maxCapacity: isGroupSession ? _maxCapacity : 1,
      bookedCount: 0,
      scheduledDate: dateIso,
    );

    await GymClassesService.postClass(
      newClass,
      targetClientName: isGroupSession ? null : _selectedTarget,
    );

    if (mounted) {
      Navigator.of(context).pop(newClass);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isGroupSession
                ? 'Posted "$title" for ${_formatDateLabel(_selectedDate)} at $time!'
                : 'Scheduled "$title" for $_selectedTarget on ${_formatDateLabel(_selectedDate)} at $time!',
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final targetOptions = _sessionTargetOptions;
    final activeTarget = targetOptions.contains(_selectedTarget)
        ? _selectedTarget
        : _groupSessionOption;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title & Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'COACH STUDIO · ${_trainerName.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7C3AED),
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Post New Class / Session',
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
              const SizedBox(height: 14),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isAdmin) ...[
                        // ── Admin View: Group Session + Assign Trainer only ──────────
                        const Text(
                          'SESSION TYPE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F3FF),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: const Color(0xFFDDD6FE)),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.groups_rounded,
                                size: 16,
                                color: Color(0xFF7C3AED),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Group session',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF5B21B6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'ASSIGN TRAINER',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _trainerOptions.contains(_selectedTrainerName)
                                  ? _selectedTrainerName
                                  : _trainerOptions.first,
                              isExpanded: true,
                              items: _trainerOptions
                                  .map(
                                    (tName) => DropdownMenuItem(
                                      value: tName,
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.sports_gymnastics_rounded,
                                            size: 15,
                                            color: Color(0xFF7C3AED),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            tName,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedTrainerName = val);
                                }
                              },
                            ),
                          ),
                        ),
                      ] else ...[
                        // ── Trainer View: Client or Group session selector ───────────
                        const Text(
                          'CLIENT OR GROUP SESSION',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: activeTarget,
                              isExpanded: true,
                              items: targetOptions.map((option) {
                                final isGroup = option == _groupSessionOption;
                                return DropdownMenuItem(
                                  value: option,
                                  child: Row(
                                    children: [
                                      Icon(
                                        isGroup
                                            ? Icons.groups_rounded
                                            : Icons.person_rounded,
                                        size: 15,
                                        color: const Color(0xFF7C3AED),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        option,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedTarget = val;
                                    if (val != _groupSessionOption) {
                                      _selectedCategory = 'PT';
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),

                      // Session Title
                      const Text(
                        'SESSION TITLE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _titleController,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: 'e.g. Sunset HIIT & Core Blast',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Date & Time Picker Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'SESSION DATE',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF64748B),
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: _pickDate,
                                  borderRadius: BorderRadius.circular(AppRadii.md),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(AppRadii.md),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF7C3AED)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _formatDateLabel(_selectedDate),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TIME SLOT',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF64748B),
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: _pickTime,
                                  borderRadius: BorderRadius.circular(AppRadii.md),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(AppRadii.md),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded, size: 16, color: Color(0xFF7C3AED)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _formatTimeLabel(_selectedTime),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Category Row
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CATEGORY',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCategory,
                                isExpanded: true,
                                items: _categories.map((c) {
                                  return DropdownMenuItem(value: c, child: Text(c));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedCategory = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Duration & Intensity Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DURATION',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF64748B),
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(AppRadii.md),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<int>(
                                      value: _durationMinutes,
                                      isExpanded: true,
                                      items: _durations.map((d) {
                                        return DropdownMenuItem(value: d, child: Text('$d min'));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setState(() => _durationMinutes = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'INTENSITY',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF64748B),
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(AppRadii.md),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _intensity,
                                      isExpanded: true,
                                      items: _intensities.map((i) {
                                        return DropdownMenuItem(value: i, child: Text(i));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setState(() => _intensity = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Calories & Capacity Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ESTIMATED CALORIES',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF64748B),
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _caloriesController,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                  decoration: InputDecoration(
                                    hintText: '450–600 kcal',
                                    filled: true,
                                    fillColor: const Color(0xFFF8FAFC),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(AppRadii.md),
                                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_isAdmin || activeTarget == _groupSessionOption) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Flexible(
                                        child: Text(
                                          'MAX CAPACITY',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF64748B),
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$_maxCapacity spots',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF7C3AED),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: const Color(0xFF7C3AED),
                                      thumbColor: const Color(0xFF7C3AED),
                                    ),
                                    child: Slider(
                                      value: _maxCapacity.toDouble(),
                                      min: 2,
                                      max: 30,
                                      divisions: 28,
                                      onChanged: (v) => setState(() => _maxCapacity = v.round()),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Description
                      const Text(
                        'DESCRIPTION / COACH NOTES',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _descController,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Outline focus, equipment needed, and requirements...',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),

                      if (_errorMsg != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _errorMsg!,
                          style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Post Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isPosting ? null : _handlePost,
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: Text(
                    _isPosting ? 'Posting Session...' : 'Post Class to Schedule',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF683AD1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
