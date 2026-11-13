class InBodyRecord {
  final double weight;
  final double bodyFatPercent;
  final double muscleMass;
  final double waterContent;
  final double skeletalMass;
  final double targetWeight;
  final double targetBodyFat;
  final double targetMuscle;
  final DateTime createdAt;

  const InBodyRecord({
    required this.weight,
    required this.bodyFatPercent,
    required this.muscleMass,
    required this.waterContent,
    required this.skeletalMass,
    this.targetWeight = 75.0,
    this.targetBodyFat = 18.0,
    this.targetMuscle = 38.5,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'weight': weight,
    'body_fat_percent': bodyFatPercent,
    'muscle_mass': muscleMass,
    'water_content': waterContent,
    'skeletal_mass': skeletalMass,
    'target_weight': targetWeight,
    'target_body_fat': targetBodyFat,
    'target_muscle': targetMuscle,
    'created_at': createdAt.toUtc().toIso8601String(),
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
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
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
    createdAt: DateTime.now(),
  );
}
