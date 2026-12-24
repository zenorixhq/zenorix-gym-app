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

  Widget _dateTile(
    String label,
    DateTime? value,
    VoidCallback onTap, {
    VoidCallback? onClear,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFCBD5E1)),
            borderRadius: BorderRadius.circular(10),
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
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value != null
                          ? MemberSheetCsvService.formatSheetDate(value)
                          : 'Not set',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null && value != null)
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(Icons.close, size: 16, color: Colors.black45),
                )
              else
                const Icon(Icons.calendar_today_outlined, size: 14, color: Colors.black45),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 14, 18, 18 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.existing == null ? 'Add Member Enrollment' : 'Edit Member Enrollment',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Member Name *',
                hintText: 'e.g. MIDHUN or DR ROCKY & AISHWARYA',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _branch,
                    decoration: const InputDecoration(
                      labelText: 'Branch',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: GymBranches.all
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _branch = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Gmail ID (for auto-linking app account)',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _packageCtrl,
              decoration: const InputDecoration(
                labelText: 'Package Type',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _recomputeDoe(),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _packagePresets
                  .map(
                    (preset) => ActionChip(
                      label: Text(preset, style: const TextStyle(fontSize: 11)),
                      onPressed: () {
                        setState(() => _packageCtrl.text = preset);
                        _recomputeDoe();
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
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
                const SizedBox(width: 6),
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
                const SizedBox(width: 6),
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
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _trainerCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Trainer (PT / FREELANCE)',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _executiveCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Executive',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 130,
                  child: TextField(
                    controller: _freezeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Freeze Days',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _recomputeDoe(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primaryPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saving ? null : _save,
                child: Text(
                  _saving ? 'Saving...' : 'Save Enrollment',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
