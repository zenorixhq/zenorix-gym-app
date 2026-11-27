class GymChallenge {
  final String id;
  final String title;
  final String category; // 'Steps', 'Workouts', 'Strength', 'Hydration'
  final String description;
  final String rewardBadge;
  final int participantsCount;
  final int daysLeft;
  final double progressPercent; // 0.0 to 1.0
  final String targetText; // e.g. "65,000 / 100,000 steps"
  final bool isJoined;
  final String bannerImageUrl;

  const GymChallenge({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.rewardBadge,
    required this.participantsCount,
    required this.daysLeft,
    required this.progressPercent,
    required this.targetText,
    required this.isJoined,
    required this.bannerImageUrl,
  });

  GymChallenge copyWith({
    bool? isJoined,
    double? progressPercent,
    String? targetText,
    int? participantsCount,
  }) {
    return GymChallenge(
      id: id,
      title: title,
      category: category,
      description: description,
      rewardBadge: rewardBadge,
      participantsCount: participantsCount ?? this.participantsCount,
      daysLeft: daysLeft,
      progressPercent: progressPercent ?? this.progressPercent,
      targetText: targetText ?? this.targetText,
      isJoined: isJoined ?? this.isJoined,
      bannerImageUrl: bannerImageUrl,
    );
  }

  factory GymChallenge.fromJson(Map<String, dynamic> json) {
    return GymChallenge(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Workouts',
      description: json['description']?.toString() ?? '',
      rewardBadge: json['reward_badge']?.toString() ?? '',
      participantsCount: (json['participants_count'] as num?)?.toInt() ?? 0,
      daysLeft: (json['days_left'] as num?)?.toInt() ?? 0,
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      targetText: json['target_text']?.toString() ?? '',
      isJoined: json['is_joined'] == true,
      bannerImageUrl: json['banner_image_url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'reward_badge': rewardBadge,
      'participants_count': participantsCount,
      'days_left': daysLeft,
      'progress_percent': progressPercent,
      'target_text': targetText,
      'is_joined': isJoined,
      'banner_image_url': bannerImageUrl,
    };
  }
}
