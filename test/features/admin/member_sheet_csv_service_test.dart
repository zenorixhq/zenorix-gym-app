import 'package:fitnessapp/features/admin/services/member_sheet_csv_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MemberSheetCsvService', () {
    test('parses sample rows from Unit 45 sheet with warnings', () {
      const csv = '''
NAME,NUMBER,PACKAGE TYPE,DOA,DOJ,DOE,TRAINER (PT),EXECUTIVE,GMAIL ID,FREEZING
NANDHANA,4.47385E+11,3 M GYM,01-12-2026,01-12-2026,01-03-2026,,GILRAJ,,
DR ROCKY & AISHWARYA,8138032748,13 M GYM EACH,01-12-2026,,,,FATHIMA & ARJUN B,rockyomdr@gmail.com,
KRIPASH,8281301118,12 M GYM,09-12-2026,,,,SANDHYA,kripash22@gmail.com,19 DAYS
MRGHA,9846175920,3 MONTH GYM,21-12-2026,21-12-2026,20-03-2027,FREELANCE,THOUFEEK,.,
''';

      final rows = MemberSheetCsvService.parseCsv(csv);
      expect(rows, hasLength(4));

      // Row 1: NANDHANA — truncated phone + DOE before DOJ warning
      expect(rows[0].record.name, 'NANDHANA');
      expect(rows[0].warnings, hasLength(2));
      expect(rows[0].warnings.first, contains('truncated'));

      // Row 2: Joint membership stays Active when a real package is present
      expect(rows[1].record.name, 'DR ROCKY & AISHWARYA');
      expect(rows[1].record.isJoint, isTrue);
      expect(rows[1].record.isPendingStart, isFalse);
      expect(rows[1].record.computedStatus, 'Active');
      expect(rows[1].record.email, 'rockyomdr@gmail.com');

      // Row 3: KRIPASH — 19 DAYS freeze parsed
      expect(rows[2].record.freezeDays, 19);

      // Row 4: MRGHA — dot email ignored & warning added, FREELANCE trainer kept
      expect(rows[3].record.email, isEmpty);
      expect(rows[3].record.assignedTrainer, 'FREELANCE');
      expect(rows[3].warnings, hasLength(1));
    });

    test('computes expiry date from DOJ, package duration, and freeze days', () {
      final doj = DateTime(2026, 12, 15);
      final doe = MemberSheetCsvService.computeExpiryDate(
        joiningDate: doj,
        packageType: '12 M GYM + 3M ELITE PT',
        freezeDays: 0,
      );
      expect(doe, DateTime(2027, 12, 14));

      final doeFrozen = MemberSheetCsvService.computeExpiryDate(
        joiningDate: doj,
        packageType: '12 M GYM + 3M ELITE PT',
        freezeDays: 19,
      );
      expect(doeFrozen, DateTime(2028, 1, 2));
    });

    test('exports back to exact 10-column CSV format', () {
      const input = '''
NAME,NUMBER,PACKAGE TYPE,DOA,DOJ,DOE,TRAINER (PT),EXECUTIVE,GMAIL ID,FREEZING
MIDHUN,9633112680,12 M GYM + 3M ELITE PT,15-12-2026,15-12-2026,14-12-2027,GILRAJ,ARYA,midhun@gmail.com,19 DAYS
''';
      final rows = MemberSheetCsvService.parseCsv(input);
      final exported = MemberSheetCsvService.generateCsv(
        rows.map((r) => r.record).toList(),
      );
      expect(
        exported,
        contains(
          'NAME,NUMBER,PACKAGE TYPE,DOA,DOJ,DOE,TRAINER (PT),EXECUTIVE,GMAIL ID,FREEZING',
        ),
      );
      expect(
        exported,
        contains(
          'MIDHUN,9633112680,12 M GYM + 3M ELITE PT,15-12-2026,15-12-2026,14-12-2027,GILRAJ,ARYA,midhun@gmail.com,19 DAYS',
        ),
      );
    });
  });
}
