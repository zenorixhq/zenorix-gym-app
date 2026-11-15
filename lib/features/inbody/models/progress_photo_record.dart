class ProgressPhotoRecord {
  final String id;
  final DateTime date;
  final String imageUrl;
  final double weightKg;
  final double? bodyFatPercentage;
  final String pose; // 'Front', 'Side', 'Back'
  final String notes;
  final bool isBefore;
  final bool isAfter;

  const ProgressPhotoRecord({
    required this.id,
    required this.date,
    required this.imageUrl,
    required this.weightKg,
    this.bodyFatPercentage,
    this.pose = 'Front',
    this.notes = '',
    this.isBefore = false,
    this.isAfter = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'imageUrl': imageUrl,
        'weightKg': weightKg,
        'bodyFatPercentage': bodyFatPercentage,
        'pose': pose,
        'notes': notes,
        'isBefore': isBefore,
        'isAfter': isAfter,
      };

  factory ProgressPhotoRecord.fromJson(Map<String, dynamic> json) {
    return ProgressPhotoRecord(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      imageUrl: json['imageUrl']?.toString() ?? '',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 75.0,
      bodyFatPercentage: (json['bodyFatPercentage'] as num?)?.toDouble(),
      pose: json['pose']?.toString() ?? 'Front',
      notes: json['notes']?.toString() ?? '',
      isBefore: json['isBefore'] == true,
      isAfter: json['isAfter'] == true,
    );
  }

  ProgressPhotoRecord copyWith({
    String? id,
    DateTime? date,
    String? imageUrl,
    double? weightKg,
    double? bodyFatPercentage,
    String? pose,
    String? notes,
    bool? isBefore,
    bool? isAfter,
  }) {
    return ProgressPhotoRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPercentage: bodyFatPercentage ?? this.bodyFatPercentage,
      pose: pose ?? this.pose,
      notes: notes ?? this.notes,
      isBefore: isBefore ?? this.isBefore,
      isAfter: isAfter ?? this.isAfter,
    );
  }
}
