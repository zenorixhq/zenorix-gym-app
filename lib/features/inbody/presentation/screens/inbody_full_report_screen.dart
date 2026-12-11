import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/inbody_ai_summary_card.dart';
import 'package:fitnessapp/features/inbody/services/inbody_ai_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_pdf_exporter.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:flutter/material.dart';

class InBodyFullReportScreen extends StatefulWidget {
  const InBodyFullReportScreen({super.key});

  @override
  State<InBodyFullReportScreen> createState() => _InBodyFullReportScreenState();
}

class _InBodyFullReportScreenState extends State<InBodyFullReportScreen> {
  int _selectedIndex = 0;
  bool _exporting = false;

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> _exportPdf(InBodyRecord record, InBodyRecord? previous) async {
    setState(() => _exporting = true);
    try {
      final summary = InBodyAiService.getCached(record, previous: previous) ??
          await InBodyAiService.summarizeReport(
            current: record,
            previous: previous,
          );
      final name = UserProfileService.currentProfile.fullName.isNotEmpty
          ? UserProfileService.currentProfile.fullName
          : 'Unit 45 Member';
      await InBodyPdfExporter.exportAndShare(
        record: record,
        memberName: name,
        summary: summary,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not export PDF: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<InBodyRecord>>(
      valueListenable: InbodyService.scanHistoryNotifier,
      builder: (context, history, _) {
        final scans =
            history.isNotEmpty ? history : [InbodyService.latestRecordNotifier.value];
        final idx = _selectedIndex.clamp(0, scans.length - 1);
        final current = scans[idx];
        final previous = idx + 1 < scans.length ? scans[idx + 1] : null;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: const Text(
              'Complete InBody Report',
              style: TextStyle(
                fontFamily: 'ClashDisplay',
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: _exporting ? null : () => _exportPdf(current, previous),
                icon: _exporting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('Export PDF'),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (scans.length > 1) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: idx,
                        isExpanded: true,
                        items: List.generate(scans.length, (i) {
                          final s = scans[i];
                          return DropdownMenuItem(
                            value: i,
                            child: Text(
                              '${_formatDate(s.createdAt)} • ${s.weight.toStringAsFixed(1)} kg (${s.bodyFatPercent.toStringAsFixed(1)}% fat) [${s.source}]',
                              style: const TextStyle(fontSize: 13),
                            ),
                          );
                        }),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedIndex = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                InBodyAiSummaryCard(
                  recordOverride: current,
                  previousOverride: previous,
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildSectionCard(
                  title: '1. Body Composition Analysis',
                  rows: [
                    _ReportRow(
                      'Total Body Water',
                      '${current.totalBodyWaterKg.toStringAsFixed(1)} L (${current.waterContent.toStringAsFixed(1)}%)',
                      delta: previous != null
                          ? current.waterContent - previous.waterContent
                          : null,
                      unit: '%',
                    ),
                    _ReportRow(
                      'Protein',
                      '${(current.proteinKg ?? 0).toStringAsFixed(1)} kg',
                    ),
                    _ReportRow(
                      'Minerals',
                      '${(current.mineralKg ?? 0).toStringAsFixed(2)} kg',
                    ),
                    _ReportRow(
                      'Body Fat Mass',
                      '${current.bodyFatMassKg.toStringAsFixed(1)} kg',
                      delta: previous != null
                          ? current.bodyFatMassKg - previous.bodyFatMassKg
                          : null,
                      unit: 'kg',
                      lowerIsBetter: true,
                    ),
                    _ReportRow(
                      'Lean Body Mass (FFM)',
                      '${current.leanBodyMassKg.toStringAsFixed(1)} kg',
                      delta: previous != null
                          ? current.leanBodyMassKg - previous.leanBodyMassKg
                          : null,
                      unit: 'kg',
                    ),
                    _ReportRow(
                      'Total Weight',
                      '${current.weight.toStringAsFixed(1)} kg',
                      delta: previous != null
                          ? current.weight - previous.weight
                          : null,
                      unit: 'kg',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _buildSectionCard(
                  title: '2. Muscle-Fat & Obesity Analysis',
                  rows: [
                    _ReportRow(
                      'Skeletal Muscle Mass (SMM)',
                      '${current.muscleMass.toStringAsFixed(1)} kg',
                      delta: previous != null
                          ? current.muscleMass - previous.muscleMass
                          : null,
                      unit: 'kg',
                    ),
                    _ReportRow(
                      'Percent Body Fat (PBF)',
                      '${current.bodyFatPercent.toStringAsFixed(1)} %',
                      delta: previous != null
                          ? current.bodyFatPercent - previous.bodyFatPercent
                          : null,
                      unit: '%',
                      lowerIsBetter: true,
                    ),
                    if (current.bmi != null)
                      _ReportRow(
                        'Body Mass Index (BMI)',
                        current.bmi!.toStringAsFixed(1),
                      ),
                    _ReportRow(
                      'Basal Metabolic Rate (BMR)',
                      '${current.bmrKcal ?? 1650} kcal',
                    ),
                    if (current.visceralFatLevel != null)
                      _ReportRow(
                        'Visceral Fat Level',
                        '${current.visceralFatLevel}',
                      ),
                    if (current.inbodyScore != null)
                      _ReportRow(
                        'InBody Score',
                        '${current.inbodyScore} / 100',
                      ),
                    if (current.waistHipRatio != null)
                      _ReportRow(
                        'Waist-Hip Ratio',
                        current.waistHipRatio!.toStringAsFixed(2),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _buildSectionCard(
                  title: '3. Target & Weight Control',
                  rows: [
                    _ReportRow(
                      'Weight Control',
                      '${(current.targetWeight - current.weight) >= 0 ? '+' : ''}${(current.targetWeight - current.weight).toStringAsFixed(1)} kg (Goal ${current.targetWeight.toStringAsFixed(1)} kg)',
                    ),
                    _ReportRow(
                      'Fat Control',
                      '${(current.targetBodyFat - current.bodyFatPercent) >= 0 ? '+' : ''}${(current.targetBodyFat - current.bodyFatPercent).toStringAsFixed(1)} % (Goal ${current.targetBodyFat.toStringAsFixed(1)} %)',
                    ),
                    _ReportRow(
                      'Muscle Control',
                      '${(current.targetMuscle - current.muscleMass) >= 0 ? '+' : ''}${(current.targetMuscle - current.muscleMass).toStringAsFixed(1)} kg (Goal ${current.targetMuscle.toStringAsFixed(1)} kg)',
                    ),
                  ],
                ),
                if (current.segmentalLean.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  _buildSectionCard(
                    title: '4. Segmental Lean Analysis',
                    rows: current.segmentalLean.entries
                        .map(
                          (e) => _ReportRow(
                            e.key,
                            '${e.value.toStringAsFixed(2)} kg',
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        _exporting ? null : () => _exportPdf(current, previous),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                      ),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                      _exporting
                          ? 'Generating InBody PDF...'
                          : 'Download / Share InBody Result Sheet (PDF)',
                      style: const TextStyle(
                        fontFamily: 'ClashDisplay',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<_ReportRow> rows,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...rows.map((r) {
            final d = r.delta;
            final hasDelta = d != null && d.abs() >= 0.05;
            final isGood = d != null && (r.lowerIsBetter ? d <= 0 : d >= 0);
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF1F5F9)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      r.label,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                  if (hasDelta) ...[
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isGood
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: Text(
                        '${d > 0 ? '+' : ''}${d.toStringAsFixed(1)}${r.unit}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isGood
                              ? const Color(0xFF15803D)
                              : const Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                  Text(
                    r.value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ReportRow {
  final String label;
  final String value;
  final double? delta;
  final String unit;
  final bool lowerIsBetter;

  const _ReportRow(
    this.label,
    this.value, {
    this.delta,
    this.unit = '',
    this.lowerIsBetter = false,
  });
}
