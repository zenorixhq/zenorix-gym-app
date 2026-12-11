import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/services/inbody_ai_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_pdf_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InBody Complete Report & AI Summary', () {
    test('InBodyRecord computes body fat mass, lean mass, BMR, and extraMetrics', () {
      final record = InBodyRecord(
        weight: 80.0,
        bodyFatPercent: 20.0,
        muscleMass: 36.0,
        waterContent: 58.0,
        skeletalMass: 35.0,
        createdAt: DateTime(2026, 12, 9),
        extraMetrics: {
          'height_cm': 180.0,
          'visceral_fat_level': 8,
          'inbody_score': 82,
          'segmental_lean': {
            'Right Arm': 3.4,
            'Left Arm': 3.3,
          },
        },
      );

      expect(record.bodyFatMassKg, closeTo(16.0, 0.01));
      expect(record.leanBodyMassKg, closeTo(64.0, 0.01));
      expect(record.bmi, closeTo(24.69, 0.05));
      expect(record.bmrKcal, greaterThan(1500));
      expect(record.visceralFatLevel, 8);
      expect(record.inbodyScore, 82);
      expect(record.segmentalLean['Right Arm'], 3.4);
    });

    test('InBodyAiService local summary detects recomp progress vs previous scan', () {
      final previous = InBodyRecord(
        weight: 81.0,
        bodyFatPercent: 23.0,
        muscleMass: 34.5,
        waterContent: 56.0,
        skeletalMass: 34.0,
        createdAt: DateTime(2026, 11, 9),
      );
      final current = InBodyRecord(
        weight: 80.0,
        bodyFatPercent: 21.0,
        muscleMass: 35.5,
        waterContent: 58.0,
        skeletalMass: 35.0,
        createdAt: DateTime(2026, 12, 9),
      );

      final summary = InBodyAiService.buildLocalSummary(
        current: current,
        previous: previous,
      );

      expect(summary.overallScoreLabel, 'Recomp Progress');
      expect(summary.headline, contains('down 2.0%'));
      expect(summary.strengths, isNotEmpty);
      expect(summary.actionPlan.length, 3);
      expect(summary.isAiGenerated, isFalse);
    });

    test('InBodyPdfExporter generates valid PDF bytes', () async {
      final record = InBodyRecord.initial();
      final summary = InBodyAiService.buildLocalSummary(current: record);
      final bytes = await InBodyPdfExporter.buildPdfBytes(
        record: record,
        memberName: 'Jane Doe',
        summary: summary,
      );

      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
