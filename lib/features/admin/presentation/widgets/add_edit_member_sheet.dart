import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/admin/services/member_sheet_csv_service.dart';
import 'package:flutter/material.dart';

class AddEditMemberSheet extends StatefulWidget {
  final AdminMemberRecord? existing;

  const AddEditMemberSheet({super.key, this.existing});

  static Future<bool?> show(
    BuildContext context, {
    AdminMemberRecord? existing,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => AddEditMemberSheet(existing: existing),
    );
  }

  @override
  State<AddEditMemberSheet> createState() => _AddEditMemberSheetState();
}

class _AddEditMemberSheetState extends State<AddEditMemberSheet> {
  static const List<String> _packagePresets = [
    '1 M GYM',
    '3 M GYM',
    '6 M GYM',
    '12 M GYM',
    '12 M GYM + 3M ELITE PT',
    '1 M ELITE PT',
    '3 M GYM + 3M PT',
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _packageCtrl;
  late final TextEditingController _trainerCtrl;
  late final TextEditingController _executiveCtrl;
  late final TextEditingController _freezeCtrl;
  late final TextEditingController _notesCtrl;

  late String _branch;
  DateTime? _doa;
  DateTime? _doj;
  DateTime? _doe;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _emailCtrl = TextEditingController(text: e?.email ?? '');
    _packageCtrl = TextEditingController(text: e?.plan ?? '3 M GYM');
    _trainerCtrl = TextEditingController(text: e?.assignedTrainer ?? '');
    _executiveCtrl = TextEditingController(text: e?.executiveName ?? '');
    _freezeCtrl = TextEditingController(
      text: (e?.freezeDays ?? 0) > 0 ? '${e!.freezeDays}' : '',
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _branch = GymBranches.normalize(e?.gymBranch ?? GymBranches.vyttila);
    _doa = e?.admissionDate ?? DateTime.now();
    _doj = e?.joiningDate;
    _doe = e?.expiryDateValue;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _packageCtrl.dispose();
    _trainerCtrl.dispose();
    _executiveCtrl.dispose();
    _freezeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _recomputeDoe() {
    if (_doj == null) return;
    final freeze = int.tryParse(_freezeCtrl.text.trim()) ?? 0;
    final computed = MemberSheetCsvService.computeExpiryDate(
      joiningDate: _doj,
      packageType: _packageCtrl.text.trim(),
      freezeDays: freeze,
    );
    if (computed != null) {
      setState(() => _doe = computed);
    }
  }

  Future<void> _pickDate({
    required DateTime? initial,
    required ValueChanged<DateTime?> onPicked,
    bool allowClear = false,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      onPicked(picked);
    } else if (allowClear && initial != null) {
      onPicked(null);
    }
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);

    final freezeDays = int.tryParse(_freezeCtrl.text.trim()) ?? 0;
    final pkg = _packageCtrl.text.trim().isEmpty
        ? 'Monthly'
        : _packageCtrl.text.trim();
    final effectiveDoe = _doe ??
        MemberSheetCsvService.computeExpiryDate(
          joiningDate: _doj,
          packageType: pkg,
          freezeDays: freezeDays,
        );

    final base = AdminMemberRecord(
      id: widget.existing?.id ?? 'enroll_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      plan: pkg,
      expiryDate: effectiveDoe != null
          ? MemberSheetCsvService.formatDisplayDate(effectiveDoe)
          : (_doj == null ? 'Pending start' : '—'),
      status: 'Active',
      assignedTrainer: _trainerCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      gymBranch: _branch,
      daysSinceLastVisit: widget.existing?.daysSinceLastVisit ?? 0,
      lastVisitDate: _doj != null
          ? MemberSheetCsvService.formatDisplayDate(_doj)
          : 'Not started',
      email: MemberSheetCsvService.normalizeEmail(_emailCtrl.text),
      executiveName: _executiveCtrl.text.trim(),
      admissionDate: _doa,
      joiningDate: _doj,
      expiryDateValue: effectiveDoe,
      freezeDays: freezeDays,
      freezeStartDate: freezeDays > 0
          ? (widget.existing?.freezeStartDate ?? DateTime.now())
          : null,
      isJoint: name.contains('&'),
      linkedUserId: widget.existing?.linkedUserId,
      notes: _notesCtrl.text.trim(),
    );

    await AdminService.upsertMemberEnrollment(
      base.copyWith(status: base.computedStatus),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  InputDecoration _fieldDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AdminTheme.primaryPurple, width: 1.4),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF475569),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }

