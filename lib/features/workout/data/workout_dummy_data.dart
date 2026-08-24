import 'package:fitnessapp/features/workout/models/workout_exercise.dart';

class WorkoutDummyData {
  static const chestWorkout = [
    WorkoutExercise(
      title: 'Bench Press',
      image: 'assets/images/workout/exercise_card_image.png',
      reps: '15 Reps',
      sets: 'Set 1/3',
      recommendedWeight: '20 kg Recommended',
    ),
    WorkoutExercise(
      title: 'Incline Dumbbell Press',
      image: 'assets/images/workout/exercise_card_image.png',
      reps: '12 Reps',
      sets: 'Set 1/3',
      recommendedWeight: '16 kg Recommended',
    ),
    WorkoutExercise(
      title: 'Chest Fly',
      image: 'assets/images/workout/exercise_card_image.png',
      reps: '15 Reps',
      sets: 'Set 1/3',
      recommendedWeight: '12 kg Recommended',
    ),
    WorkoutExercise(
      title: 'Pec Deck Fly',
      image: 'assets/images/workout/exercise_card_image.png',
      reps: '12 Reps',
      sets: 'Set 1/3',
      recommendedWeight: '15 kg Recommended',
    ),
  ];
}