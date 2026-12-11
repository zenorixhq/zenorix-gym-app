import 'dart:io';

import 'package:fitnessapp/features/inbody/models/inbody_ai_summary.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class InBodyPdfExporter {
  static Future<Uint8List> buildPdfBytes({
    required InBodyRecord record,
    required String memberName,
    InBodyAiSummary? summary,
  }) async {
    final doc = pw.Document();
    final dateStr =
        '${record.createdAt.year}-${record.createdAt.month.toString().padLeft(2, '0')}-${record.createdAt.day.toString().padLeft(2, '0')}';

    pw.Widget rowItem(String label, String value, {String? sub}) {
      return pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  label,
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey900,
                  ),
                ),
                if (sub != null)
                  pw.Text(
                    sub,
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.grey600,
                    ),
                  ),
              ],
            ),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.deepPurple700,
              ),
            ),
          ],
        ),
      );
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.deepPurple700,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'UNIT 45 FITNESS | INBODY RESULT SHEET',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Member: $memberName   |   Scan Date: $dateStr   |   Source: ${record.source}',
                      style: const pw.TextStyle(
                        color: PdfColors.deepPurple100,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
                if (record.inbodyScore != null)
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'InBody Score',
                          style: const pw.TextStyle(
                            fontSize: 8,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.Text(
                          '${record.inbodyScore}/100',
                          style: pw.TextStyle(
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.deepPurple700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Body Composition Analysis
          pw.Text(
            '1. Body Composition Analysis',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey900,
            ),
          ),
          pw.SizedBox(height: 6),
          rowItem(
            'Total Body Water',
            '${record.totalBodyWaterKg.toStringAsFixed(1)} L (${record.waterContent.toStringAsFixed(1)}%)',
          ),
          rowItem(
            'Protein',
            '${(record.proteinKg ?? 0).toStringAsFixed(1)} kg',
          ),
          rowItem(
            'Minerals',
            '${(record.mineralKg ?? 0).toStringAsFixed(2)} kg',
          ),
          rowItem(
            'Body Fat Mass',
            '${record.bodyFatMassKg.toStringAsFixed(1)} kg',
          ),
          rowItem(
            'Lean Body Mass (FFM)',
            '${record.leanBodyMassKg.toStringAsFixed(1)} kg',
          ),
          rowItem('Total Weight', '${record.weight.toStringAsFixed(1)} kg'),
          pw.SizedBox(height: 14),

          // Muscle-Fat & Obesity Analysis
          pw.Text(
            '2. Muscle-Fat & Obesity Analysis',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey900,
            ),
          ),
          pw.SizedBox(height: 6),
          rowItem(
            'Skeletal Muscle Mass (SMM)',
            '${record.muscleMass.toStringAsFixed(1)} kg',
            sub: 'Target: ${record.targetMuscle.toStringAsFixed(1)} kg',
          ),
          rowItem(
            'Percent Body Fat (PBF)',
            '${record.bodyFatPercent.toStringAsFixed(1)} %',
            sub: 'Target: ${record.targetBodyFat.toStringAsFixed(1)} %',
          ),
          if (record.bmi != null)
            rowItem('Body Mass Index (BMI)', record.bmi!.toStringAsFixed(1)),
          rowItem(
            'Basal Metabolic Rate (BMR)',
            '${record.bmrKcal ?? 1650} kcal',
          ),
          if (record.visceralFatLevel != null)
            rowItem('Visceral Fat Level', '${record.visceralFatLevel}'),
          if (record.waistHipRatio != null)
            rowItem(
              'Waist-Hip Ratio',
              record.waistHipRatio!.toStringAsFixed(2),
            ),
          pw.SizedBox(height: 14),

          // Target Control
          pw.Text(
            '3. Weight & Composition Control',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey900,
            ),
          ),
          pw.SizedBox(height: 6),
          rowItem(
            'Target Weight',
            '${record.targetWeight.toStringAsFixed(1)} kg (${(record.targetWeight - record.weight) >= 0 ? '+' : ''}${(record.targetWeight - record.weight).toStringAsFixed(1)} kg)',
          ),
          rowItem(
            'Target Body Fat',
            '${record.targetBodyFat.toStringAsFixed(1)} % (${(record.targetBodyFat - record.bodyFatPercent) >= 0 ? '+' : ''}${(record.targetBodyFat - record.bodyFatPercent).toStringAsFixed(1)} %)',
          ),
          rowItem(
            'Target Muscle',
            '${record.targetMuscle.toStringAsFixed(1)} kg (${(record.targetMuscle - record.muscleMass) >= 0 ? '+' : ''}${(record.targetMuscle - record.muscleMass).toStringAsFixed(1)} kg)',
          ),

          if (record.segmentalLean.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              '4. Segmental Lean Analysis',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey900,
              ),
            ),
            pw.SizedBox(height: 6),
            ...record.segmentalLean.entries.map(
              (e) => rowItem(e.key, '${e.value.toStringAsFixed(2)} kg'),
            ),
          ],

          if (summary != null) ...[
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.deepPurple50,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: PdfColors.deepPurple200),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'UNIT 45 AI COACH SUMMARY (${summary.overallScoreLabel})',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.deepPurple800,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    summary.headline,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  if (summary.strengths.isNotEmpty) ...[
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Strengths:',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    ...summary.strengths.map(
                      (s) => pw.Text(
                        '- ${s.replaceAll('–', '-').replaceAll('•', '-')}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                  ],
                  if (summary.actionPlan.isNotEmpty) ...[
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Action Plan:',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    ...summary.actionPlan.map(
                      (a) => pw.Text(
                        '- ${a.replaceAll('–', '-').replaceAll('•', '-')}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static Future<void> exportAndShare({
    required InBodyRecord record,
    required String memberName,
    InBodyAiSummary? summary,
  }) async {
    final bytes = await buildPdfBytes(
      record: record,
      memberName: memberName,
      summary: summary,
    );

    final fileName =
        'inbody_report_${record.createdAt.year}${record.createdAt.month.toString().padLeft(2, '0')}${record.createdAt.day.toString().padLeft(2, '0')}.pdf';

    if (kIsWeb) {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'application/pdf',
              name: fileName,
            ),
          ],
          subject: 'Unit 45 InBody Report',
        ),
      );
      return;
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Unit 45 InBody Report',
      ),
    );
  }
}
