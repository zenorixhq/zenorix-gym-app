class LeaderboardEntry {
  final int rank;
  final String name;
  final String avatar;
  final String valueText;
  final String subtitle;
  final String badgeText;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.avatar,
    required this.valueText,
    required this.subtitle,
    required this.badgeText,
    this.isCurrentUser = false,
  });
}
