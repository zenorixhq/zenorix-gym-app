import 'dart:convert';

class ParsedInbodyScan {
  final String machineMemberId;
  final String? memberName;
  final double? weight;
  final double? bodyFatPercent;
  final double? muscleMass;
  final double? waterContent;
  final double? skeletalMass;
  final Map<String, dynamic> extraMetrics;
  final DateTime scannedAt;

  const ParsedInbodyScan({
    this.machineMemberId = '',
    this.memberName,
    this.weight,
    this.bodyFatPercent,
    this.muscleMass,
    this.waterContent,
    this.skeletalMass,
    this.extraMetrics = const {},
    required this.scannedAt,
  });

  bool get hasCoreMetrics =>
      weight != null || bodyFatPercent != null || muscleMass != null;
}

class InbodyImportParser {
  /// Normalizes a phone number to its trailing 10 digits for reliable matching.
  static String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  /// Parses QR code payloads (JSON, query URL) or pasted InBody sheet text.
  static ParsedInbodyScan? parseQrOrText(String rawInput) {
    final text = rawInput.trim();
    if (text.isEmpty) return null;

    // 1. JSON payload
    if (text.startsWith('{') && text.endsWith('}')) {
      try {
        final map = jsonDecode(text) as Map<String, dynamic>;
        return _fromDynamicMap(map);
      } catch (_) {}
    }

    // 2. URL with query parameters (e.g. InBody result QR URL)
    final uri = Uri.tryParse(text);
    if (uri != null && uri.queryParameters.isNotEmpty) {
      final parsed = _fromDynamicMap(uri.queryParameters);
      if (parsed.hasCoreMetrics) return parsed;
    }

    // 3. Printed InBody result sheet text lines
    double? extractNumber(List<RegExp> patterns) {
      for (final p in patterns) {
        final m = p.firstMatch(text);
        if (m != null) {
          final v = double.tryParse(m.group(1) ?? '');
          if (v != null) return v;
        }
      }
      return null;
    }

    final weight = extractNumber([
      RegExp(r'(?:weight|wt)\s*[:\-=]?\s*(\d+(?:\.\d+)?)', caseSensitive: false),
    ]);
    final pbf = extractNumber([
      RegExp(r'(?:pbf|body\s*fat\s*%?|percent\s*body\s*fat)\s*[:\-=]?\s*(\d+(?:\.\d+)?)',
          caseSensitive: false),
    ]);
    final smm = extractNumber([
      RegExp(r'(?:smm|skeletal\s*muscle\s*mass|muscle\s*mass)\s*[:\-=]?\s*(\d+(?:\.\d+)?)',
          caseSensitive: false),
    ]);
    final tbw = extractNumber([
      RegExp(r'(?:tbw|total\s*body\s*water|water\s*content)\s*[:\-=]?\s*(\d+(?:\.\d+)?)',
          caseSensitive: false),
    ]);
    final slm = extractNumber([
      RegExp(r'(?:slm|soft\s*lean\s*mass|skeletal\s*mass)\s*[:\-=]?\s*(\d+(?:\.\d+)?)',
          caseSensitive: false),
    ]);

    final scan = ParsedInbodyScan(
      weight: weight,
      bodyFatPercent: pbf,
      muscleMass: smm,
      waterContent: tbw,
      skeletalMass: slm ?? smm,
      scannedAt: DateTime.now(),
    );
    return scan.hasCoreMetrics ? scan : null;
  }

  /// Parses an InBody USB CSV export into structured [ParsedInbodyScan] rows.
  static List<ParsedInbodyScan> parseCsvRows(String csvText) {
    final lines = csvText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length < 2) return const [];

    final headers = _splitCsvLine(lines.first)
        .map((h) => h.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''))
        .toList();

    final results = <ParsedInbodyScan>[];
    for (var i = 1; i < lines.length; i++) {
      final cols = _splitCsvLine(lines[i]);
      if (cols.isEmpty) continue;

      final rowMap = <String, dynamic>{};
      for (var c = 0; c < headers.length && c < cols.length; c++) {
        rowMap[headers[c]] = cols[c].trim();
      }

      final parsed = _fromDynamicMap(rowMap);
      if (parsed.hasCoreMetrics) {
        results.add(parsed);
      }
    }
    return results;
  }

  static ParsedInbodyScan _fromDynamicMap(Map<String, dynamic> raw) {
    final norm = <String, dynamic>{};
    for (final e in raw.entries) {
      final k = e.key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      norm[k] = e.value;
    }

    double? pickNum(List<String> keys) {
      for (final k in keys) {
        final v = norm[k];
        if (v == null) continue;
        final n = v is num ? v.toDouble() : double.tryParse(v.toString().trim());
        if (n != null) return n;
      }
      return null;
    }

    String? pickStr(List<String> keys) {
      for (final k in keys) {
        final v = norm[k]?.toString().trim();
        if (v != null && v.isNotEmpty) return v;
      }
      return null;
    }

    final weight = pickNum(['weight', 'wt', 'bodyweight']);
    final pbf = pickNum(['pbf', 'bodyfatpercent', 'percentbodyfat', 'bodyfat']);
    final smm = pickNum(['smm', 'musclemass', 'skeletalmusclemass']);
    final tbw = pickNum(['tbw', 'watercontent', 'totalbodywater']);
    final slm = pickNum(['slm', 'skeletalmass', 'softleanmass']);

    final extra = <String, dynamic>{};
    final vfl = pickNum(['vfl', 'visceralfat', 'visceralfatlevel']);
    final bmr = pickNum(['bmr', 'basalmetabolicrate']);
    final score = pickNum(['inbodyscore', 'score']);
    final bmi = pickNum(['bmi']);
    if (vfl != null) extra['visceral_fat'] = vfl;
    if (bmr != null) extra['bmr'] = bmr;
    if (score != null) extra['inbody_score'] = score;
    if (bmi != null) extra['bmi'] = bmi;

    final rawDate = pickStr(['scannedat', 'testdatetimes', 'testdate', 'date', 'createdat']);
    final parsedDate = rawDate != null ? DateTime.tryParse(rawDate) : null;

    return ParsedInbodyScan(
      machineMemberId: pickStr(['machinememberid', 'userid', 'id', 'phone', 'mobile', 'email']) ?? '',
      memberName: pickStr(['membername', 'name', 'fullname']),
      weight: weight,
      bodyFatPercent: pbf,
      muscleMass: smm,
      waterContent: tbw,
      skeletalMass: slm ?? smm,
      extraMetrics: extra,
      scannedAt: parsedDate ?? DateTime.now(),
    );
  }

  static List<String> _splitCsvLine(String line) {
    final cells = <String>[];
    final current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (ch == ',' && !inQuotes) {
        cells.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    cells.add(current.toString());
    return cells;
  }
}
