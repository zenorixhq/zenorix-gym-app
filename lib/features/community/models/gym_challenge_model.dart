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
}
