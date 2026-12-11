class InBodyAiSummary {
  final String headline;
  final String overallScoreLabel;
  final List<String> strengths;
  final List<String> focusAreas;
  final List<String> actionPlan;
  final DateTime generatedAt;
  final bool isAiGenerated;

  const InBodyAiSummary({
    required this.headline,
    required this.overallScoreLabel,
    required this.strengths,
    required this.focusAreas,
    required this.actionPlan,
    required this.generatedAt,
    required this.isAiGenerated,
  });

  factory InBodyAiSummary.fromJson(
    Map<String, dynamic> map, {
    bool isAiGenerated = true,
  }) {
    List<String> toStringList(dynamic raw) {
      if (raw is List) {
        return raw
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return const [];
    }

    return InBodyAiSummary(
      headline: map['headline']?.toString().trim() ??
          'Your body composition scan is ready for review.',
      overallScoreLabel:
          map['overallScoreLabel']?.toString().trim() ?? 'Balanced',
      strengths: toStringList(map['strengths']),
      focusAreas: toStringList(map['focusAreas']),
      actionPlan: toStringList(map['actionPlan']),
      generatedAt: DateTime.now(),
      isAiGenerated: isAiGenerated,
    );
  }
}
