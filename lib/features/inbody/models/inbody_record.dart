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
