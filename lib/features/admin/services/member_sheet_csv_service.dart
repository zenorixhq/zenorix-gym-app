import 'package:fitnessapp/features/admin/models/admin_models.dart';

class MemberSheetImportRow {
  final int rowNumber;
  final AdminMemberRecord record;
  final List<String> warnings;

  const MemberSheetImportRow({
    required this.rowNumber,
    required this.record,
    this.warnings = const [],
  });

  bool get hasWarnings => warnings.isNotEmpty;
}

class MemberSheetCsvService {
  static const List<String> exportHeaders = [
    'NAME',
    'NUMBER',
    'PACKAGE TYPE',
    'DOA',
    'DOJ',
    'DOE',
    'TRAINER (PT)',
    'EXECUTIVE',
    'GMAIL ID',
    'FREEZING',
  ];

  /// Parses DD-MM-YYYY, DD/MM/YYYY, or YYYY-MM-DD into a date-only [DateTime].
  static DateTime? parseSheetDate(String? raw) {
    final clean = (raw ?? '').trim();
    if (clean.isEmpty || clean == '-' || clean == '.') return null;

    // ISO: YYYY-MM-DD
    final isoMatch = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})').firstMatch(clean);
    if (isoMatch != null) {
      final y = int.tryParse(isoMatch.group(1)!);
      final m = int.tryParse(isoMatch.group(2)!);
      final d = int.tryParse(isoMatch.group(3)!);
      if (y != null && m != null && d != null && m >= 1 && m <= 12 && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }

    // Sheet format: DD-MM-YYYY or DD/MM/YYYY
    final dmyMatch = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(clean);
    if (dmyMatch != null) {
      final d = int.tryParse(dmyMatch.group(1)!);
      final m = int.tryParse(dmyMatch.group(2)!);
      final y = int.tryParse(dmyMatch.group(3)!);
      if (y != null && m != null && d != null && m >= 1 && m <= 12 && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }

    return DateTime.tryParse(clean);
  }

  /// Formats a [DateTime] as DD-MM-YYYY to match Unit 45's sheet.
  static String formatSheetDate(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString();
    return '$d-$m-$y';
  }

  /// Parses display date like "30 Dec 2026".
  static String formatDisplayDate(DateTime? dt) {
    if (dt == null) return '—';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  /// Parses "19 DAYS", "19", "19d" -> 19.
  static int parseFreezeDays(String? raw) {
    final clean = (raw ?? '').trim();
    if (clean.isEmpty) return 0;
    final match = RegExp(r'(\d+)').firstMatch(clean);
    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }

  /// Cleans placeholder email values like "." or "-".
  static String normalizeEmail(String? raw) {
    final clean = (raw ?? '').trim().toLowerCase();
    if (clean.isEmpty || clean == '.' || clean == '-' || !clean.contains('@')) {
      return '';
    }
    return clean;
  }

  /// Extracts last 10 digits for deduplication/matching.
  static String normalizePhoneKey(String? raw) {
    final digits = (raw ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  /// Estimates expiry date from DOJ + package string + freeze days.
  static DateTime? computeExpiryDate({
    required DateTime? joiningDate,
    required String packageType,
    int freezeDays = 0,
  }) {
    if (joiningDate == null) return null;
    final lower = packageType.toLowerCase();
    int months = 0;

    final monthMatch = RegExp(r'(\d+)\s*(?:m|month|months)\b').firstMatch(lower);
    if (monthMatch != null) {
      months = int.tryParse(monthMatch.group(1)!) ?? 0;
    } else if (lower.contains('annual') || lower.contains('year')) {
      months = 12;
    } else if (lower.contains('quarter')) {
      months = 3;
    } else if (lower.contains('month')) {
      months = 1;
    }

    if (months <= 0) return null;
    final base = DateTime(joiningDate.year, joiningDate.month + months, joiningDate.day);
    return base.subtract(const Duration(days: 1)).add(Duration(days: freezeDays));
  }

  /// Splits a single CSV line honoring double-quoted fields.
  static List<String> _splitCsvLine(String line) {
    final cells = <String>[];
    final buf = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        cells.add(buf.toString().trim());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    cells.add(buf.toString().trim());
    return cells;
  }

  static String _escapeCsvCell(String value) {
    final clean = value.replaceAll('\r', ' ').replaceAll('\n', ' ');
    if (clean.contains(',') || clean.contains('"')) {
      return '"${clean.replaceAll('"', '""')}"';
    }
    return clean;
  }

  /// Parses Unit 45's 10-column CSV export into validated import rows.
  static List<MemberSheetImportRow> parseCsv(
    String csvContent, {
    String defaultBranch = 'Vyttila',
  }) {
    final rawLines = csvContent
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trimRight())
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (rawLines.isEmpty) return const [];

    final rows = <MemberSheetImportRow>[];
    final firstCells = _splitCsvLine(rawLines.first).map((c) => c.toUpperCase()).toList();
    final hasHeader = firstCells.any((c) => c == 'NAME' || c.contains('PACKAGE'));
    final startIdx = hasHeader ? 1 : 0;

    for (int i = startIdx; i < rawLines.length; i++) {
      final cells = _splitCsvLine(rawLines[i]);
      String cell(int idx) => idx < cells.length ? cells[idx].trim() : '';

      final name = cell(0);
      if (name.isEmpty) continue;

      final rawPhone = cell(1);
      final packageType = cell(2).isEmpty ? 'Monthly' : cell(2);
      final rawDoa = cell(3);
      final rawDoj = cell(4);
      final rawDoe = cell(5);
      final trainer = cell(6);
      final executive = cell(7);
      final rawEmail = cell(8);
      final rawFreeze = cell(9);

      final warnings = <String>[];
      if (rawPhone.toUpperCase().contains('E+')) {
        warnings.add('Phone truncated by Excel ($rawPhone)');
      }

      final doa = parseSheetDate(rawDoa);
      final doj = parseSheetDate(rawDoj);
      var doe = parseSheetDate(rawDoe);
      final freezeDays = parseFreezeDays(rawFreeze);

      if (rawEmail.trim().isNotEmpty && normalizeEmail(rawEmail).isEmpty) {
        warnings.add('Invalid email "$rawEmail" ignored');
      }

      if (doj != null && doe != null && doe.isBefore(doj)) {
        warnings.add('DOE ($rawDoe) is before DOJ ($rawDoj)');
      } else if (doa != null && doe != null && doe.isBefore(doa)) {
        warnings.add('DOE ($rawDoe) is before DOA ($rawDoa)');
      }

      if (doj != null && doe == null) {
        doe = computeExpiryDate(
          joiningDate: doj,
          packageType: packageType,
          freezeDays: freezeDays,
        );
      }

      final isJoint = name.contains('&');
      final email = normalizeEmail(rawEmail);
      final phoneKey = normalizePhoneKey(rawPhone);
      final idSeed = phoneKey.isNotEmpty
          ? 'sheet_$phoneKey'
          : (email.isNotEmpty ? 'sheet_$email' : 'sheet_row_${i + 1}');

      final provisional = AdminMemberRecord(
        id: idSeed,
        name: name,
        plan: packageType,
        expiryDate: doe != null
            ? formatDisplayDate(doe)
            : (doj == null ? 'Pending start' : '—'),
        status: 'Active',
        assignedTrainer: trainer,
        phone: rawPhone,
        gymBranch: defaultBranch,
        daysSinceLastVisit: 0,
        lastVisitDate: doj != null ? formatDisplayDate(doj) : 'Not started',
        email: email,
        executiveName: executive,
        admissionDate: doa,
        joiningDate: doj,
        expiryDateValue: doe,
        freezeDays: freezeDays,
        isJoint: isJoint,
      );

      final record = provisional.copyWith(status: provisional.computedStatus);
      rows.add(
        MemberSheetImportRow(
          rowNumber: i + 1,
          record: record,
          warnings: warnings,
        ),
      );
    }

    return rows;
  }

  /// Generates a CSV matching Unit 45's exact 10-column sheet structure.
  static String generateCsv(List<AdminMemberRecord> members) {
    final lines = <String>[exportHeaders.join(',')];
    for (final m in members) {
      final freezeText = m.freezeDays > 0 ? '${m.freezeDays} DAYS' : '';
      lines.add(
        [
          m.name,
          m.phone,
          m.plan,
          formatSheetDate(m.admissionDate),
          formatSheetDate(m.joiningDate),
          formatSheetDate(m.expiryDateValue),
          m.assignedTrainer,
          m.executiveName,
          m.email,
          freezeText,
        ].map(_escapeCsvCell).join(','),
      );
    }
    return lines.join('\n');
  }
}
