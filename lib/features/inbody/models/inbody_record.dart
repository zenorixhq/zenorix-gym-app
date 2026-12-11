class InBodyRecord {
  final double weight;
  final double bodyFatPercent;
  final double muscleMass;
  final double waterContent;
  final double skeletalMass;
  final double targetWeight;
  final double targetBodyFat;
  final double targetMuscle;
  final int targetWeeks;
  final DateTime createdAt;
  final String source;
  final Map<String, dynamic> extraMetrics;

  const InBodyRecord({
    required this.weight,
    required this.bodyFatPercent,
    required this.muscleMass,
    required this.waterContent,
    required this.skeletalMass,
    this.targetWeight = 75.0,
    this.targetBodyFat = 18.0,
    this.targetMuscle = 38.5,
    this.targetWeeks = 12,
    required this.createdAt,
    this.source = 'manual',
    this.extraMetrics = const {},
  });

  InBodyRecord copyWith({
    double? weight,
    double? bodyFatPercent,
    double? muscleMass,
    double? waterContent,
    double? skeletalMass,
    double? targetWeight,
    double? targetBodyFat,
    double? targetMuscle,
    int? targetWeeks,
    DateTime? createdAt,
    String? source,
    Map<String, dynamic>? extraMetrics,
  }) {
    return InBodyRecord(
      weight: weight ?? this.weight,
      bodyFatPercent: bodyFatPercent ?? this.bodyFatPercent,
      muscleMass: muscleMass ?? this.muscleMass,
      waterContent: waterContent ?? this.waterContent,
      skeletalMass: skeletalMass ?? this.skeletalMass,
      targetWeight: targetWeight ?? this.targetWeight,
      targetBodyFat: targetBodyFat ?? this.targetBodyFat,
      targetMuscle: targetMuscle ?? this.targetMuscle,
      targetWeeks: targetWeeks ?? this.targetWeeks,
      createdAt: createdAt ?? this.createdAt,
      source: source ?? this.source,
      extraMetrics: extraMetrics ?? this.extraMetrics,
    );
  }

  double? _extraDouble(List<String> keys) {
    for (final k in keys) {
      final v = extraMetrics[k];
      if (v is num) return v.toDouble();
      if (v != null) {
        final parsed = double.tryParse(v.toString());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  int? _extraInt(List<String> keys) => _extraDouble(keys)?.round();

  double get bodyFatMassKg =>
      _extraDouble(['body_fat_mass_kg', 'BFM']) ??
      (weight * (bodyFatPercent / 100.0));

  double get leanBodyMassKg =>
      _extraDouble(['lean_body_mass_kg', 'FFM', 'SLM']) ??
      (weight - bodyFatMassKg).clamp(0.0, weight);

  double get totalBodyWaterKg =>
      _extraDouble(['total_body_water_kg', 'TBW']) ??
      (weight * (waterContent / 100.0));

  double? get heightCm => _extraDouble(['height_cm', 'HT']);

  double? get bmi {
    final direct = _extraDouble(['bmi', 'BMI']);
    if (direct != null) return direct;
    final h = heightCm;
    if (h != null && h > 50) {
      final hm = h / 100.0;
      return weight / (hm * hm);
    }
    return null;
  }

  int? get bmrKcal =>
      _extraInt(['bmr_kcal', 'BMR']) ??
      (370 + (21.6 * leanBodyMassKg)).round();

  int? get visceralFatLevel => _extraInt(['visceral_fat_level', 'VFL']);

  int? get inbodyScore => _extraInt(['inbody_score', 'InBodyScore']);

  double? get proteinKg =>
      _extraDouble(['protein_kg', 'Protein']) ?? (leanBodyMassKg * 0.195);

  double? get mineralKg =>
      _extraDouble(['mineral_kg', 'Mineral']) ?? (leanBodyMassKg * 0.068);

  double? get waistHipRatio => _extraDouble(['waist_hip_ratio', 'WHR']);

  Map<String, double> get segmentalLean {
    final raw = extraMetrics['segmental_lean'];
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), (v as num?)?.toDouble() ?? 0.0));
    }
    return const {};
  }

  Map<String, double> get segmentalFat {
    final raw = extraMetrics['segmental_fat'];
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), (v as num?)?.toDouble() ?? 0.0));
    }
    return const {};
  }

  Map<String, dynamic> toJson() => {
    'weight': weight,
    'body_fat_percent': bodyFatPercent,
    'muscle_mass': muscleMass,
    'water_content': waterContent,
    'skeletal_mass': skeletalMass,
    'target_weight': targetWeight,
    'target_body_fat': targetBodyFat,
    'target_muscle': targetMuscle,
    'target_weeks': targetWeeks,
    'created_at': createdAt.toUtc().toIso8601String(),
    'source': source,
    if (extraMetrics.isNotEmpty) 'extra_metrics': extraMetrics,
  };

  factory InBodyRecord.fromJson(Map<String, dynamic> map) {
    return InBodyRecord(
      weight: (map['weight'] as num?)?.toDouble() ?? 78.4,
      bodyFatPercent: (map['body_fat_percent'] as num?)?.toDouble() ?? 22.6,
      muscleMass: (map['muscle_mass'] as num?)?.toDouble() ?? 32.4,
      waterContent: (map['water_content'] as num?)?.toDouble() ?? 58.2,
      skeletalMass: (map['skeletal_mass'] as num?)?.toDouble() ?? 31.8,
      targetWeight: (map['target_weight'] as num?)?.toDouble() ?? 75.0,
      targetBodyFat: (map['target_body_fat'] as num?)?.toDouble() ?? 18.0,
      targetMuscle: (map['target_muscle'] as num?)?.toDouble() ?? 38.5,
      targetWeeks: (map['target_weeks'] as num?)?.toInt() ?? 12,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      source: map['source']?.toString() ?? 'manual',
      extraMetrics: map['extra_metrics'] is Map
          ? Map<String, dynamic>.from(map['extra_metrics'] as Map)
          : const {},
    );
  }

  static InBodyRecord initial() => InBodyRecord(
    weight: 78.4,
    bodyFatPercent: 22.6,
    muscleMass: 32.4,
    waterContent: 58.2,
    skeletalMass: 31.8,
    targetWeight: 75.0,
    targetBodyFat: 18.0,
    targetMuscle: 38.5,
    targetWeeks: 12,
    createdAt: DateTime.now(),
  );
}
