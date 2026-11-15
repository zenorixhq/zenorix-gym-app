class WorkoutExercise {
  final String title;
  final String image;
  final String reps;
  final String sets;
  final String recommendedWeight;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final String equipment;
  final String difficulty;
  final String category;
  final int restSeconds;
  final List<String> setupSteps;
  final List<String> executionSteps;
  final List<String> commonMistakes;
  final String proTip;
  final String? demonstrationImage;

  const WorkoutExercise({
    required this.title,
    required this.image,
    required this.reps,
    required this.sets,
    required this.recommendedWeight,
    this.primaryMuscle = 'Chest',
    this.secondaryMuscles = const [],
    this.equipment = 'Barbell',
    this.difficulty = 'Intermediate',
    this.category = 'Upper Body',
    this.restSeconds = 60,
    this.setupSteps = const [],
    this.executionSteps = const [],
    this.commonMistakes = const [],
    this.proTip = 'Control the negative eccentric stretch for maximal hypertrophy.',
    this.demonstrationImage,
  });
}
