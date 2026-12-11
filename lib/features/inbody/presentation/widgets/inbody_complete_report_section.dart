import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class InBodyCompleteReportSection extends StatefulWidget {
  const InBodyCompleteReportSection({super.key});

  @override
  State<InBodyCompleteReportSection> createState() =>
      _InBodyCompleteReportSectionState();
}

class _InBodyCompleteReportSectionState
    extends State<InBodyCompleteReportSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<InBodyRecord>(
      valueListenable: InbodyService.latestRecordNotifier,
      builder: (context, record, _) {
        final dateStr =
            '${record.createdAt.year}-${record.createdAt.month.toString().padLeft(2, '0')}-${record.createdAt.day.toString().padLeft(2, '0')}';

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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: const Icon(
                      Icons.assessment_outlined,
                      color: Color(0xFF7C3AED),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Complete InBody Report',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'ClashDisplay',
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '$dateStr • Source: ${record.source}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(
                      _expanded ? 'Hide' : 'Preview',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _metricChip('Weight', '${record.weight.toStringAsFixed(1)} kg'),
                  _metricChip(
                    'Lean Mass',
                    '${record.leanBodyMassKg.toStringAsFixed(1)} kg',
                  ),
                  _metricChip(
                    'Fat Mass',
                    '${record.bodyFatMassKg.toStringAsFixed(1)} kg',
                  ),
                  _metricChip('BMR', '${record.bmrKcal ?? 1650} kcal'),
                  if (record.bmi != null)
                    _metricChip('BMI', record.bmi!.toStringAsFixed(1)),
                  if (record.visceralFatLevel != null)
                    _metricChip('Visceral Fat', '${record.visceralFatLevel}'),
                ],
              ),
              if (_expanded) ...[
                const Divider(height: 24, color: Color(0xFFE2E8F0)),
                _detailRow(
                  'Total Body Water',
                  '${record.totalBodyWaterKg.toStringAsFixed(1)} L (${record.waterContent.toStringAsFixed(1)}%)',
                ),
                _detailRow(
                  'Protein',
                  '${(record.proteinKg ?? 0).toStringAsFixed(1)} kg',
                ),
                _detailRow(
                  'Minerals',
                  '${(record.mineralKg ?? 0).toStringAsFixed(2)} kg',
                ),
                _detailRow(
                  'Skeletal Muscle Mass',
                  '${record.muscleMass.toStringAsFixed(1)} kg (Goal ${record.targetMuscle.toStringAsFixed(1)} kg)',
                ),
                _detailRow(
                  'Body Fat %',
                  '${record.bodyFatPercent.toStringAsFixed(1)}% (Goal ${record.targetBodyFat.toStringAsFixed(1)}%)',
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.inbodyReport),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text(
                    'Open Full Report & Export PDF',
                    style: TextStyle(
                      fontFamily: 'ClashDisplay',
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _metricChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
          children: [
            TextSpan(text: '$label: '),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
