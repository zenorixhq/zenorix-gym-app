import 'package:fitnessapp/core/constants/supabase_constants.dart';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/badges/services/badges_service.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/inbody/services/progress_photo_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/nutrition/services/water_service.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/profile/services/wearables_service.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/features/trainer/services/trainer_chat_service.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/features/workout/services/recovery_schedule_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    anonKey: SupabaseConstants.supabaseAnonKey,
  );

  await MembershipService.initialize();
  await InbodyService.initialize();
  await ProgressPhotoService.initialize();
  await NutritionService.initialize();
  await WaterService.initialize();
  await WorkoutService.initialize();
  await ProfileImageService.initialize();
  await UserProfileService.initialize();
  await RecoveryScheduleService.initialize();
  await ProgressiveOverloadService.initialize();
  await WorkoutLibraryService.initialize();
  await BookingService.initialize();
  await CoachStudioService.initialize();
  await GymClassesService.initialize();
  await TrainerChatService.initialize();
  await CommunityService.initialize();
  await AdminService.initialize();
  await GymSyncService.initialize();
  BadgesService.initialize();
  await AchievementNotificationService.initialize();
  await WearablesService.initialize();

  runApp(const ProviderScope(child: MyApp()));
}