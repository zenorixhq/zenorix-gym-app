import 'package:fitnessapp/core/auth/user_scope.dart';
import 'package:fitnessapp/core/constants/gym_branches.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_details_screen.dart';
import 'package:fitnessapp/features/workout/presentation/screens/workout_session_screen.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_exercise_card.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/workout_log_exercise_card.dart';
import 'package:fitnessapp/features/workout/services/custom_routine_service.dart';
import 'package:fitnessapp/features/workout/viewmodels/workout_session_view_model.dart';
import 'package:fitnessapp/features/workout/data/muscle_map_svg_paths.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/dynamic_muscle_diagram.dart';
import 'package:fitnessapp/features/workout/services/training_frequency_service.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/screens/admin_panel_screen.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_home_tab.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_manage_tab.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/auth/presentation/screens/member_onboarding_screen.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/auth/services/onboarding_service.dart';
import 'package:fitnessapp/features/membership/services/membership_service.dart';
import 'package:fitnessapp/features/membership/services/payment_service.dart';
import 'package:fitnessapp/features/community/models/community_post_model.dart';
import 'package:fitnessapp/features/community/presentation/screens/community_screen.dart';
import 'package:fitnessapp/features/community/models/gym_challenge_model.dart';
import 'package:fitnessapp/features/community/models/leaderboard_model.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/home/presentation/widgets/community_spotlight_card.dart';
import 'package:fitnessapp/features/inbody/presentation/widgets/goal_physique_section.dart';
import 'package:fitnessapp/features/inbody/services/inbody_import_parser.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/features/nutrition/services/open_food_facts_service.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/edit_profile_modal.dart';
import 'package:fitnessapp/features/profile/services/profile_image_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/features/trainer/services/trainer_chat_service.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_detail_modal.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/splash/presentation/screens/splash_screen.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/coach_profile_screen.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/coach_studio_screen.dart';
import 'package:fitnessapp/features/trainer/presentation/screens/trainer_details_screen.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_post_session_dialog.dart';
import 'package:fitnessapp/features/trainer/presentation/widgets/coach_session_dialog.dart';
import 'package:fitnessapp/shared/layout/main_screen.dart';
import 'package:fitnessapp/shared/widgets/app_bottom_navbar.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:fitnessapp/features/super_admin/services/super_admin_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Category 1: Core Unit Tests - Trainer & Booking Models', () {
    test('BookingModel serialization and json round-trip', () {
      final now = DateTime(2026, 11, 19);
      final booking = BookingModel(
        id: 'bk_123',
        userId: 'user_45',
        bookingType: 'pt',
        title: '1-on-1 PT with Georgia',
        instructor: 'Georgia Miller',
        bookingDate: now,
        timeSlot: '10:30 AM',
        durationMinutes: 60,
        status: 'confirmed',
      );

      final json = booking.toJson();
      expect(json['id'], 'bk_123');
      expect(json['booking_type'], 'pt');
      expect(json['booking_date'], '2026-11-19');

      final deserialized = BookingModel.fromJson(json);
      expect(deserialized.id, booking.id);
      expect(deserialized.title, booking.title);
      expect(deserialized.isConfirmed, isTrue);
      expect(deserialized.isPersonalTraining, isTrue);
    });

    test('GymClassItem capacity and filling-fast calculation', () {
      const fastFillingClass = GymClassItem(
        id: 'c1',
        title: 'HIIT Blast',
        instructor: 'Alex Rivera',
        category: 'Class',
        categoryTag: 'HIIT',
        durationMinutes: 45,
        intensity: 'High',
        caloriesBurn: '500 kcal',
        description: 'Metabolic HIIT',
        availableSlots: ['07:00 AM'],
        maxCapacity: 20,
        bookedCount: 18,
      );

      expect(fastFillingClass.remainingSpots, 2);
      expect(fastFillingClass.isFillingFast, isTrue);
      expect(fastFillingClass.isFull, isFalse);

      const fullClass = GymClassItem(
        id: 'c2',
        title: 'Yoga',
        instructor: 'Elena',
        category: 'Class',
        categoryTag: 'Yoga',
        durationMinutes: 60,
        intensity: 'Moderate',
        caloriesBurn: '250 kcal',
        description: 'Vinyasa',
        availableSlots: ['06:30 AM'],
        maxCapacity: 10,
        bookedCount: 10,
      );

      expect(fullClass.remainingSpots, 0);
      expect(fullClass.isFull, isTrue);
      expect(fullClass.isFillingFast, isFalse);
    });
  });

  group('Category 1: Core Unit Tests - Community & Leaderboard Models', () {
    test('CommunityPost copyWith correctly mutates like and comment states', () {
      final post = CommunityPost(
        id: 'post_test',
        authorName: 'Alex Rivera',
        authorAvatar: 'https://example.com/avatar.jpg',
        authorBadge: 'Coach',
        postType: 'workout',
        content: 'Crushed leg day today!',
        timestamp: DateTime(2026, 11, 19, 10, 0),
        likesCount: 5,
        isLikedByMe: false,
      );

      final liked = post.copyWith(isLikedByMe: true, likesCount: 6);
      expect(liked.isLikedByMe, isTrue);
      expect(liked.likesCount, 6);
      expect(liked.authorName, 'Alex Rivera');
    });

    test('GymChallenge progress percentage clamping', () {
      const challenge = GymChallenge(
        id: 'ch_test',
        title: '100k Steps Challenge',
        category: 'Steps',
        description: 'Walk 100k steps',
        rewardBadge: 'Century Strider',
        participantsCount: 50,
        daysLeft: 10,
        progressPercent: 0.65,
        targetText: '65,000 / 100,000 steps',
        isJoined: false,
        bannerImageUrl: 'https://example.com/banner.jpg',
      );

      final joined = challenge.copyWith(isJoined: true, participantsCount: 51);
      expect(joined.isJoined, isTrue);
      expect(joined.participantsCount, 51);
    });

    test('LeaderboardEntry rank ordering and currentUser flag', () {
      const topEntry = LeaderboardEntry(
        rank: 1,
        name: 'Dave Morrison',
        avatar: 'https://example.com/dave.jpg',
        valueText: '42,850 kg',
        subtitle: 'Heavy Lifter',
        badgeText: 'Gold Tier',
      );

      const userEntry = LeaderboardEntry(
        rank: 4,
        name: 'Alan Joseph',
        avatar: 'https://example.com/alan.jpg',
        valueText: '26,400 kg',
        subtitle: 'Chest Dominance',
        badgeText: 'Top 5%',
        isCurrentUser: true,
      );

      expect(topEntry.rank < userEntry.rank, isTrue);
      expect(userEntry.isCurrentUser, isTrue);
      expect(topEntry.isCurrentUser, isFalse);
    });
  });

  group('Category 2: Upcoming Workouts Dynamic Resolution Tests', () {
    test('resolveDefaultWeightForExercise returns realistic weights for known exercises', () {
      expect(CoachStudioService.resolveDefaultWeightForExercise('Bench Press'), '60');
      expect(CoachStudioService.resolveDefaultWeightForExercise('Incline Dumbbell Press'), '22');
      expect(CoachStudioService.resolveDefaultWeightForExercise('Dumbbell Lateral Raise'), '10');
      expect(CoachStudioService.resolveDefaultWeightForExercise('dumbell raises'), '10');
      expect(CoachStudioService.resolveDefaultWeightForExercise('Pec Deck Fly'), '45');
      expect(CoachStudioService.resolveDefaultWeightForExercise('Chest Fly'), '14');
      expect(CoachStudioService.resolveDefaultWeightForExercise('Hip rotations'), 'Bodyweight');
    });

    test('resolveDefaultSetsRepsForExercise parses explicit targets and library exercises', () {
      final (s1, r1) = CoachStudioService.resolveDefaultSetsRepsForExercise('Bench Press', explicitTarget: '4 × 12');
      expect(s1, '4');
      expect(r1, '12');

      final (s2, r2) = CoachStudioService.resolveDefaultSetsRepsForExercise('Dumbbell Lateral Raise');
      expect(s2, '3');
      expect(r2, '15');

      final (s3, r3) = CoachStudioService.resolveDefaultSetsRepsForExercise('Incline Dumbbell Press');
      expect(s3, '3');
      expect(r3, '12');
    });

    test('CoachExercise weight property serialization round-trip', () {
      const ex = CoachExercise(
        name: 'Incline Dumbbell Press',
        target: '3 × 12',
        weight: '22',
        cue: 'Slow eccentric',
      );

      final json = ex.toJson();
      expect(json['weight'], '22');

      final fromJson = CoachExercise.fromJson(json);
      expect(fromJson.weight, '22');
      expect(fromJson.name, 'Incline Dumbbell Press');
    });

    test('ExerciseProgression nextWeightIncrement provides valid progressive overload increment', () {
      const overloadProgression = ExerciseProgression(
        exerciseTitle: 'Bench Press',
        previousWeight: 60,
        previousReps: 10,
        currentWeight: 62.5,
        currentReps: 10,
        history: [],
      );
      expect(overloadProgression.nextWeightIncrement, 2.5);

      const matchedProgression = ExerciseProgression(
        exerciseTitle: 'Bench Press',
        previousWeight: 60,
        previousReps: 10,
        currentWeight: 60,
        currentReps: 10,
        history: [],
      );
      expect(matchedProgression.nextWeightIncrement, 2.5);

      const dumbbellProgression = ExerciseProgression(
        exerciseTitle: 'Dumbbell Curl',
        previousWeight: 14,
        previousReps: 12,
        currentWeight: 14,
        currentReps: 12,
        history: [],
      );
      expect(dumbbellProgression.nextWeightIncrement, 1.25);
    });

    test('First-time client exercise has no progressive overload badge or delta', () {
      final firstTimeProgression = ProgressiveOverloadService.getProgression(
        'Bench Press',
        targetWeight: 85.0,
      );

      expect(firstTimeProgression.hasProgression, isFalse);
      expect(firstTimeProgression.previousWeight, 0.0);
      expect(firstTimeProgression.currentWeight, 85.0);
      expect(firstTimeProgression.weightDelta, 0.0);
      expect(firstTimeProgression.deltaBadgeText, '');
      expect(firstTimeProgression.isOverload, isFalse);
      expect(firstTimeProgression.isRegression, isFalse);
    });

    test('Progressive overload accurately calculates dynamic delta between sessions', () async {
      await ProgressiveOverloadService.clearAll();

      // Session 1: Client lifts 80 kg
      await ProgressiveOverloadService.recordCompletedSession(
        'Bench Press',
        weight: 80.0,
        reps: 10,
      );

      // Session 1 completed: baseline established, still no overload
      var p = ProgressiveOverloadService.getProgression('Bench Press');
      expect(p.hasProgression, isFalse);
      expect(p.currentWeight, 80.0);

      // Session 2: Coach/client sets 85 kg
      p = ProgressiveOverloadService.getProgression('Bench Press', targetWeight: 85.0);
      expect(p.hasProgression, isTrue);
      expect(p.previousWeight, 80.0);
      expect(p.currentWeight, 85.0);
      expect(p.weightDelta, 5.0);
      expect(p.deltaBadgeText, '+5 kg');
      expect(p.isOverload, isTrue);

      // Session 2 completed at 85 kg
      await ProgressiveOverloadService.recordCompletedSession(
        'Bench Press',
        weight: 85.0,
        reps: 10,
      );

      // Session 3: Deload to 82.5 kg
      p = ProgressiveOverloadService.getProgression('Bench Press', targetWeight: 82.5);
      expect(p.hasProgression, isTrue);
      expect(p.previousWeight, 85.0);
      expect(p.currentWeight, 82.5);
      expect(p.weightDelta, -2.5);
      expect(p.deltaBadgeText, '-2.5 kg');
      expect(p.isRegression, isTrue);
    });
  });

  group('Category 3: Messaging Logic Tests', () {
    test('ChatMessage json serialization and client/trainer sender detection', () {
      final now = DateTime(2026, 11, 27, 2, 30);
      final clientMsg = ChatMessage(
        id: 'msg_101',
        trainerId: 'trainer-georgia',
        sender: 'user',
        senderName: 'Anagh Sanil',
        text: 'What time is our PT slot?',
        timestamp: now,
      );

      expect(clientMsg.isUser, isTrue);
      expect(clientMsg.conversationId, 'trainer-georgia');

      final json = clientMsg.toJson();
      expect(json['sender'], 'user');
      expect(json['trainer_id'], 'trainer-georgia');
      expect(json['sender_name'], 'Anagh Sanil');

      final fromJson = ChatMessage.fromJson(json);
      expect(fromJson.text, clientMsg.text);
      expect(fromJson.isUser, isTrue);
      expect(fromJson.senderName, 'Anagh Sanil');

      final coachMsg = ChatMessage(
        id: 'msg_102',
        trainerId: 'trainer-georgia',
        sender: 'trainer',
        senderName: 'Coach Georgia',
        text: 'Locked in for 10:00 AM!',
        timestamp: now.add(const Duration(minutes: 1)),
      );

      expect(coachMsg.isUser, isFalse);
      expect(coachMsg.sender, 'trainer');
    });

    test('TrainerChatService seed messages are populated for trainers', () {
      final georgiaMessages = TrainerChatService.getSeedMessagesFor('trainer-georgia');
      expect(georgiaMessages.isNotEmpty, isTrue);
      expect(georgiaMessages.any((m) => m.sender == 'trainer'), isTrue);

      final davidMessages = TrainerChatService.getSeedMessagesFor('trainer-georgia_david_kim');
      expect(davidMessages.isNotEmpty, isTrue);
    });
  });

  group('Category 5: Unit 45 Loading Animation & Quotes', () {
    test('kUnit45MotivationalQuotes has exactly 10 distinct, non-empty quotes', () {
      expect(kUnit45MotivationalQuotes.length, 10);
      final uniqueQuotes = kUnit45MotivationalQuotes.toSet();
      expect(uniqueQuotes.length, 10);
      for (final quote in kUnit45MotivationalQuotes) {
        expect(quote.trim().isNotEmpty, isTrue);
        expect(quote.length, greaterThan(15));
      }
    });

    testWidgets('Unit45LoadingWidget renders emblem spinner and cycles quotes every 4s', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Unit45LoadingWidget(
              quoteInterval: Duration(seconds: 4),
            ),
          ),
        ),
      );

      // Verify Unit45EmblemSpinner and initial quote are rendered
      expect(find.byType(Unit45EmblemSpinner), findsOneWidget);
      expect(find.text(kUnit45MotivationalQuotes[0]), findsOneWidget);

      // Advance time by 4.3 seconds to trigger sequential quote rotation
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(Unit45EmblemSpinner), findsOneWidget);
      expect(find.text(kUnit45MotivationalQuotes[1]), findsOneWidget);
    });

    testWidgets('Unit45LoadingScreen renders cleanly in full-screen scaffold', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Unit45LoadingScreen(subtitle: 'TEST LOADING'),
        ),
      );

      expect(find.byType(Unit45EmblemSpinner), findsOneWidget);
      expect(find.text('TEST LOADING'), findsOneWidget);
    });

    testWidgets('Unit45LoadingOverlay toggles overlay based on isLoading state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Unit45LoadingOverlay(
              isLoading: true,
              message: 'OVERLAY ACTIVE',
              child: Text('Underlying Screen Content'),
            ),
          ),
        ),
      );

      expect(find.text('Underlying Screen Content'), findsOneWidget);
      expect(find.text('OVERLAY ACTIVE'), findsOneWidget);
    });

    testWidgets('SplashScreen renders identical Unit45LoadingWidget with emblem spinner', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(displayDuration: Duration(hours: 1)),
        ),
      );

      expect(find.byType(Unit45LoadingWidget), findsOneWidget);
      expect(find.byType(Unit45EmblemSpinner), findsOneWidget);
      expect(find.text('One rep at a time.'), findsOneWidget);
    });
  });

  group('Category 6: Trainer Signup/Signin & Profile Edit Tests', () {
    test('UserProfile serialization, deserialization and copyWith', () {
      const profile = UserProfile(
        fullName: 'Alex Rivera',
        email: 'alex@unit45gym.com',
        phone: '+91 91234 56789',
        address: 'MG Road, Kochi, Kerala',
        gymBranch: 'Unit45 Fitness Academy • Kochi',
        role: 'trainer',
        specialization: 'HIIT & Boxing',
        bio: 'Olympic boxing coach with 10 years experience.',
      );

      expect(profile.isTrainer, isTrue);
      final json = profile.toJson();
      expect(json['role'], 'trainer');
      expect(json['specialization'], 'HIIT & Boxing');

      final fromJson = UserProfile.fromJson(json);
      expect(fromJson.fullName, 'Alex Rivera');
      expect(fromJson.isTrainer, isTrue);
      expect(fromJson.gymBranch, 'Unit45 Fitness Academy • Kochi');

      final updated = fromJson.copyWith(fullName: 'Alexander Rivera', phone: '+91 99999 88888');
      expect(updated.fullName, 'Alexander Rivera');
      expect(updated.phone, '+91 99999 88888');
      expect(updated.isTrainer, isTrue);
    });

    test('UserProfileService updates state and notifies listeners', () async {
      SharedPreferences.setMockInitialValues({});
      await UserProfileService.updateProfile(
        fullName: 'Test Coach',
        phone: '+91 77777 66666',
        address: 'Marine Drive, Kochi',
        specialization: 'Strength & Conditioning',
      );

      expect(UserProfileService.currentProfile.fullName, 'Test Coach');
      expect(UserProfileService.currentProfile.phone, '+91 77777 66666');
      expect(UserProfileService.currentProfile.address, 'Marine Drive, Kochi');
      expect(UserProfileService.currentProfile.specialization, 'Strength & Conditioning');
    });

    testWidgets('EditProfileModal renders for member and trainer', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EditProfileModal(isTrainer: false),
          ),
        ),
      );

      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Residential Address / City'), findsOneWidget);
      expect(find.text('Assigned Gym Branch'), findsOneWidget);
      expect(find.text('Save Profile'), findsOneWidget);
    });

    testWidgets('CoachProfileScreen renders full-page profile with uppercase EDIT chip and matching menu tiles', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CoachProfileScreen(),
        ),
      );

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('EDIT'), findsOneWidget);
      expect(find.text('PHOTO & CROP'), findsOneWidget);
      expect(find.text('Edit Profile Information'), findsOneWidget);
      expect(find.text('Trainer Accreditation'), findsOneWidget);
      expect(find.text('COACH ACTIVE'), findsOneWidget);
    });

    test('Point 1 & 4: Coach assigned workout is view-only and weight is consistent', () async {
      SharedPreferences.setMockInitialValues({});
      await CoachStudioService.initialize();

      // Coach assigns custom plan with 85kg Bench Press
      final plan = CoachWorkoutPlan(
        title: 'Chest & Shoulders Hypertrophy',
        category: 'Strength',
        duration: '50 min',
        exercises: [
          CoachExercise(name: 'Barbell Bench Press', target: '3 × 10', weight: '85'),
        ],
      );

      await CoachStudioService.setMemberCustomPlan(0, plan);
      final member = CoachStudioService.membersNotifier.value.firstWhere((m) => m.id == 0);
      expect(member.customPlan, isNotNull);
      expect(member.customPlan!.exercises.first.weight, '85');

      // Program from coach plan maps weight correctly
      final prog = WorkoutLibraryService.programFromCoachPlan(plan);
      expect(prog.exercises.first.recommendedWeight, contains('85'));

      // Progressive overload service resolves weight
      final overload = ProgressiveOverloadService.getProgression('Barbell Bench Press', targetWeight: 85);
      expect(overload.currentWeight, 85.0);
    });

    test('Point 2: NutritionService logs meal locally and recomputes totals', () async {
      SharedPreferences.setMockInitialValues({});
      await NutritionService.initialize();

      const testFood = FoodModel(
        id: 'food_egg',
        name: 'Whole Boiled Egg',
        calories: 78,
        protein: 6.3,
        carbs: 0.6,
        fat: 5.3,
        servingSize: 1,
        servingUnit: 'large egg',
        image: 'assets/images/nutrition/egg.png',
      );

      await NutritionService.logMeal(
        mealType: MealType.breakfast,
        food: testFood,
        servings: 2,
      );

      expect(NutritionService.mealLogsNotifier.value.isNotEmpty, isTrue);
      expect(NutritionService.mealLogsNotifier.value.first['food_name'], 'Whole Boiled Egg');
      expect(NutritionService.todayTotalsNotifier.value['calories'], 156.0);
    });

    test('Point 3: Booking another trainer does not pollute Coach Georgia sessions', () async {
      SharedPreferences.setMockInitialValues({});
      await CoachStudioService.initialize();
      final initialGeorgiaSessions = CoachStudioService.sessionsNotifier.value
          .where((s) => s.instructor != null && s.instructor!.toLowerCase().contains('georgia'))
          .length;

      // Booking for Alex Rivera
      final alexBooking = BookingModel(
        id: 'bk_alex_1',
        userId: 'user_alex_1',
        title: 'HIIT Metabolic Blast',
        instructor: 'Alex Rivera',
        bookingDate: DateTime.now(),
        timeSlot: '08:00 AM',
        durationMinutes: 45,
        bookingType: 'Class',
      );

      await BookingService.createBooking(alexBooking);

      // Verify Coach Georgia's session count did not change
      final updatedGeorgiaSessions = CoachStudioService.sessionsNotifier.value
          .where((s) => s.instructor != null && s.instructor!.toLowerCase().contains('georgia'))
          .length;
      expect(updatedGeorgiaSessions, initialGeorgiaSessions);
    });

    test('Point 5: Trainer posts class session and it updates GymClassesService', () async {
      SharedPreferences.setMockInitialValues({});
      await GymClassesService.initialize();

      final newClass = const GymClassItem(
        id: 'test_sunset_hiit',
        title: 'Sunset HIIT Circuit',
        instructor: 'Georgia Miller',
        category: 'Class',
        categoryTag: 'HIIT',
        time: '05:30 PM',
        durationMinutes: 45,
        intensity: 'High',
        caloriesBurn: '500 kcal',
        description: 'High energy circuit with kettlebells.',
        availableSlots: ['05:30 PM'],
        maxCapacity: 12,
      );

      await GymClassesService.postClass(newClass);

      expect(GymClassesService.classesNotifier.value.any((c) => c.id == 'test_sunset_hiit'), isTrue);
      expect(GymClassesService.classesNotifier.value.first.title, 'Sunset HIIT Circuit');
    });

    test('Point 6: Add library program to upcoming plans adds all exercises', () async {
      SharedPreferences.setMockInitialValues({});
      await CoachStudioService.initialize();

      final program = WorkoutLibraryService.defaultWorkout;
      await CoachStudioService.addProgramToUpcoming(program, memberId: 0);

      final member = CoachStudioService.membersNotifier.value.firstWhere((m) => m.id == 0);
      expect(member.upcomingWorkouts.length, greaterThanOrEqualTo(program.exercises.length));
    });
  });

  group('Category 7: Schedule Date/Time, Unified Weight Sync & Single Exercise Actions', () {
    test('Post Session stores exact scheduledDate and registers session on that date', () async {
      SharedPreferences.setMockInitialValues({});
      await CoachStudioService.initialize();
      await GymClassesService.initialize();

      const futureDate = '2026-12-05';
      const newClass = GymClassItem(
        id: 'dated_hiit_1205',
        title: 'Saturday Morning HIIT',
        instructor: 'Georgia Miller',
        category: 'Class',
        categoryTag: 'HIIT',
        time: '09:15 AM',
        durationMinutes: 45,
        intensity: 'High',
        caloriesBurn: '500 kcal',
        description: 'Dated weekend session.',
        availableSlots: ['09:15 AM'],
        maxCapacity: 14,
        scheduledDate: futureDate,
      );

      await GymClassesService.postClass(newClass);

      final foundClass = GymClassesService.classesNotifier.value
          .firstWhere((c) => c.id == 'dated_hiit_1205');
      expect(foundClass.scheduledDate, futureDate);
      expect(foundClass.time, '09:15 AM');

      final matchedSession = CoachStudioService.sessionsNotifier.value
          .firstWhere((s) => s.id == 'class_dated_hiit_1205');
      expect(matchedSession.date, futureDate);
      expect(matchedSession.time, '09:15 AM');
    });

    test('Editing exercise weight, sets, and reps preserves custom values over static defaults', () async {
      SharedPreferences.setMockInitialValues({});
      await CoachStudioService.initialize();
      await ProgressiveOverloadService.clearAll();

      // User edits Bench Press to 10 kg, 3 sets, 12 reps
      await ProgressiveOverloadService.updateWeight(
        'Bench Press',
        10.0,
        newSets: 3,
        newReps: 12,
      );

      // Even when callers pass library static default 60 kg / 10 reps, preferExisting preserves 10 kg / 3 sets / 12 reps
      final resolved = ProgressiveOverloadService.getProgression(
        'Bench Press',
        targetWeight: 60.0,
        targetSets: 3,
        targetReps: 10,
        preferExisting: true,
      );

      expect(resolved.currentWeight, 10.0);
      expect(resolved.currentSets, 3);
      expect(resolved.currentReps, 12);
    });

    testWidgets('ExerciseDetailModal shows edited 10 kg x 12 reps and renders Add to Plan + Log Workout buttons', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CoachStudioService.initialize();
      await ProgressiveOverloadService.clearAll();

      await ProgressiveOverloadService.updateWeight(
        'Romanian Deadlift (RDL)',
        10.0,
        newSets: 3,
        newReps: 12,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 800,
              child: ExerciseDetailModal(
                exercise: WorkoutLibraryService.romanianDeadlift,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Info tab reflects edited weight & reps (not hardcoded 60 kg)
      expect(find.text('10 kg × 12 reps'), findsOneWidget);
      expect(find.text('1 of 3'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);

      // Two consistent bottom action buttons are present
      expect(find.text('Add to Plan'), findsOneWidget);
      expect(find.text('Log Workout'), findsOneWidget);

      // Tapping Add to Plan adds single workout with explicit targets to Upcoming Plans
      await tester.tap(find.text('Add to Plan'));
      await tester.pumpAndSettle();

      // Instant in-modal confirmation banner & confirmed button state prevent duplicate taps
      expect(find.text('Added to Plan'), findsOneWidget);
      expect(find.text('Added "Romanian Deadlift (RDL)" to your Upcoming Plans!'), findsOneWidget);

      final member = CoachStudioService.membersNotifier.value.firstWhere((m) => m.id == 0);
      final addedList = member.upcomingWorkouts
          .where((u) => u.name == 'Romanian Deadlift (RDL)')
          .toList();
      expect(addedList.length, 1);
      final added = addedList.last;
      expect(added.weight, '10');
      expect(added.sets, '3');
      expect(added.reps, '12');
      expect(added.isCoachPrescribed, isFalse);

      // Tapping again does not duplicate
      await tester.tap(find.text('Added to Plan'));
      await tester.pumpAndSettle();
      final afterSecondTap = CoachStudioService.membersNotifier.value
          .firstWhere((m) => m.id == 0)
          .upcomingWorkouts
          .where((u) => u.name == 'Romanian Deadlift (RDL)')
          .toList();
      expect(afterSecondTap.length, 1);
    });

    test('TrainerChatService.sendMessage does not trigger auto-reply from trainer', () async {
      SharedPreferences.setMockInitialValues({});
      await TrainerChatService.initialize();

      const convId = 'trainer-georgia_no_auto_reply_test';
      final initialCount = TrainerChatService.getMessages(convId).length;

      await TrainerChatService.sendMessage(
        trainerId: convId,
        text: 'hi',
        sender: 'user',
        senderName: 'Anagh Sanil',
      );

      // Wait longer than the old 1400ms simulated reply delay
      await Future.delayed(const Duration(milliseconds: 1700));

      final afterMsgs = TrainerChatService.getMessages(convId);
      expect(afterMsgs.length, initialCount + 1);
      expect(afterMsgs.last.text, 'hi');
      expect(afterMsgs.last.sender, 'user');
    });

    testWidgets('MainScreen hides bottom navbar while loading and reveals tabs after fade-out', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CoachStudioService.initialize();

      await tester.pumpWidget(
        const MaterialApp(
          home: MainScreen(),
        ),
      );

      // While loading: Unit45LoadingWidget is visible, AppBottomNavbar is NOT shown or hidden behind
      expect(find.byType(Unit45LoadingWidget), findsOneWidget);
      expect(find.byType(AppBottomNavbar), findsNothing);

      // Wait for initial load + fade-out transition (max 3s + 450ms)
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 600));

      // Loading screen is completely gone and bottom navbar + Home are visible
      expect(find.byType(Unit45LoadingWidget), findsNothing);
      expect(find.byType(AppBottomNavbar), findsOneWidget);
    });

    test('CommunityService persists trainer post and reflects same post for client view', () async {
      SharedPreferences.setMockInitialValues({});
      await CommunityService.resetForTest();
      await UserProfileService.resetToDefault(isTrainer: true);
      await CommunityService.initialize();

      await CommunityService.createPost(
        content: 'Team leg day at 6 PM sharp!',
        postType: 'workout share',
        stats: const {'Volume': '12000 kg', 'Status': 'Completed'},
      );

      final trainerPosts = CommunityService.postsNotifier.value;
      expect(trainerPosts.first.content, 'Team leg day at 6 PM sharp!');
      expect(trainerPosts.first.authorBadge, 'Certified Coach');
      expect(trainerPosts.first.authorName.toLowerCase(), contains('coach'));

      // Simulate restart/switch to client view reloading from shared storage
      await UserProfileService.resetToDefault(isTrainer: false);
      await CommunityService.resetForTest();
      await CommunityService.initialize();

      final clientPosts = CommunityService.postsNotifier.value;
      expect(clientPosts.any((p) => p.content == 'Team leg day at 6 PM sharp!'), isTrue);
      final synced = clientPosts.firstWhere((p) => p.content == 'Team leg day at 6 PM sharp!');
      expect(synced.authorBadge, 'Certified Coach');
    });

    testWidgets('CoachStudioScreen Home tab renders CommunitySpotlightCard with trainer post', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CommunityService.resetForTest();
      await UserProfileService.resetToDefault(isTrainer: true);
      await CoachStudioService.initialize();
      await CommunityService.initialize();

      await CommunityService.createPost(content: 'Trainer community spotlight sync check');

      await tester.pumpWidget(
        const MaterialApp(
          home: CoachStudioScreen(),
        ),
      );

      // Advance past loading screen + fade transition
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(CommunitySpotlightCard), findsOneWidget);
      expect(find.text('Unit 45 Gym Community'), findsOneWidget);
      expect(find.text('Trainer community spotlight sync check'), findsOneWidget);
      expect(find.text('Open Community & Leaderboard'), findsOneWidget);
    });
  });

  group('Category 8: Admin / Owner Panel Tests', () {
    test('AdminService renews membership, logs store sale, and publishes admin post to shared feed', () async {
      SharedPreferences.setMockInitialValues({});
      await AdminService.resetForTest();
      await CommunityService.resetForTest();
      await AdminService.initialize();

      final initialCollected = AdminService.todayCollectedAmount;
      await AdminService.renewMember(
        memberId: 'm_1',
        plan: 'Quarterly',
        paymentStatus: 'Received',
      );

      final anu = AdminService.membersNotifier.value.firstWhere((m) => m.id == 'm_1');
      expect(anu.plan, 'Quarterly');
      expect(anu.status, 'Active');
      expect(AdminService.todayCollectedAmount, initialCollected + 6800);

      // Record store sale and verify Store revenue & low stock reduction
      await AdminService.recordStockMovement(
        productId: 'inv_2',
        isSale: true,
        quantity: 2,
        memberName: 'Arjun Rao',
      );
      final whey = AdminService.inventoryNotifier.value.firstWhere((p) => p.id == 'inv_2');
      expect(whey.stock, 12);
      expect(AdminService.todayCollectedAmount, initialCollected + 6800 + 6400);

      // Publish community post from Admin and confirm shared CommunityService reflects it
      await AdminService.publishAdminCommunityPost('Sunday Deadlift Workshop at 10 AM!');
      expect(
        CommunityService.postsNotifier.value.any(
          (p) =>
              p.content == 'Sunday Deadlift Workshop at 10 AM!' &&
              p.authorName == 'Unit 45 Admin' &&
              p.authorBadge == 'Club Owner · Admin',
        ),
        isTrue,
      );
    });

    testWidgets('AdminPanelScreen renders Owner overview, Finance, Members, and Manage tabs', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AdminService.resetForTest();
      await CommunityService.resetForTest();
      await AdminService.initialize();

      await tester.pumpWidget(
        const MaterialApp(
          home: AdminPanelScreen(),
        ),
      );

      // Wait for loading transition
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Unit 45 Admin 👋'), findsOneWidget);
      expect(find.text('ACTIVE MEMBERS'), findsOneWidget);
      expect(find.text('Review renewals'), findsOneWidget);

      // Switch to Members tab
      await tester.tap(find.text('Members'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Anu Nair'), findsOneWidget);

      // Switch to Finance tab
      await tester.tap(find.text('Finance'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('NET COLLECTED TODAY'), findsOneWidget);

      // Switch to Manage tab & open Gym community
      await tester.tap(find.text('Manage'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('GYM OPERATIONS'), findsOneWidget);
      expect(find.text('Gym community'), findsOneWidget);

      await tester.tap(find.text('Gym community'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Write post'), findsOneWidget);
    });
  });

  group('Category 9: Admin Trainer Invitation & Unified Auth Flow', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AdminService.resetForTest();
      await UserProfileService.resetToDefault(isTrainer: false);
    });

    test('Admin pre-registers trainer email and verifies invitation', () async {
      const newTrainerEmail = 'coach.sam@unit45gym.com';

      expect(AdminService.isInvitedTrainerEmail(newTrainerEmail), isFalse);

      await AdminService.inviteTrainerEmail(newTrainerEmail);
      expect(AdminService.isInvitedTrainerEmail(newTrainerEmail), isTrue);
      expect(AdminService.invitedTrainerEmailsNotifier.value.contains(newTrainerEmail), isTrue);

      // Seed trainers should also be recognized
      expect(AdminService.isInvitedTrainerEmail('georgia@unit45gym.com'), isTrue);
      expect(AdminService.isInvitedTrainerEmail('alex@unit45gym.com'), isTrue);

      // Revocation works
      await AdminService.revokeTrainerInvite(newTrainerEmail);
      expect(AdminService.isInvitedTrainerEmail(newTrainerEmail), isFalse);
    });

    test('AuthService.signUp auto-assigns trainer role for invited email', () async {
      const invitedEmail = 'coach.marcus@unit45gym.com';
      await AdminService.inviteTrainerEmail(invitedEmail);

      // Sign up with role parameter 'client' (or default)
      try {
        await AuthService.signUp(
          email: invitedEmail,
          password: 'Password123',
          fullName: 'Marcus Vance',
          role: 'client', // Caller passed client, but system auto-detects trainer
        );
      } catch (_) {}

      // Profile role should be automatically set to 'trainer'
      expect(UserProfileService.currentProfile.role, 'trainer');
    });

    test('AuthService.signUp retains client role for non-invited emails', () async {
      const memberEmail = 'regular.member@example.com';

      try {
        await AuthService.signUp(
          email: memberEmail,
          password: 'Password123',
          fullName: 'Regular Member',
          role: 'client',
        );
      } catch (_) {}

      expect(UserProfileService.currentProfile.role, 'client');
    });
  });

  group('Category 10: Multi-Gym Kochi Locations (Vyttila & M.G. Road) & Branch Filtering', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AdminService.resetForTest();
      await CoachStudioService.initialize();
      await UserProfileService.resetToDefault(isTrainer: false);
    });

    test('GymBranches definitions and helper normalization', () {
      expect(GymBranches.all.length, 2);
      expect(GymBranches.all.contains(GymBranches.vyttila), isTrue);
      expect(GymBranches.all.contains(GymBranches.mgRoad), isTrue);

      expect(GymBranches.shortName(GymBranches.vyttila), 'Vyttila');
      expect(GymBranches.shortName(GymBranches.mgRoad), 'M.G. Road');
      expect(GymBranches.shortName('Kochi MG Road'), 'M.G. Road');

      expect(GymBranches.normalize('Unit 45 M.G. Road Kochi'), GymBranches.mgRoad);
      expect(GymBranches.normalize('Vyttila center'), GymBranches.vyttila);
    });

    test('UserProfile holds gym branch and updates accurately', () async {
      expect(UserProfileService.currentProfile.gymBranch, GymBranches.vyttila);

      await UserProfileService.updateProfile(
        fullName: 'Anagh Sanil',
        phone: '+91 98765 43210',
        address: 'MG Road, Kochi',
        gymBranch: GymBranches.mgRoad,
      );

      expect(UserProfileService.currentProfile.gymBranch, GymBranches.mgRoad);
    });

    test('Admin Members list can be filtered by Kochi gym branch', () {
      final allMembers = AdminService.membersNotifier.value;
      expect(allMembers.isNotEmpty, isTrue);

      final vyttilaMembers = allMembers
          .where((m) => GymBranches.shortName(m.gymBranch) == 'Vyttila')
          .toList();
      final mgRoadMembers = allMembers
          .where((m) => GymBranches.shortName(m.gymBranch) == 'M.G. Road')
          .toList();

      expect(vyttilaMembers.isNotEmpty, isTrue);
      expect(mgRoadMembers.isNotEmpty, isTrue);
      expect(vyttilaMembers.length + mgRoadMembers.length, allMembers.length);

      // Verify specific seeded assignments
      expect(vyttilaMembers.any((m) => m.name == 'Anagh Sanil'), isTrue);
      expect(mgRoadMembers.any((m) => m.name == 'Dev Menon'), isTrue);
      expect(mgRoadMembers.any((m) => m.name == 'Meera Das'), isTrue);
    });

    test('Admin Staff list contains trainers from both Vyttila and M.G. Road', () {
      final staff = AdminService.staffNotifier.value;
      final georgia = staff.firstWhere((s) => s.name == 'Georgia Miller');
      final alex = staff.firstWhere((s) => s.name == 'Alex Rivera');

      expect(georgia.gymBranch, GymBranches.vyttila);
      expect(alex.gymBranch, GymBranches.mgRoad);
    });

    test('CoachStudio members carry gym branch assignment', () {
      final members = CoachStudioService.membersNotifier.value;
      expect(members.isNotEmpty, isTrue);

      final anagh = members.firstWhere((m) => m.name == 'Anagh Sanil');
      final arjun = members.firstWhere((m) => m.name == 'Arjun Menon');

      expect(anagh.gymBranch, contains('Vyttila'));
      expect(arjun.gymBranch, contains('M.G. Road'));
    });
  });

  group('Category 11: Client Membership Payment Auto-Finance Sync & Timestamps', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AdminService.resetForTest();
      await UserProfileService.resetToDefault(isTrainer: false);
      MembershipService.currentTierNotifier.value = 'basic';
      MembershipService.currentBillingPeriodNotifier.value = 'monthly';
      MembershipService.renewalDateNotifier.value = DateTime.now().add(const Duration(days: 15));
    });

    test('AdminTransaction model serializes timestamp and exposes displayTimestamp', () {
      const tx = AdminTransaction(
        id: 'tx_test_1',
        invoiceNumber: 'U45-99999',
        memberName: 'Anagh Sanil',
        source: 'Membership',
        description: 'Pro (Monthly) membership plan change',
        date: '28 Nov 2026',
        timestamp: '28 Nov 2026, 04:30 PM',
        status: 'Received',
        amount: 999,
      );

      expect(tx.displayTimestamp, '28 Nov 2026, 04:30 PM');
      final json = tx.toJson();
      expect(json['timestamp'], '28 Nov 2026, 04:30 PM');

      final fromJson = AdminTransaction.fromJson(json);
      expect(fromJson.timestamp, '28 Nov 2026, 04:30 PM');
      expect(fromJson.displayTimestamp, '28 Nov 2026, 04:30 PM');
    });

    test('PaymentService.completeTestCheckout automatically records payment in Admin finances with timestamp', () async {
      final initialTxCount = AdminService.transactionsNotifier.value.length;
      final initialRevenue = AdminService.todayCollectedAmount;

      // Client upgrades/changes plan to Pro monthly (₹999)
      final result = await PaymentService.completeTestCheckout(
        targetTier: 'pro',
        billingPeriod: 'monthly',
      );

      expect(result.isSuccess, isTrue);
      expect(result.amountInRupees, 999);
      expect(MembershipService.currentTier, 'pro');

      // Verify transaction automatically appeared in Admin finances
      final txs = AdminService.transactionsNotifier.value;
      expect(txs.length, initialTxCount + 1);

      final latestTx = txs.first;
      expect(latestTx.memberName, contains('Anagh'));
      expect(latestTx.source, 'Membership');
      expect(latestTx.amount, 999);
      expect(latestTx.status, 'Received');
      expect(latestTx.description, contains('Pro'));
      expect(latestTx.description, contains('membership plan change'));
      expect(latestTx.timestamp, isNotNull);
      expect(latestTx.displayTimestamp, contains(':'));
      expect(latestTx.invoiceNumber, startsWith('U45-'));

      // Verify Admin revenue metrics updated
      expect(AdminService.todayCollectedAmount, initialRevenue + 999);
      expect(AdminService.revenueBySource['Membership'], greaterThanOrEqualTo(999));

      // Verify Admin member directory updated
      final member = AdminService.membersNotifier.value.firstWhere((m) => m.name == 'Anagh Sanil');
      expect(member.plan, contains('Pro'));
      expect(member.status, 'Active');
    });

    test('Extending active membership plan pushes renewal forward and logs extension transaction in finances', () async {
      // Start with active Pro membership expiring in 20 days
      MembershipService.currentTierNotifier.value = 'pro';
      MembershipService.currentBillingPeriodNotifier.value = 'monthly';
      final existingExpiry = DateTime.now().add(const Duration(days: 20));
      MembershipService.renewalDateNotifier.value = existingExpiry;

      final initialTxCount = AdminService.transactionsNotifier.value.length;

      // Client pays to extend their Pro plan by 1 month (30 days)
      final result = await PaymentService.completeTestCheckout(
        targetTier: 'pro',
        billingPeriod: 'monthly',
      );

      expect(result.isSuccess, isTrue);
      expect(result.amountInRupees, 999);

      // Verify renewal date was pushed forward by ~30 days from previous renewal date (50 days total)
      final newExpiry = MembershipService.renewalDateNotifier.value;
      final totalDays = newExpiry.difference(DateTime.now()).inDays;
      expect(totalDays, greaterThanOrEqualTo(49));

      // Verify extension transaction in Admin finances
      final latestTx = AdminService.transactionsNotifier.value.first;
      expect(latestTx.description, contains('extension'));
      expect(latestTx.amount, 999);
      expect(latestTx.timestamp, isNotNull);
      expect(AdminService.transactionsNotifier.value.length, initialTxCount + 1);

      // Verify Member record in Admin directory shows extended expiry date
      final member = AdminService.membersNotifier.value.firstWhere((m) => m.name == 'Anagh Sanil');
      expect(member.plan, contains('Pro'));
      expect(member.status, 'Active');
    });
  });

  group('Category 13: Booking Upcoming Date Filter & Admin Sub-Page Alignment', () {
    test('BookingService.filterUpcoming excludes past dates and keeps today and future sorted', () {
      final now = DateTime(2026, 11, 29, 10, 30);
      final bookings = [
        BookingModel(
          id: 'past-nov-28',
          userId: 'u1',
          bookingType: 'pt',
          title: 'Yesterday PT',
          instructor: 'Georgia',
          bookingDate: DateTime(2026, 11, 28, 18, 0),
          timeSlot: '06:00 PM',
          status: 'confirmed',
        ),
        BookingModel(
          id: 'future-dec-02',
          userId: 'u1',
          bookingType: 'class',
          title: 'Future Mobility',
          instructor: 'Maya Nair',
          bookingDate: DateTime(2026, 12, 2, 9, 0),
          timeSlot: '09:00 AM',
          status: 'confirmed',
        ),
        BookingModel(
          id: 'today-nov-29-morning',
          userId: 'u1',
          bookingType: 'pt',
          title: 'Today PT Earlier',
          instructor: 'Georgia',
          bookingDate: DateTime(2026, 11, 29, 7, 0),
          timeSlot: '07:00 AM',
          status: 'confirmed',
        ),
        BookingModel(
          id: 'today-cancelled',
          userId: 'u1',
          bookingType: 'class',
          title: 'Cancelled Class',
          instructor: 'Georgia',
          bookingDate: DateTime(2026, 11, 30, 8, 0),
          timeSlot: '08:00 AM',
          status: 'cancelled',
        ),
      ];

      final upcoming = BookingService.filterUpcoming(bookings, now: now);
      expect(upcoming.map((b) => b.id).toList(), [
        'today-nov-29-morning',
        'future-dec-02',
      ]);
      expect(BookingService.isTodayOrFuture(DateTime(2026, 11, 28, 23, 59), now), isFalse);
      expect(BookingService.isTodayOrFuture(DateTime(2026, 11, 29, 0, 0), now), isTrue);
    });

    testWidgets('AdminManageTab aligns Operations, Marketing, Class schedule, and Attendance near top', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AdminManageTab(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<double> measureAppBarTop(String menuLabel, String expectedHeader) async {
        await tester.ensureVisible(find.text(menuLabel));
        await tester.tap(find.text(menuLabel));
        await tester.pumpAndSettle();
        final backFinder = find.byIcon(Icons.chevron_left_rounded);
        expect(backFinder, findsOneWidget);
        expect(find.text(expectedHeader), findsWidgets);
        final top = tester.getTopLeft(backFinder).dy;
        await tester.tap(backFinder);
        await tester.pumpAndSettle();
        return top;
      }

      final staffTop = await measureAppBarTop('Staff directory', 'Staff directory');
      final opsTop = await measureAppBarTop('Operations', 'Operations');
      final mktTop = await measureAppBarTop('Marketing', 'Marketing');
      final classesTop = await measureAppBarTop('Classes & group sessions', 'Class schedule');
      final attendanceTop = await measureAppBarTop('Check-in log', 'Attendance');

      expect((opsTop - staffTop).abs(), lessThanOrEqualTo(4.0));
      expect((mktTop - staffTop).abs(), lessThanOrEqualTo(4.0));
      expect((classesTop - staffTop).abs(), lessThanOrEqualTo(4.0));
      expect((attendanceTop - staffTop).abs(), lessThanOrEqualTo(4.0));
    });

    testWidgets('TrainerDetailsScreen and CommunityScreen render without layout errors', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TrainerDetailsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Trainers & Classes'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: CommunityScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Gym Community'), findsOneWidget);
    });
  });

  group('Category 14: Post Session Client/Group Selector, Coach Overview Sync & Admin Today Filter', () {
    testWidgets('CoachPostSessionDialog shows Client or Group session dropdown instead of Assign Trainer', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CoachPostSessionDialog(trainerName: 'Georgia Miller'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ASSIGN TRAINER'), findsNothing);
      expect(find.text('CLIENT OR GROUP SESSION'), findsOneWidget);
      expect(find.text('Group session'), findsOneWidget);
    });

    test('GymClassesService.postClass schedules 1-on-1 PT session when targetClientName is provided', () async {
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final item = GymClassItem(
        id: 'pt_test_client_1',
        title: 'Custom Squat Prep',
        instructor: 'Georgia Miller',
        category: 'PT',
        categoryTag: 'PT',
        time: '10:30 AM',
        durationMinutes: 45,
        intensity: 'Moderate',
        caloriesBurn: '350 kcal',
        description: '1-on-1 PT session',
        availableSlots: const ['10:30 AM'],
        imageTag: 'pt',
        maxCapacity: 1,
        scheduledDate: todayStr,
      );

      await GymClassesService.postClass(item, targetClientName: 'Anagh Sanil');

      final added = CoachStudioService.sessionsNotifier.value
          .where((s) => s.id == 'pt_pt_test_client_1')
          .toList();
      expect(added.length, 1);
      expect(added.first.type, '1-on-1 PT');
      expect(added.first.clientName, 'Anagh Sanil');
    });

    testWidgets('AdminHomeTab Today at the gym excludes tomorrow sessions', (tester) async {
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final tomorrow = now.add(const Duration(days: 1));
      final tomorrowStr = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';

      final original = List<CoachSession>.from(CoachStudioService.sessionsNotifier.value);
      addTearDown(() => CoachStudioService.sessionsNotifier.value = original);

      CoachStudioService.sessionsNotifier.value = [
        CoachSession(
          id: 'today_only_test',
          time: '09:00',
          memberIndex: 0,
          type: '1-on-1 PT',
          duration: '50 min',
          status: 'Scheduled',
          date: todayStr,
          clientName: 'Anagh Sanil',
          title: 'Today Strength Session',
        ),
        CoachSession(
          id: 'tomorrow_excluded_test',
          time: '18:00',
          memberIndex: 1,
          type: 'Group class',
          duration: '45 min',
          status: 'Scheduled',
          date: tomorrowStr,
          clientName: 'Group',
          title: 'Tomorrow Should Hide',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdminHomeTab(onNavigate: (tab, {String? memberFilter, String? manageSection}) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Today at the gym'), findsOneWidget);
      expect(find.text('Today Strength Session'), findsOneWidget);
      expect(find.text('Tomorrow Should Hide'), findsNothing);
    });

    testWidgets('CoachStudioScreen Home My members count matches branch-filtered members (3 for Vyttila)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CoachStudioScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final vyttilaCount = CoachStudioService.membersNotifier.value
          .where((m) => GymBranches.shortName(m.gymBranch) == 'Vyttila')
          .length;
      expect(vyttilaCount, 3);
      expect(find.text('MY MEMBERS'), findsOneWidget);
      expect(find.text('$vyttilaCount'), findsWidgets);
    });
  });

  group('Category 15: Plan Sync + Icon, Posted Session Live Detail, Admin Post Author & Chat Sync', () {
    test('Switching membership to basic syncs AdminService and CoachStudioService member plans', () async {
      await PaymentService.completeTestCheckout(
        targetTier: 'basic',
        billingPeriod: 'monthly',
      );

      final adminAnagh = AdminService.membersNotifier.value.firstWhere(
        (m) => m.name.toLowerCase().contains('anagh'),
      );
      expect(adminAnagh.plan, 'Basic Member (Monthly)');

      final coachAnagh = CoachStudioService.membersNotifier.value.firstWhere(
        (m) => m.id == 0,
      );
      expect(coachAnagh.subscriptionTier, 'Basic Gym Access');
    });

    testWidgets('CoachSessionDialog shows live booked count, calorie and workout type for posted session', (tester) async {
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final postedClass = GymClassItem(
        id: 'posted_hiit_99',
        title: 'Afternoon Metabolic Burn',
        instructor: 'Georgia Miller',
        category: 'Class',
        categoryTag: 'HIIT',
        time: '04:00 PM',
        durationMinutes: 45,
        intensity: 'High',
        caloriesBurn: '520–680 kcal',
        description: 'Fast-paced intervals with kettlebells and sleds.',
        availableSlots: const ['04:00 PM'],
        imageTag: 'hiit',
        maxCapacity: 12,
        bookedCount: 4,
        scheduledDate: todayStr,
      );
      GymClassesService.classesNotifier.value = [
        postedClass,
        ...GymClassesService.classesNotifier.value,
      ];

      final session = CoachSession(
        id: 'class_posted_hiit_99',
        time: '04:00 PM',
        memberIndex: 2,
        type: 'Group class',
        duration: '45 min',
        status: 'Scheduled',
        date: todayStr,
        clientName: 'Group Class (Afternoon Metabolic Burn)',
        title: 'Afternoon Metabolic Burn',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoachSessionDialog(
              sessionIndex: 0,
              session: session,
              clientName: 'Group Class (Afternoon Metabolic Burn)',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Afternoon Metabolic Burn'), findsOneWidget);
      expect(find.text('4 / 12 members booked'), findsOneWidget);
      expect(find.text('HIIT · High'), findsOneWidget);
      expect(find.text('520–680 kcal'), findsOneWidget);
      expect(find.text('Fast-paced intervals with kettlebells and sleds.'), findsOneWidget);
      // Should NOT show dummy fallback template plan title
      expect(find.text('Endurance circuit'), findsNothing);
    });

    test('CommunityService.createPost uses Unit 45 Admin when admin profile has custom name', () async {
      final prev = UserProfileService.currentProfile;
      addTearDown(() => UserProfileService.profileNotifier.value = prev);

      UserProfileService.profileNotifier.value = prev.copyWith(
        fullName: 'dr doom',
        email: 'admin@unit45gym.com',
        role: 'admin',
      );

      await CommunityService.createPost(content: 'Club notice test');
      final latest = CommunityService.postsNotifier.value.first;
      expect(latest.authorName, 'Unit 45 Admin');
      expect(latest.authorBadge, 'Club Owner · Admin');
      expect(latest.authorName.toLowerCase(), isNot(contains('coach')));
    });

    test('TrainerChatService exports, imports and persists arbitrary client conversations', () async {
      await TrainerChatService.initialize();
      await TrainerChatService.sendMessage(
        trainerId: 'trainer-georgia_meera_nair',
        text: 'Ready for mobility session today!',
        sender: 'user',
        senderName: 'Meera Nair',
      );

      final exported = TrainerChatService.exportStateMap();
      expect(exported['conversations'], isA<Map>());
      final msgs = TrainerChatService.getMessages('trainer-georgia_meera_nair');
      expect(msgs.any((m) => m.text == 'Ready for mobility session today!'), isTrue);
    });

    test('Deleting all upcoming workouts from trainer clears customPlan & assignedProgramId', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await CoachStudioService.initialize();
      final m0 = CoachStudioService.membersNotifier.value.firstWhere((m) => m.id == 0);
      final count = m0.upcomingWorkouts.length;
      for (int i = 0; i < count; i++) {
        await CoachStudioService.deleteUpcomingWorkout(memberId: 0, workoutIndex: 0);
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final updated = CoachStudioService.membersNotifier.value.firstWhere((m) => m.id == 0);
      expect(updated.upcomingWorkouts, isEmpty);
      expect(updated.customPlan, isNull);
      expect(updated.assignedProgramId, isNull);
    });

    testWidgets('GoalPhysiqueSection displays and syncs trainer goal edits for primary client', (tester) async {
      await CoachStudioService.initialize();
      final m0 = CoachStudioService.membersNotifier.value.firstWhere((m) => m.id == 0);
      await InbodyService.updateMemberPhysiqueGoals(
        member: m0,
        targetWeight: 71.5,
        targetBodyFat: 14.0,
        targetMuscle: 40.0,
        targetWeeks: 8,
      );
      expect(InbodyService.latestRecordNotifier.value.targetWeight, 71.5);
      expect(InbodyService.latestRecordNotifier.value.targetBodyFat, 14.0);
      expect(InbodyService.latestRecordNotifier.value.targetWeeks, 8);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GoalPhysiqueSection(targetMember: m0),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('GOAL PHYSIQUE'), findsOneWidget);
      expect(find.text('71.5KG'), findsOneWidget);
      expect(find.text('8 WEEK'), findsOneWidget);
    });

    test('Completing a session in CoachStudioService marks client booking as completed', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await CoachStudioService.initialize();
      await BookingService.initialize();
      final today = DateTime.now();
      final booking = BookingModel(
        id: 'bk_sync_complete_1',
        userId: 'client_me',
        bookingType: 'pt',
        title: '1-on-1 PT with Georgia',
        instructor: 'Georgia Miller',
        bookingDate: today,
        timeSlot: '10:00',
        durationMinutes: 60,
        status: 'confirmed',
      );
      await BookingService.createBooking(booking);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      var sIdx = CoachStudioService.sessionsNotifier.value
          .indexWhere((s) => s.id == 'bk_sync_complete_1');
      expect(sIdx, isNot(-1));

      // Scheduled -> In progress -> Completed
      await CoachStudioService.advanceSession(sIdx);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      sIdx = CoachStudioService.sessionsNotifier.value
          .indexWhere((s) => s.id == 'bk_sync_complete_1');
      expect(sIdx, isNot(-1));
      await CoachStudioService.advanceSession(sIdx);
      await Future<void>.delayed(const Duration(milliseconds: 120));

      final updatedBooking = BookingService.myBookingsNotifier.value
          .firstWhere((b) => b.id == 'bk_sync_complete_1');
      expect(updatedBooking.isCompleted, isTrue);
      expect(
        BookingService.filterMyBookings(BookingService.myBookingsNotifier.value)
            .any((b) => b.id == 'bk_sync_complete_1'),
        isTrue,
      );
    });

    testWidgets('Admin CoachPostSessionDialog shows Group session, Assign Trainer, and Coach Studio header', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CoachPostSessionDialog(isAdminMode: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Group session'), findsOneWidget);
      expect(find.text('ASSIGN TRAINER'), findsOneWidget);
      expect(find.textContaining('COACH STUDIO'), findsOneWidget);
      expect(find.text('CLIENT OR GROUP SESSION'), findsNothing);
    });

    test('Assigning new template plan appends to upcomingWorkouts as FIFO queue and preserves explicit weights', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await CoachStudioService.initialize();
      await CoachStudioService.addUpcomingWorkout(
        memberId: 0,
        name: 'Custom Squat',
        date: 'Today',
        sets: '4',
        reps: '8',
        weight: '85',
      );
      final beforeCount = CoachStudioService.membersNotifier.value
          .firstWhere((m) => m.id == 0)
          .upcomingWorkouts
          .length;

      await CoachStudioService.assignTemplatePlan(1, 0);
      final after = CoachStudioService.membersNotifier.value
          .firstWhere((m) => m.id == 0)
          .upcomingWorkouts;

      expect(after.length, greaterThan(beforeCount));
      final customSquat = after.firstWhere((w) => w.name == 'Custom Squat');
      expect(customSquat.weight, '85');
      // First item added remains ahead of newly appended template exercises
      final customIdx = after.indexWhere((w) => w.name == 'Custom Squat');
      final hipIdx = after.indexWhere((w) => w.name == 'Hip rotations');
      expect(customIdx, lessThan(hipIdx));
    });

    test('AdminService.publishAdminCommunityPost uses ProfileImageService.avatarNotifier as authorAvatar', () async {
      final prevAvatar = ProfileImageService.avatarNotifier.value;
      addTearDown(() => ProfileImageService.avatarNotifier.value = prevAvatar);

      const adminDp = 'https://example.com/custom-admin-dp.jpg';
      ProfileImageService.avatarNotifier.value = adminDp;

      await AdminService.publishAdminCommunityPost('Admin DP sync check');
      final post = CommunityService.postsNotifier.value.first;
      expect(post.authorName, 'Unit 45 Admin');
      expect(post.authorAvatar, adminDp);
    });

    test('CoachStudioService.setMemberCustomPlan updates edited weights/reps in upcomingWorkouts in-place', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await CoachStudioService.initialize();

      final editedPlan = CoachWorkoutPlan(
        title: 'Chest & Shoulders Hypertrophy',
        category: 'Chest',
        duration: '50 min',
        exercises: const [
          CoachExercise(name: 'Bench Press', target: '3 × 6', cue: 'Controlled', weight: '7.5'),
          CoachExercise(name: 'Incline Dumbbell Press', target: '3 × 8', cue: 'Incline', weight: '10'),
        ],
      );

      await CoachStudioService.setMemberCustomPlan(0, editedPlan);
      final updated = CoachStudioService.membersNotifier.value
          .firstWhere((m) => m.id == 0)
          .upcomingWorkouts;

      final bench = updated.firstWhere((w) => w.name == 'Bench Press');
      final incline = updated.firstWhere((w) => w.name == 'Incline Dumbbell Press');
      expect(bench.weight, '7.5');
      expect(bench.reps, '6');
      expect(incline.weight, '10');
      expect(incline.reps, '8');
    });

    test('Booking a trainer-posted group session does not create duplicate CoachSession', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await CoachStudioService.initialize();
      await BookingService.initialize();
      await GymClassesService.initialize();

      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final posted = GymClassItem(
        id: 'dedup_grp_1',
        title: 'Evening Mobility Flow',
        instructor: 'Georgia Miller',
        category: 'Class',
        categoryTag: 'Yoga',
        time: '06:00 PM',
        durationMinutes: 45,
        intensity: 'Moderate',
        caloriesBurn: '250 kcal',
        description: 'Mobility flow.',
        availableSlots: const ['06:00 PM'],
        imageTag: 'yoga',
        maxCapacity: 12,
        scheduledDate: todayStr,
      );
      await GymClassesService.postClass(posted);

      await BookingService.createBooking(BookingModel(
        id: 'bk_client_dedup_1',
        userId: 'client_me',
        bookingType: 'class',
        title: 'Evening Mobility Flow',
        instructor: 'Georgia Miller',
        bookingDate: today,
        timeSlot: '06:00 PM',
        durationMinutes: 45,
        status: 'confirmed',
      ));

      final matching = CoachStudioService.sessionsNotifier.value
          .where((s) => s.title == 'Evening Mobility Flow' && s.date == todayStr && s.time == '06:00 PM')
          .toList();
      expect(matching.length, 1);
    });

    test('Posting a 1-on-1 PT session syncs to BookingService without duplicating CoachSession', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await CoachStudioService.initialize();
      await BookingService.initialize();
      await GymClassesService.initialize();

      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final ptItem = GymClassItem(
        id: 'pt_sync_client_1',
        title: 'Strength Assessment PT',
        instructor: 'Georgia Miller',
        category: 'PT',
        categoryTag: 'PT',
        time: '11:30 AM',
        durationMinutes: 60,
        intensity: 'High',
        caloriesBurn: '400 kcal',
        description: '1-on-1 PT.',
        availableSlots: const ['11:30 AM'],
        imageTag: 'pt',
        maxCapacity: 1,
        scheduledDate: todayStr,
      );
      await GymClassesService.postClass(ptItem, targetClientName: 'Anagh Sanil');

      expect(
        BookingService.myBookingsNotifier.value.any((b) => b.title == 'Strength Assessment PT' && b.isConfirmed),
        isTrue,
      );
      final sessions = CoachStudioService.sessionsNotifier.value
          .where((s) => s.title == 'Strength Assessment PT' && s.date == todayStr)
          .toList();
      expect(sessions.length, 1);
    });

    testWidgets('CoachPostSessionDialog hides MAX CAPACITY when a client is selected instead of Group session', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CoachPostSessionDialog(isAdminMode: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('MAX CAPACITY'), findsOneWidget);

      await tester.tap(find.text('Group session'));
      await tester.pumpAndSettle();
      final anaghOption = find.text('Anagh Sanil').last;
      await tester.tap(anaghOption);
      await tester.pumpAndSettle();

      expect(find.text('MAX CAPACITY'), findsNothing);
    });

    test('completeWorkoutFromClient removes logged exercise from upcomingWorkouts and marks today completed', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await CoachStudioService.initialize();

      await CoachStudioService.addUpcomingWorkout(
        memberId: 0,
        name: 'Single Log Press',
        date: 'Today',
        sets: '3',
        reps: '10',
        weight: '40',
      );
      expect(
        CoachStudioService.membersNotifier.value
            .firstWhere((m) => m.id == 0)
            .upcomingWorkouts
            .any((w) => w.name == 'Single Log Press'),
        isTrue,
      );

      await CoachStudioService.completeWorkoutFromClient(
        memberId: 0,
        workoutTitle: 'Single Log Press',
        calories: 150,
        durationMinutes: 15,
        exercisesCount: 1,
      );

      expect(
        CoachStudioService.membersNotifier.value
            .firstWhere((m) => m.id == 0)
            .upcomingWorkouts
            .any((w) => w.name == 'Single Log Press'),
        isFalse,
      );
      expect(CoachStudioService.isMemberWorkoutCompletedToday(0), isTrue);
    });
  });

  group('Unit 45 Anatomical Muscle Map & Targeting Logic', () {
    test('SVG paths include all 18 anatomical muscle groups', () {
      expect(MuscleMapSvgPaths.svgGroups.length, 18);
      expect(MuscleMapSvgPaths.labels.length, 18);
      for (final id in [
        ...MuscleMapSvgPaths.frontIds,
        ...MuscleMapSvgPaths.backIds,
      ]) {
        expect(MuscleMapSvgPaths.svgGroups.containsKey(id), isTrue);
      }
      final svg = MuscleMapSvgPaths.buildOverlaySvg({'chest': '#EF4444'});
      expect(svg.contains('viewBox="0 0 936 855"'), isTrue);
      expect(svg.contains('#EF4444'), isTrue);
    });

    test('Weekly mode colors muscles across 0/1/2/3+ workouts and respects includeSecondary', () {
      final nowIso = DateTime.now().toIso8601String();
      final logs = [
        {'title': 'Chest & Shoulders Hypertrophy', 'created_at': nowIso},
        {'title': 'Bench Press', 'created_at': nowIso},
        {'title': 'Bench Press', 'created_at': nowIso},
      ];

      final reportWithSecondary = TrainingFrequencyService.generateReport(
        logs,
        mode: MuscleReportMode.weekly,
        includeSecondary: true,
      );

      // Chest targeted in all 3 workouts -> tier 3 (#EF4444)
      expect(reportWithSecondary.granularMuscles['chest']?.tier, 3);
      expect(reportWithSecondary.granularMuscles['chest']?.hexColor, '#EF4444');
      // Triceps hit as secondary in all 3 workouts -> tier 3 when includeSecondary=true
      expect(reportWithSecondary.granularMuscles['triceps']?.tier, 3);
      // Calves untargeted -> tier 0 (#D9D9DD)
      expect(reportWithSecondary.granularMuscles['calves']?.tier, 0);
      expect(reportWithSecondary.granularMuscles['calves']?.hexColor, '#D9D9DD');

      final reportPrimaryOnly = TrainingFrequencyService.generateReport(
        logs,
        mode: MuscleReportMode.weekly,
        includeSecondary: false,
      );
      expect(reportPrimaryOnly.granularMuscles['chest']?.tier, 3);
      expect(reportPrimaryOnly.granularMuscles['triceps']?.tier, 0);
    });

    test('Single-workout mode assigns Untargeted/Light/Moderate/Intense tiers', () {
      final nowIso = DateTime.now().toIso8601String();
      final logs = [
        {
          'title': 'Push Day',
          'exercises': ['Bench Press', 'Incline Dumbbell Press', 'Chest Fly'],
          'created_at': nowIso,
        },
      ];

      final report = TrainingFrequencyService.generateReport(
        logs,
        mode: MuscleReportMode.workout,
        includeSecondary: true,
      );

      // Chest is primary in 3 exercises -> Intense (tier 3)
      expect(report.granularMuscles['chest']?.statusText, 'Intense');
      expect(report.granularMuscles['chest']?.hexColor, '#EF4444');
      // Front delts is primary in 1 (Incline) -> Moderate (tier 2)
      expect(report.granularMuscles['front-delts']?.statusText, 'Moderate');
      expect(report.granularMuscles['front-delts']?.hexColor, '#FB923C');
      // Triceps is secondary only -> Light (tier 1)
      expect(report.granularMuscles['triceps']?.statusText, 'Light');
      expect(report.granularMuscles['triceps']?.hexColor, '#FACC15');
      // Hamstrings untargeted -> Untargeted (tier 0)
      expect(report.granularMuscles['hamstrings']?.statusText, 'Untargeted');
      expect(report.granularMuscles['hamstrings']?.hexColor, '#D9D9DD');
    });

    testWidgets('DynamicMuscleDiagram renders anatomical SVG overlay cleanly',
        (tester) async {
      final report = TrainingFrequencyService.generateReport([
        {'title': 'Chest & Shoulders Hypertrophy', 'created_at': DateTime.now().toIso8601String()},
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DynamicMuscleDiagram(
              muscleSplits: report.muscleSplits,
              granularMuscles: report.granularMuscles,
              height: 240,
            ),
          ),
        ),
      );

      expect(find.byType(DynamicMuscleDiagram), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('Unit 45 InBody Machine Integration (QR, Sheet Text, USB CSV)', () {
    test('InbodyImportParser parses JSON QR, URL QR, and printed sheet text', () {
      final jsonScan = InbodyImportParser.parseQrOrText(
        '{"WT": 76.5, "PBF": 19.2, "SMM": 34.8, "TBW": 42.1, "VFL": 7}',
      );
      expect(jsonScan, isNotNull);
      expect(jsonScan!.weight, 76.5);
      expect(jsonScan.bodyFatPercent, 19.2);
      expect(jsonScan.muscleMass, 34.8);
      expect(jsonScan.waterContent, 42.1);
      expect(jsonScan.extraMetrics['visceral_fat'], 7.0);

      final textScan = InbodyImportParser.parseQrOrText(
        'Weight: 80.0 kg\nBody Fat %: 21.5\nSMM: 35.1 kg\nTotal Body Water: 44.0',
      );
      expect(textScan, isNotNull);
      expect(textScan!.weight, 80.0);
      expect(textScan.bodyFatPercent, 21.5);
      expect(textScan.muscleMass, 35.1);
      expect(textScan.waterContent, 44.0);
    });

    test('InbodyService.importCsvForGym routes matched and unmatched scans', () async {
      InbodyService.unmatchedScansNotifier.value = [];
      final firstMember = CoachStudioService.membersNotifier.value.first;

      final csv = [
        'ID,Name,Weight,PBF,SMM,TBW',
        '9990001111,${firstMember.name},75.4,18.5,35.2,43.0',
        '8887776665,Walkin Guest,82.0,25.0,31.0,40.5',
      ].join('\n');

      final res = await InbodyService.importCsvForGym(csv);
      expect(res.matched, 1);
      expect(res.unmatched, 1);
      expect(InbodyService.unmatchedScansNotifier.value.length, 1);

      final scanId =
          InbodyService.unmatchedScansNotifier.value.first['id'].toString();
      final assigned = await InbodyService.assignUnmatchedScan(scanId, firstMember);
      expect(assigned, isTrue);
      expect(InbodyService.unmatchedScansNotifier.value, isEmpty);
    });
  });

  group('Unit 45 Custom Routines & Empty Workout Session', () {
    test('CustomRoutineService creates, favorites, and deletes routines', () async {
      CustomRoutineService.customRoutinesNotifier.value = [];
      CustomRoutineService.favoriteProgramIdsNotifier.value = {};

      final ex = CustomRoutineService.allLibraryExercises.first;
      final routine = await CustomRoutineService.createRoutine(
        title: 'Push Day A',
        exercises: [ex],
      );

      expect(CustomRoutineService.customRoutinesNotifier.value.length, 1);
      expect(routine.title, 'Push Day A');

      await CustomRoutineService.toggleFavorite(routine.id);
      expect(CustomRoutineService.isFavorite(routine.id), isTrue);

      await CustomRoutineService.deleteRoutine(routine.id);
      expect(CustomRoutineService.customRoutinesNotifier.value, isEmpty);
    });

    test('WorkoutSessionViewModel supports empty quick-start and addExercise', () {
      final vm = WorkoutSessionViewModel(
        initialExercises: const <WorkoutExercise>[],
        title: 'Quick Workout',
      );
      expect(vm.exercises, isEmpty);
      expect(vm.workoutTitle, 'Quick Workout');

      final ex = CustomRoutineService.allLibraryExercises.first;
      vm.addExercise(ex);
      expect(vm.exercises.length, 1);
      vm.dispose();
    });

    test('WorkoutSessionViewModel tracks live volume, sets, rest timer, and e1RM', () {
      final ex = CustomRoutineService.allLibraryExercises.first;
      final vm = WorkoutSessionViewModel(
        initialExercises: [ex],
        title: 'Chest & Shoulders',
      );
      expect(vm.completedSetsCount, 0);
      expect(vm.totalVolumeKg, 0);

      vm.setExerciseRestSeconds(0, 90);
      vm.toggleSetDone(0, 0);

      expect(vm.completedSetsCount, 1);
      expect(vm.totalVolumeKg, greaterThan(0));
      expect(vm.restCountdownSeconds, 90);

      vm.skipRestTimer();
      expect(vm.restCountdownSeconds, 0);

      expect(WorkoutSessionViewModel.estimatedOneRepMax(60, 10), closeTo(80.0, 0.1));
      vm.dispose();
    });

    testWidgets('WorkoutSessionScreen renders Log View UI and switches to Focus Mode',
        (tester) async {
      final ex = CustomRoutineService.allLibraryExercises.first;
      await tester.pumpWidget(
        MaterialApp(
          home: WorkoutSessionScreen(
            exercises: [ex],
            workoutTitle: 'Chest & Shoulders',
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Log workout'), findsOneWidget);
      expect(find.text('Finish workout'), findsOneWidget);
      expect(find.text('Duration'), findsOneWidget);
      expect(find.text('Volume'), findsOneWidget);
      expect(find.byType(WorkoutLogExerciseCard), findsOneWidget);
      expect(find.text('+ Add set'), findsOneWidget);

      // Switch to Focus mode
      await tester.tap(find.text('Focus'));
      await tester.pump();
      expect(find.text('WORKOUT FLOW'), findsOneWidget);
    });

    test('WorkoutSessionViewModel calculates highest logged weight and reps across sets',
        () {
      final ex = CustomRoutineService.allLibraryExercises.first;
      final vm = WorkoutSessionViewModel(
        initialExercises: [ex],
        title: 'Push',
      );
      vm.updateSetValues(0, 0, weight: 50, reps: 8);
      vm.updateSetValues(0, 1, weight: 75, reps: 14);
      vm.updateSetValues(0, 2, weight: 65, reps: 10);
      vm.toggleSetDone(0, 0);
      vm.toggleSetDone(0, 1);

      final summaries = vm.buildLoggedExerciseSummaries();
      final s = summaries[ex.title]!;
      expect(s.weight, 75.0);
      expect(s.reps, 14);
      expect(s.sets, 2);
      vm.dispose();
    });

    testWidgets(
        'WorkoutExerciseCard reflects highest logged weight and reps and ExerciseDetailModal omits Edit',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ProgressiveOverloadService.clearAll();
      await ProgressiveOverloadService.recordCompletedSession(
        WorkoutLibraryService.romanianDeadlift.title,
        weight: 95,
        reps: 15,
        sets: 4,
      );
      await ProgressiveOverloadService.recordCompletedSession(
        WorkoutLibraryService.romanianDeadlift.title,
        weight: 80,
        reps: 10,
        sets: 3,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutExerciseCard(
              title: WorkoutLibraryService.romanianDeadlift.title,
              image: WorkoutLibraryService.romanianDeadlift.image,
              exercise: WorkoutLibraryService.romanianDeadlift,
              isCoachAssigned: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Highest logged (95 kg, 15 reps) reflects even for coach-assigned upcoming card
      expect(find.textContaining('95', findRichText: true), findsOneWidget);
      expect(find.textContaining('15/', findRichText: true), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 800,
              child: ExerciseDetailModal(
                exercise: WorkoutLibraryService.romanianDeadlift,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Overload'), findsOneWidget);
      await tester.ensureVisible(find.text('Overload'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Overload'));
      await tester.pumpAndSettle();
      expect(find.text('PROGRESSIVE OVERLOAD'), findsOneWidget);
    });

    testWidgets('WorkoutDetailsScreen matches reference workout overview UI',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WorkoutDetailsScreen(
            program: WorkoutLibraryService.defaultWorkout,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Workout flow'), findsOneWidget);
      expect(find.text('Add to plans'), findsOneWidget);
      expect(find.text('Start workout'), findsOneWidget);
      expect(find.text('Edit sets'), findsNothing);
    });

    testWidgets(
        'WorkoutSessionViewModel pre-fills last workout sets/reps/weights and keypad adjusts +/-2.5 and +/-1',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ProgressiveOverloadService.clearAll();
      final ex = WorkoutLibraryService.benchPress;

      // Record a 2-set custom session (different from default 3x10 @ 60kg)
      await ProgressiveOverloadService.recordCompletedSession(
        ex.title,
        weight: 85,
        reps: 8,
        sets: 2,
        setLogs: const [
          (weight: 80, reps: 8),
          (weight: 85, reps: 6),
        ],
      );

      final vm = WorkoutSessionViewModel(
        initialExercises: [ex],
        title: 'Push',
      );
      final logs = vm.getSetLogsForExercise(0);
      expect(logs.length, 2);
      expect(logs[0].weight, 80.0);
      expect(logs[0].reps, 8);
      expect(logs[1].weight, 85.0);
      expect(logs[1].reps, 6);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WorkoutLogExerciseCard(
                exerciseIndex: 0,
                exercise: ex,
                viewModel: vm,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Set 1 weight (80) -> opens keypad with -2.5 / +2.5 / . / ⌫
      await tester.tap(find.text('80'));
      await tester.pumpAndSettle();
      expect(find.text('+2.5'), findsOneWidget);
      expect(find.text('-2.5'), findsOneWidget);
      expect(find.text('.'), findsOneWidget);
      expect(find.text('⌫'), findsOneWidget);

      await tester.tap(find.text('+2.5'));
      await tester.pump();
      expect(vm.getSetLogsForExercise(0)[0].weight, 82.5);
      await tester.tap(find.text('Done').last);
      await tester.pumpAndSettle();

      // Tap Set 1 reps (8) -> opens keypad with -1 / +1
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('-1'), findsOneWidget);
      await tester.tap(find.text('+1'));
      await tester.pump();
      expect(vm.getSetLogsForExercise(0)[0].reps, 9);
      vm.dispose();
    });
  });

  group('Unit 45 Member Onboarding Flow', () {
    test('OnboardingService saves and completes onboarding profile', () async {
      const draft = OnboardingProfile(
        goal: 'Build muscle',
        level: 'Intermediate',
        weekDays: ['Mon', 'Wed', 'Fri'],
        trainingStyle: 'Self-directed',
        branch: 'Vyttila',
      );
      await OnboardingService.completeOnboarding(draft);
      expect(OnboardingService.profileNotifier.value.completed, isTrue);
      expect(OnboardingService.profileNotifier.value.goal, 'Build muscle');
      expect(OnboardingService.profileNotifier.value.branch, 'Vyttila');
    });

    testWidgets('MemberOnboardingScreen renders Unit45 header and steps',
        (tester) async {
      OnboardingService.profileNotifier.value = const OnboardingProfile();
      await tester.pumpWidget(
        const MaterialApp(home: MemberOnboardingScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Find your focus'), findsOneWidget);
      expect(find.text('Member studio'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.text('Training experience'), findsNothing);

      await tester.tap(find.text('Build muscle'));
      await tester.pumpAndSettle();
      expect(find.text('Training experience'), findsOneWidget);

      await tester.tap(find.text('Intermediate'));
      await tester.pump();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Shape your week'), findsOneWidget);
    });
  });

  group('Unit 45 Multi-User Cache Isolation', () {
    test('UserScope isolates CustomRoutineService and OnboardingService per user',
        () async {
      UserScope.overrideUserIdForTest = 'user_a';
      await CustomRoutineService.reloadForCurrentUser();
      await OnboardingService.reloadForCurrentUser();

      final ex = CustomRoutineService.allLibraryExercises.first;
      await CustomRoutineService.createRoutine(
        title: 'User A Push',
        exercises: [ex],
      );
      await OnboardingService.completeOnboarding(
        const OnboardingProfile(goal: 'Build muscle', branch: 'Vyttila'),
      );

      // Switch to User B on the same device
      UserScope.overrideUserIdForTest = 'user_b';
      await CustomRoutineService.reloadForCurrentUser();
      await OnboardingService.reloadForCurrentUser();

      expect(CustomRoutineService.customRoutinesNotifier.value, isEmpty);
      expect(OnboardingService.profileNotifier.value.completed, isFalse);

      // Switch back to User A -> data is preserved
      UserScope.overrideUserIdForTest = 'user_a';
      await CustomRoutineService.reloadForCurrentUser();
      await OnboardingService.reloadForCurrentUser();

      expect(CustomRoutineService.customRoutinesNotifier.value.length, 1);
      expect(OnboardingService.profileNotifier.value.completed, isTrue);

      UserScope.overrideUserIdForTest = null;
    });
  });

  group('Unit 45 Barcode Cache & Custom Fallback', () {
    test('OpenFoodFactsService caches custom barcode food for instant lookup',
        () async {
      SharedPreferences.setMockInitialValues({});
      const barcode = '8901234567890';
      const customBar = FoodModel(
        id: barcode,
        name: 'Unit 45 Protein Bar',
        servingSize: 60,
        servingUnit: 'g',
        calories: 220,
        carbs: 18,
        protein: 20,
        fat: 7,
      );

      await OpenFoodFactsService.saveCustomBarcodeFood(barcode, customBar);
      final fetched = await OpenFoodFactsService.fetchProductByBarcode(barcode);
      expect(fetched, isNotNull);
      expect(fetched!.name, 'Unit 45 Protein Bar');
      expect(fetched.calories, 220);
      expect(fetched.protein, 20);
    });
  });

  group('Unit 45 Pre-Signup InBody Auto-Fill', () {
    test('InbodyService.claimOrPullForPhone loads trial sample for 9876543210', () async {
      SharedPreferences.setMockInitialValues({});
      final record = await InbodyService.claimOrPullForPhone('9876543210');
      expect(record, isNotNull);
      expect(record!.weight, closeTo(58.4, 0.01));
      expect(record.bodyFatPercent, closeTo(22.8, 0.01));
      expect(record.muscleMass, closeTo(25.2, 0.01));
      expect(InbodyService.current.weight, closeTo(58.4, 0.01));
    });
  });

  group('Unit 45 Multi-User Coach Assignment & Clean New User', () {
    test('Unassigned new user Riya Thomas does not inherit default coach plans', () async {
      await UserProfileService.updateProfile(fullName: 'Riya Thomas');
      final resolved = CoachStudioService.resolveClientMember();
      expect(resolved, isNull);
    });

    test('Admin can pre-assign and change coach for a member', () async {
      SharedPreferences.setMockInitialValues({});
      await AdminService.preAssignCoachByContact(
        name: 'Riya Thomas',
        email: 'riya.thomas@unit45.com',
        phone: '9876500001',
        trainerName: 'Georgia Miller',
        branch: 'Vyttila',
      );
      var riya = AdminService.membersNotifier.value.firstWhere(
        (m) => m.name == 'Riya Thomas',
      );
      expect(riya.assignedTrainer, 'Georgia Miller');

      await AdminService.assignMemberTrainer(
        memberId: riya.id,
        trainerName: '',
      );
      riya = AdminService.membersNotifier.value.firstWhere(
        (m) => m.name == 'Riya Thomas',
      );
      expect(riya.assignedTrainer, '');

      await AdminService.assignMemberTrainer(
        memberId: riya.id,
        trainerName: 'Georgia Miller',
      );
      riya = AdminService.membersNotifier.value.firstWhere(
        (m) => m.name == 'Riya Thomas',
      );
      expect(riya.assignedTrainer, 'Georgia Miller');
    });
  });

  group('Unit 45 Super Admin Portal', () {
    test('SuperAdminService manages maintenance mode, banners, promos, and tickets', () async {
      await SuperAdminService.setMaintenanceMode(enabled: true);
      expect(SuperAdminService.maintenanceModeNotifier.value, isTrue);

      await SuperAdminService.createBanner(
        title: 'Summer Shred 20% Off',
        subtitle: 'Limited time PT offer',
        targetBranch: 'Vyttila',
      );
      expect(
        SuperAdminService.activeBannersForBranch('Vyttila').any((b) => b.title == 'Summer Shred 20% Off'),
        isTrue,
      );

      await SuperAdminService.submitSupportTicket(
        subject: 'InBody Sync',
        message: 'Scan not showing',
        userEmail: 'riya@unit45.com',
      );
      expect(SuperAdminService.ticketsNotifier.value.first.status, 'open');
      await SuperAdminService.resolveTicket(
        SuperAdminService.ticketsNotifier.value.first.id,
        'Synced!',
      );
      expect(SuperAdminService.ticketsNotifier.value.first.status, 'resolved');
    });
  });
}
