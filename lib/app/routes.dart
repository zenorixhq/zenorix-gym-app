import 'package:fitnessapp/features/admin/presentation/screens/admin_panel_screen.dart';
import 'package:fitnessapp/features/admin/presentation/screens/admin_profile_screen.dart';
import 'package:fitnessapp/features/admin/presentation/screens/admin_trainers_clients_screen.dart';
import 'package:fitnessapp/features/auth/presentation/screens/login_screen.dart';
import 'package:fitnessapp/features/auth/presentation/screens/member_onboarding_screen.dart';
import 'package:fitnessapp/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:fitnessapp/features/super_admin/presentation/screens/super_admin_screen.dart';
import 'package:fitnessapp/features/auth/presentation/screens/signup_screen.dart';
import 'package:fitnessapp/features/auth/services/onboarding_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/badges/presentation/screens/badges_screen.dart';
import 'package:fitnessapp/features/community/presentation/screens/community_screen.dart';
import 'package:fitnessapp/features/inbody/presentation/screens/inbody_full_report_screen.dart';
import 'package:fitnessapp/features/inbody/presentation/screens/progress_photos_screen.dart';
import 'package:fitnessapp/features/membership/presentation/screens/membership_screen.dart';
import 'package:fitnessapp/features/nutrition/models/food_details_args.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/add_food_screen.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/food_details_screen.dart';
import 'package:fitnessapp/features/nutrition/presentation/screens/food_scanner_screen.dart';
import 'package:fitnessapp/features/profile/presentation/screens/profile_screen.dart';
import 'package:fitnessapp/features/splash/presentation/screens/splash_screen.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/coach_profile_screen.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/coach_studio_screen.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/trainer_chat_screen.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/trainer_details_screen.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/features/workout/data/workout_dummy_data.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_completed_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_details_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_library_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_session_screen.dart';
import 'package:fitnessapp/shared/layout/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String coachStudio = '/coach-studio';
  static const String adminPanel = '/admin-panel';
  static const String superAdmin = '/super-admin';
  static const String adminProfile = '/admin-profile';
  static const String adminTrainersClients = '/admin-trainers-clients';
  static const String workoutDetails = '/workout-details';
  static const String workoutSession = '/workout-session';
  static const String workoutCompleted = '/workout-completed';
  static const String workoutLibrary = '/workout-library';
  static const String foodScanner = '/food-scanner';
  static const String addFood = '/add-food';
  static const String foodDetails = '/food-details';
  static const String profile = '/profile';
  static const String coachProfile = '/coach-profile';
  static const trainerDetails = '/trainer-details';
  static const trainerChat = '/trainer-chat';
  static const community = '/community';
  static const membership = '/membership';
  static const String badges = '/badges';
  static const String progressPhotos = '/progress-photos';
  static const String inbodyReport = '/inbody-report';
  static const String resetPassword = '/reset-password';

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

  /// Smooth page-to-page push/pop transition used across all platforms.
  static GoRoute _buildRoute({
    required String path,
    String? Function(BuildContext, GoRouterState)? redirect,
    required Widget Function(BuildContext, GoRouterState) builder,
    bool fadeOnly = false,
  }) {
    return GoRoute(
      path: path,
      redirect: redirect,
      pageBuilder: (context, state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: builder(context, state),
          transitionDuration: Duration(milliseconds: fadeOnly ? 420 : 300),
          reverseTransitionDuration: const Duration(milliseconds: 260),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            if (fadeOnly) {
              return FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
                child: child,
              );
            }
            return FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.08, 0.0),
                  end: Offset.zero,
                ).animate(curved),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
                  child: child,
                ),
              ),
            );
          },
        );
      },
    );
  }

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: splash,
    routes: [
      _buildRoute(
        path: splash,
        fadeOnly: true,
        builder: (context, state) => const SplashScreen(),
      ),
      _buildRoute(
        path: coachProfile,
        builder: (context, state) => const CoachProfileScreen(),
      ),
      _buildRoute(
        path: coachStudio,
        fadeOnly: true,
        redirect: (context, state) {
          if (AuthService.isAuthenticated && AuthService.isAdmin) {
            return AppRoutes.adminPanel;
          }
          if (AuthService.isAuthenticated && !AuthService.isTrainer) {
            return AppRoutes.home;
          }
          return null;
        },
        builder: (context, state) {
          final initialTab = state.extra as int? ?? 0;
          return CoachStudioScreen(initialTab: initialTab);
        },
      ),
      _buildRoute(
        path: adminPanel,
        fadeOnly: true,
        builder: (context, state) {
          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            return AdminPanelScreen(
              initialTab: map['tab'] as int? ?? 0,
              initialManageSection: map['section'] as String?,
            );
          }
          final initialTab = state.extra as int? ?? 0;
          return AdminPanelScreen(initialTab: initialTab);
        },
      ),
      _buildRoute(
        path: adminProfile,
        builder: (context, state) => const AdminProfileScreen(),
      ),
      _buildRoute(
        path: adminTrainersClients,
        builder: (context, state) => const AdminTrainersClientsScreen(),
      ),
      _buildRoute(
        path: login,
        fadeOnly: true,
        builder: (context, state) => const LoginScreen(),
      ),
      _buildRoute(
        path: signup,
        builder: (context, state) => SignUpScreen(
          initialEmail: state.extra is String ? state.extra as String : null,
        ),
      ),
      _buildRoute(
        path: onboarding,
        builder: (context, state) => const MemberOnboardingScreen(),
      ),
      _buildRoute(
        path: superAdmin,
        builder: (context, state) => const SuperAdminScreen(),
      ),
      _buildRoute(
        path: '/',
        fadeOnly: true,
        redirect: (context, state) {
          if (AuthService.isAuthenticated && AuthService.isAdmin) {
            return AppRoutes.adminPanel;
          }
          if (AuthService.isAuthenticated && AuthService.isTrainer) {
            return AppRoutes.coachStudio;
          }
          if (!AuthService.isAuthenticated &&
              !OnboardingService.profileNotifier.value.completed) {
            return AppRoutes.onboarding;
          }
          return null;
        },
        builder: (context, state) {
          final initialIndex = state.extra as int? ?? 0;
          return MainScreen(
            key: ValueKey('main-$initialIndex'),
            initialIndex: initialIndex,
          );
        },
      ),
      _buildRoute(
        path: workoutDetails,
        builder: (context, state) {
          if (state.extra is WorkoutProgram) {
            final program = state.extra as WorkoutProgram;
            return WorkoutDetailsScreen(program: program);
          } else if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            return WorkoutDetailsScreen(
              program: map['program'] as WorkoutProgram?,
              isTrainerMode: map['isTrainerMode'] as bool? ?? false,
              targetMemberId: map['targetMemberId'] as int?,
              targetMemberName: map['targetMemberName'] as String?,
              coachPlan: map['coachPlan'] as CoachWorkoutPlan?,
            );
          }
          final program = state.extra as WorkoutProgram?;
          return WorkoutDetailsScreen(program: program);
        },
      ),
      _buildRoute(
        path: workoutSession,
        builder: (context, state) {
          if (state.extra is WorkoutProgram) {
            final program = state.extra as WorkoutProgram;
            return WorkoutSessionScreen(program: program);
          } else if (state.extra is List<WorkoutExercise>) {
            final exercises = state.extra as List<WorkoutExercise>;
            return WorkoutSessionScreen(exercises: exercises);
          } else if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            return WorkoutSessionScreen(
              program: map['program'] as WorkoutProgram?,
              exercises: map['exercises'] as List<WorkoutExercise>?,
              workoutTitle: map['workoutTitle'] as String?,
              isTrainerMode: map['isTrainerMode'] as bool? ?? false,
              targetMemberId: map['targetMemberId'] as int?,
              targetMemberName: map['targetMemberName'] as String?,
            );
          }
          return const WorkoutSessionScreen();
        },
      ),
      _buildRoute(
        path: workoutLibrary,
        builder: (context, state) => const WorkoutLibraryScreen(),
      ),
      _buildRoute(
        path: workoutCompleted,
        builder: (context, state) {
          if (state.extra is WorkoutCompletedArgs) {
            final args = state.extra as WorkoutCompletedArgs;
            return WorkoutCompletedScreen(
              exercises: args.exercises,
              workoutTitle: args.workoutTitle,
              durationMinutes: args.durationMinutes,
              caloriesBurnt: args.caloriesBurnt,
              totalSets: args.totalSets,
              totalReps: args.totalReps,
              formattedDuration: args.formattedDuration,
              totalVolumeKg: args.totalVolumeKg,
              loggedExerciseSummaries: args.loggedExerciseSummaries,
              loggedSetLists: args.loggedSetLists,
              isTrainerMode: args.isTrainerMode,
              targetMemberId: args.targetMemberId,
              targetMemberName: args.targetMemberName,
            );
          }
          if (state.extra is List<WorkoutExercise>) {
            final exercises = state.extra as List<WorkoutExercise>;
            return WorkoutCompletedScreen(exercises: exercises);
          }
          return const WorkoutCompletedScreen(
            exercises: WorkoutDummyData.chestWorkout,
          );
        },
      ),
      _buildRoute(
        path: foodScanner,
        builder: (context, state) => const FoodScannerScreen(),
      ),
      _buildRoute(
        path: addFood,
        builder: (context, state) {
          final mealType = state.extra as MealType;
          return AddFoodScreen(mealType: mealType);
        },
      ),
      _buildRoute(
        path: foodDetails,
        builder: (context, state) {
          final args = state.extra as FoodDetailsArgs;

          return FoodDetailsScreen(
            food: args.food,
            mode: args.mode,
            dateText: args.dateText,
            mealType: args.mealType,
          );
        },
      ),
      _buildRoute(
        path: profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      _buildRoute(
        path: AppRoutes.trainerDetails,
        builder: (context, state) {
          final tabIndex = state.extra as int? ?? 0;
          return TrainerDetailsScreen(initialTabIndex: tabIndex);
        },
      ),
      _buildRoute(
        path: AppRoutes.trainerChat,
        builder: (context, state) {
          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            final trainer = map['trainer'] as TrainerProfile? ??
                GymClassesService.findTrainerOrFallback();
            final clientName = map['clientName'] as String?;
            return TrainerChatScreen(trainer: trainer, clientName: clientName);
          }
          final trainer = state.extra as TrainerProfile? ??
              GymClassesService.findTrainerOrFallback();
          return TrainerChatScreen(trainer: trainer);
        },
      ),
      _buildRoute(
        path: AppRoutes.community,
        builder: (context, state) => const CommunityScreen(),
      ),
      _buildRoute(
        path: AppRoutes.membership,
        builder: (context, state) => const MembershipScreen(),
      ),
      _buildRoute(
        path: AppRoutes.badges,
        builder: (context, state) => const BadgesScreen(),
      ),
      _buildRoute(
        path: AppRoutes.progressPhotos,
        builder: (context, state) => const ProgressPhotosScreen(),
      ),
      _buildRoute(
        path: AppRoutes.inbodyReport,
        builder: (context, state) => const InBodyFullReportScreen(),
      ),
      _buildRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
    ],
  );
}
