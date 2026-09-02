import 'package:fitnessapp/features/nutrition/presentation/screens/food_scanner_screen.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_completed_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_details_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_session_screen.dart';
import 'package:fitnessapp/shared/layout/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  static const String home = '/';
  static const String workoutDetails = '/workout-details';
  static const String workoutSession = '/workout-session';
  static const String workoutCompleted = '/workout-completed';
  static const String foodScanner = '/food-scanner';

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          final initialIndex = state.extra as int? ?? 0;
          return MainScreen(
            key: ValueKey('main-$initialIndex'),
            initialIndex: initialIndex,
          );
        },
      ),
      GoRoute(
        path: '/workout-details',
        builder: (context, state) => const WorkoutDetailsScreen(),
      ),
      GoRoute(
        path: '/workout-session',
        builder: (context, state) => const WorkoutSessionScreen(),
      ),
      GoRoute(
        path: '/workout-completed',
        builder: (context, state) {
          final exercises = state.extra as List<WorkoutExercise>;
          return WorkoutCompletedScreen(exercises: exercises);
        },
      ),
      GoRoute(
        path: '/food-scanner',
        builder: (context, state) => const FoodScannerScreen(),
      ),
    ],
  );
}