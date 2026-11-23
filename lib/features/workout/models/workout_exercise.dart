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

  WorkoutExercise copyWith({
    String? title,
    String? image,
    String? reps,
    String? sets,
    String? recommendedWeight,
    String? primaryMuscle,
    List<String>? secondaryMuscles,
    String? equipment,
    String? difficulty,
    String? category,
    int? restSeconds,
    List<String>? setupSteps,
    List<String>? executionSteps,
    List<String>? commonMistakes,
    String? proTip,
    String? demonstrationImage,
  }) {
    return WorkoutExercise(
      title: title ?? this.title,
      image: image ?? this.image,
      reps: reps ?? this.reps,
      sets: sets ?? this.sets,
      recommendedWeight: recommendedWeight ?? this.recommendedWeight,
      primaryMuscle: primaryMuscle ?? this.primaryMuscle,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      equipment: equipment ?? this.equipment,
      difficulty: difficulty ?? this.difficulty,
      category: category ?? this.category,
      restSeconds: restSeconds ?? this.restSeconds,
      setupSteps: setupSteps ?? this.setupSteps,
      executionSteps: executionSteps ?? this.executionSteps,
      commonMistakes: commonMistakes ?? this.commonMistakes,
      proTip: proTip ?? this.proTip,
      demonstrationImage: demonstrationImage ?? this.demonstrationImage,
    );
  }
}