  Widget _dateTile(
    String label,
    DateTime? value,
    VoidCallback onTap, {
    VoidCallback? onClear,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value != null
                          ? MemberSheetCsvService.formatSheetDate(value)
                          : 'Not set',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: value != null
                            ? AdminTheme.textPrimary
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null && value != null)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(Icons.close_rounded,
                      size: 16, color: Color(0xFF94A3B8)),
                )
              else
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: Color(0xFF94A3B8)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.88;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle & header
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 12, 12),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.existing == null
                                  ? 'Add Member Enrollment'
                                  : 'Edit Member Enrollment',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Update contact, package dates, and trainer assignment',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        icon: const Icon(Icons.close_rounded,
                            color: Color(0xFF64748B), size: 22),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),

            // Scrollable form body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Member Details
                    _sectionHeader('Member Details'),
                    _fieldLabel('Member Name *'),
                    TextField(
                      controller: _nameCtrl,
                      decoration: _fieldDecoration(
                        hintText: 'e.g. MIDHUN or DR ROCKY & AISHWARYA',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Phone Number'),
                              TextField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: _fieldDecoration(
                                  hintText: '+91 98765 43210',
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
                              _fieldLabel('Branch'),
                              DropdownButtonFormField<String>(
                                initialValue: _branch,
                                decoration: _fieldDecoration(),
                                isExpanded: true,
                                items: GymBranches.all
                                    .map((b) => DropdownMenuItem(
                                          value: b,
                                          child: Text(
                                            b,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 13.5),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _branch = v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Gmail ID (for auto-linking app account)'),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _fieldDecoration(
                        hintText: 'member@gmail.com',
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 20),

                    // Section 2: Membership & Dates
                    _sectionHeader('Membership & Dates'),
                    _fieldLabel('Package Type'),
                    TextField(
                      controller: _packageCtrl,
                      decoration: _fieldDecoration(
                        hintText: 'Select a preset or type custom package',
                      ),
                      onChanged: (_) {
                        setState(() {});
                        _recomputeDoe();
                      },
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _packagePresets.map((preset) {
                        final isSelected = _packageCtrl.text.trim().toLowerCase() ==
                            preset.toLowerCase();
                        return ChoiceChip(
                          label: Text(
                            preset,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AdminTheme.primaryPurple
                                  : const Color(0xFF475569),
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: const Color(0xFFF3E8FF),
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: BorderSide(
                            color: isSelected
                                ? AdminTheme.primaryPurple
                                : const Color(0xFFE2E8F0),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          onSelected: (_) {
                            setState(() => _packageCtrl.text = preset);
                            _recomputeDoe();
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _dateTile(
                          'DOA (Admission)',
                          _doa,
                          () => _pickDate(
                            initial: _doa,
                            onPicked: (d) => setState(() => _doa = d),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _dateTile(
                          'DOJ (Joining)',
                          _doj,
                          () => _pickDate(
                            initial: _doj,
                            onPicked: (d) {
                              setState(() => _doj = d);
                              _recomputeDoe();
                            },
                          ),
                          onClear: () => setState(() => _doj = null),
                        ),
                        const SizedBox(width: 10),
                        _dateTile(
                          'DOE (Expiry)',
                          _doe,
                          () => _pickDate(
                            initial: _doe,
                            onPicked: (d) => setState(() => _doe = d),
                          ),
                          onClear: () => setState(() => _doe = null),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 20),

                    // Section 3: Assignment & Notes
                    _sectionHeader('Assignment & Notes'),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Trainer (PT / Freelance)'),
                              TextField(
                                controller: _trainerCtrl,
                                decoration: _fieldDecoration(
                                  hintText: 'Unassigned',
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
                              _fieldLabel('Executive'),
                              TextField(
                                controller: _executiveCtrl,
                                decoration: _fieldDecoration(
                                  hintText: 'Optional',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 124,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Freeze Days'),
                              TextField(
                                controller: _freezeCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _fieldDecoration(hintText: '0'),
                                onChanged: (_) => _recomputeDoe(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Notes'),
                              TextField(
                                controller: _notesCtrl,
                                decoration: _fieldDecoration(
                                  hintText: 'Add enrollment notes...',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Sticky footer action
            Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving ? 'Saving...' : 'Save Enrollment',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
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
