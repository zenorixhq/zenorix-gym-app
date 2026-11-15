import 'package:fitnessapp/features/workout/models/workout_exercise.dart';

class WorkoutProgram {
  final String id;
  final String title;
  final String subtitle;
  final String category; // 'Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Core', 'HIIT'
  final String difficulty; // 'Beginner', 'Intermediate', 'Advanced'
  final int durationMinutes;
  final int estimatedCalories;
  final String imageBanner;
  final List<WorkoutExercise> exercises;
  final String description;
  final List<String> tags;
  final bool isBookmarked;

  const WorkoutProgram({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.imageBanner,
    required this.exercises,
    required this.description,
    this.tags = const [],
    this.isBookmarked = false,
  });

  WorkoutProgram copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? category,
    String? difficulty,
    int? durationMinutes,
    int? estimatedCalories,
    String? imageBanner,
    List<WorkoutExercise>? exercises,
    String? description,
    List<String>? tags,
    bool? isBookmarked,
  }) {
    return WorkoutProgram(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      imageBanner: imageBanner ?? this.imageBanner,
      exercises: exercises ?? this.exercises,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
