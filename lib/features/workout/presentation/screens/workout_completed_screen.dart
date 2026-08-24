import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:flutter/material.dart';

class WorkoutCompletedScreen extends StatelessWidget {
  final List<WorkoutExercise> exercises;

  const WorkoutCompletedScreen({super.key, required this.exercises});
  @override
  Widget build(BuildContext context) {
    return const Column(children: [Center(child: Text("completed"))]);
  }
}
