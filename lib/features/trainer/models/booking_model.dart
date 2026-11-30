class BookingModel {
  final String? id;
  final String userId;
  final String bookingType; // 'pt' or 'class'
  final String title;
  final String instructor;
  final DateTime bookingDate;
  final String timeSlot;
  final int durationMinutes;
  final String location;
  final String status; // 'confirmed', 'cancelled'
  final String? notes;
  final DateTime? createdAt;

  BookingModel({
    this.id,
    required this.userId,
    required this.bookingType,
    required this.title,
    required this.instructor,
    required this.bookingDate,
    required this.timeSlot,
    this.durationMinutes = 60,
    this.location = 'Unit 45 Gym - Floor 2',
    this.status = 'confirmed',
    this.notes,
    this.createdAt,
  });

  bool get isPersonalTraining => bookingType.toLowerCase() == 'pt';
  bool get isClass => bookingType.toLowerCase() == 'class';
  bool get isConfirmed => status.toLowerCase() == 'confirmed';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isCancelled => status.toLowerCase() == 'cancelled';

  BookingModel copyWith({
    String? id,
    String? userId,
    String? bookingType,
    String? title,
    String? instructor,
    DateTime? bookingDate,
    String? timeSlot,
    int? durationMinutes,
    String? location,
    String? status,
    String? notes,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bookingType: bookingType ?? this.bookingType,
      title: title ?? this.title,
      instructor: instructor ?? this.instructor,
      bookingDate: bookingDate ?? this.bookingDate,
      timeSlot: timeSlot ?? this.timeSlot,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      location: location ?? this.location,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    if (json['booking_date'] is String) {
      parsedDate = DateTime.tryParse(json['booking_date'] as String) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    DateTime? parsedCreatedAt;
    if (json['created_at'] != null) {
      parsedCreatedAt = DateTime.tryParse(json['created_at'] as String);
    }

    return BookingModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String? ?? '',
      bookingType: json['booking_type'] as String? ?? 'pt',
      title: json['title'] as String? ?? 'Training Session',
      instructor: json['instructor'] as String? ?? 'Georgia',
      bookingDate: parsedDate,
      timeSlot: json['time_slot'] as String? ?? '07:00 AM',
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 60,
      location: json['location'] as String? ?? 'Unit 45 Gym',
      status: json['status'] as String? ?? 'confirmed',
      notes: json['notes'] as String?,
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    final dateStr =
        '${bookingDate.year.toString().padLeft(4, '0')}-${bookingDate.month.toString().padLeft(2, '0')}-${bookingDate.day.toString().padLeft(2, '0')}';
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'booking_type': bookingType,
      'title': title,
      'instructor': instructor,
      'booking_date': dateStr,
      'time_slot': timeSlot,
      'duration_minutes': durationMinutes,
      'location': location,
      'status': status,
      if (notes != null) 'notes': notes,
    };
  }
}
