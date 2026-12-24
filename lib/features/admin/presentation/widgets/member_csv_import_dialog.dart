import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/admin/services/member_sheet_csv_service.dart';
import 'package:flutter/material.dart';

class MemberCsvImportDialog extends StatefulWidget {
  const MemberCsvImportDialog({super.key});

  static Future<int?> show(BuildContext context) {
    return showDialog<int>(
      context: context,
      builder: (_) => const MemberCsvImportDialog(),
    );
  }

  @override
  State<MemberCsvImportDialog> createState() => _MemberCsvImportDialogState();
}

class _MemberCsvImportDialogState extends State<MemberCsvImportDialog> {
  final TextEditingController _csvCtrl = TextEditingController();
  String _selectedBranch = GymBranches.vyttila;
  List<MemberSheetImportRow> _previewRows = const [];
  bool _isImporting = false;

  @override
  void dispose() {
    _csvCtrl.dispose();
    super.dispose();
  }

  void _parsePreview() {
    setState(() {
      _previewRows = MemberSheetCsvService.parseCsv(
        _csvCtrl.text,
        defaultBranch: _selectedBranch,
      );
    });
  }

  Future<void> _importRows() async {
    if (_previewRows.isEmpty || _isImporting) return;
    setState(() => _isImporting = true);
    final count = await AdminService.bulkImportEnrollments(
      _previewRows.map((r) => r.record).toList(),
    );
    if (!mounted) return;
    Navigator.of(context).pop(count);
  }

  @override
  Widget build(BuildContext context) {
    final warningCount = _previewRows.where((r) => r.hasWarnings).length;

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Import Unit 45 Sheet (CSV)',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AdminTheme.textPrimary,
        ),
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Paste CSV rows exported from your Excel/Google Sheet:\nNAME, NUMBER, PACKAGE TYPE, DOA, DOJ, DOE, TRAINER (PT), EXECUTIVE, GMAIL ID, FREEZING',
                style: TextStyle(fontSize: 12, color: AdminTheme.textSecondary),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedBranch,
                decoration: InputDecoration(
                  labelText: 'Default Branch',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: GymBranches.all
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _selectedBranch = v);
                  if (_csvCtrl.text.trim().isNotEmpty) _parsePreview();
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _csvCtrl,
                maxLines: 6,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                decoration: InputDecoration(
                  hintText:
                      'NAME,NUMBER,PACKAGE TYPE,DOA,DOJ,DOE,TRAINER (PT),EXECUTIVE,GMAIL ID,FREEZING\n'
                      'MIDHUN,9633112680,12 M GYM + 3M ELITE PT,15-12-2026,15-12-2026,14-12-2027,GILRAJ,ARYA,midhun@gmail.com,',
                  hintStyle: const TextStyle(fontSize: 11, color: Colors.black38),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (_) {
                  if (_previewRows.isNotEmpty) {
                    setState(() => _previewRows = const []);
                  }
                },
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _parsePreview,
                  icon: const Icon(Icons.preview_outlined, size: 16),
                  label: const Text('Preview Rows'),
                ),
              ),
              if (_previewRows.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_previewRows.length} rows ready'
                        '${warningCount > 0 ? ' • $warningCount with warnings' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: warningCount > 0
                              ? const Color(0xFFB45309)
                              : const Color(0xFF15803D),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 180),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: _previewRows.length,
                          separatorBuilder: (_, _) => const Divider(height: 8),
                          itemBuilder: (_, idx) {
                            final row = _previewRows[idx];
                            final m = row.record;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${m.name} • ${m.plan}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      m.computedStatus,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AdminTheme.primaryPurple,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${m.phone.isEmpty ? 'No phone' : m.phone}'
                                  ' • DOJ: ${MemberSheetCsvService.formatSheetDate(m.joiningDate).isEmpty ? 'Pending' : MemberSheetCsvService.formatSheetDate(m.joiningDate)}'
                                  ' • DOE: ${MemberSheetCsvService.formatSheetDate(m.expiryDateValue).isEmpty ? '—' : MemberSheetCsvService.formatSheetDate(m.expiryDateValue)}'
                                  '${m.freezeDays > 0 ? ' • Freeze ${m.freezeDays}d' : ''}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AdminTheme.textSecondary,
                                  ),
                                ),
                                for (final w in row.warnings)
                                  Text(
                                    '⚠ $w',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFB45309),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isImporting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminTheme.primaryPurple,
            foregroundColor: Colors.white,
          ),
          onPressed: (_previewRows.isEmpty || _isImporting) ? null : _importRows,
          child: Text(
            _isImporting
                ? 'Importing...'
                : 'Import ${_previewRows.isEmpty ? '' : '(${_previewRows.length})'}',
          ),
        ),
      ],
    );
  }
}
