import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/nutrition/services/water_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:fitnessapp/features/workout/services/workout_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoachStudioService {
  static const String _prefKey = 'unit45_coach_studio_v2';

  static final List<CoachWorkoutPlan> templatePlans = [
    const CoachWorkoutPlan(
      title: 'Upper body strength',
      category: 'Strength',
      duration: '45 min',
      exercises: [
        CoachExercise(name: 'Dumbbell press', target: '3 × 10', cue: 'Controlled eccentric', weight: '22'),
        CoachExercise(name: 'Seated row', target: '3 × 12', cue: 'Squeeze shoulder blades', weight: '50'),
        CoachExercise(name: 'Lateral raise', target: '3 × 12', cue: 'Lead with elbows', weight: '10'),
      ],
    ),
    const CoachWorkoutPlan(
      title: 'Mobility foundations',
      category: 'Mobility',
      duration: '30 min',
      exercises: [
        CoachExercise(name: 'Hip rotations', target: '2 × 8', cue: 'Full range of motion', weight: 'Bodyweight'),
        CoachExercise(name: 'Thoracic rotations', target: '2 × 8', cue: 'Exhale into rotation', weight: 'Bodyweight'),
        CoachExercise(name: 'Supported squat', target: '3 × 8', cue: 'Chest upright', weight: 'Bodyweight'),
      ],
    ),
    const CoachWorkoutPlan(
      title: 'Endurance circuit',
      category: 'Conditioning',
      duration: '50 min',
      exercises: [
        CoachExercise(name: 'Bike', target: '6 minutes', cue: 'Maintain 85+ RPM', weight: 'Bodyweight'),
        CoachExercise(name: 'Step-ups', target: '3 × 12', cue: 'Drive through heels', weight: '12'),
        CoachExercise(name: 'Row', target: '5 minutes', cue: 'Strong leg drive', weight: 'Bodyweight'),
      ],
    ),
  ];

  static final List<CoachWorkoutCollection> collections = [
    const CoachWorkoutCollection(
      name: 'Chest & Shoulders Hypertrophy',
      group: 'Chest',
      imageUrl: 'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=600&q=80',
      exercises: [
        'Bench Press',
        'Incline Dumbbell Press',
        'Chest Fly',
        'Pec Deck Fly',
        'Lateral Raise',
      ],
    ),
    const CoachWorkoutCollection(
      name: 'Back & Biceps Power',
      group: 'Back',
      imageUrl: 'https://images.unsplash.com/photo-1605296867304-46d5465a13f1?auto=format&fit=crop&w=600&q=80',
      exercises: [
        'Seated Row',
        'Lat Pulldown',
        'Dumbbell Row',
        'Biceps Curl',
      ],
    ),
  ];

  static final ValueNotifier<List<CoachSession>> sessionsNotifier =
      ValueNotifier<List<CoachSession>>(_defaultSessions);

  static final ValueNotifier<List<CoachMember>> membersNotifier =
      ValueNotifier<List<CoachMember>>(_defaultMembers);

  static final ValueNotifier<Set<int>> completedMembersTodayNotifier =
      ValueNotifier<Set<int>>({});

  /// Live assigned coach name for the currently logged-in client (empty = unassigned).
  static final ValueNotifier<String> assignedCoachNotifier =
      ValueNotifier<String>('');

  static RealtimeChannel? _assignmentChannel;

  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Resolves the CoachMember record for the currently logged-in client.
  /// Never falls back to demo member id == 0 for real/named users with no assigned plan.
  static CoachMember? resolveClientMember() {
    final members = membersNotifier.value;
    if (members.isEmpty) return null;
    final profile = UserProfileService.currentProfile;
    if (!profile.isTrainer && !profile.isAdmin) {
      final targetName = profile.fullName.trim().toLowerCase();
      if (targetName.isNotEmpty) {
        final byName = members.where(
          (m) => m.name.trim().toLowerCase() == targetName,
        );
        if (byName.isNotEmpty) return byName.first;
        // Real authenticated user or named non-demo user must NOT inherit Anagh Sanil's default plan
        if (AuthService.isAuthenticated || targetName != 'anagh sanil') {
          return null;
        }
      } else if (AuthService.isAuthenticated) {
        return null;
      }
    }
    return members.firstWhere((m) => m.id == 0, orElse: () => members.first);
  }

  /// Syncs the logged-in member's assigned coach and workout plan from Supabase.
  static Future<void> syncForCurrentUser({User? user}) async {
    final client = _client;
    final currentUser = user ?? client?.auth.currentUser;
    if (client == null || currentUser == null) {
      assignedCoachNotifier.value = '';
      return;
    }

    try {
      final email = (currentUser.email ?? '').trim().toLowerCase();
      final byId = await client
          .from('coach_assignments')
          .select('*')
          .eq('member_id', currentUser.id)
          .eq('active', true)
          .order('updated_at', ascending: false)
          .limit(1);

      Map<String, dynamic>? assignmentRow =
          byId.isNotEmpty ? Map<String, dynamic>.from(byId.first) : null;

      if (assignmentRow == null && email.isNotEmpty) {
        final byEmail = await client
            .from('coach_assignments')
            .select('*')
            .ilike('member_email', email)
            .eq('active', true)
            .order('updated_at', ascending: false)
            .limit(1);
        if (byEmail.isNotEmpty) {
          assignmentRow = Map<String, dynamic>.from(byEmail.first);
          // Link pre-login assignment to this user's auth UUID
          if (assignmentRow['member_id'] == null) {
            await client
                .from('coach_assignments')
                .update({'member_id': currentUser.id})
                .eq('id', assignmentRow['id']);
          }
        }
      }

      var resolvedCoachName =
          assignmentRow?['coach_name']?.toString().trim() ?? '';

      if (resolvedCoachName.isEmpty) {
        try {
          final enrollmentByUid = await client
              .from('member_enrollments')
              .select('trainer_name')
              .eq('user_id', currentUser.id)
              .limit(1);
          if (enrollmentByUid.isNotEmpty) {
            resolvedCoachName =
                (enrollmentByUid.first['trainer_name']?.toString() ?? '').trim();
          } else if (email.isNotEmpty) {
            final enrollmentByEmail = await client
                .from('member_enrollments')
                .select('trainer_name')
                .ilike('email', email)
                .limit(1);
            if (enrollmentByEmail.isNotEmpty) {
              resolvedCoachName =
                  (enrollmentByEmail.first['trainer_name']?.toString() ?? '')
                      .trim();
            }
          }
        } catch (_) {}
      }

      assignedCoachNotifier.value = resolvedCoachName;

      // Sync member's coach-assigned workout plan from Supabase
      final planRows = await client
          .from('member_workout_plans')
          .select('*')
          .eq('member_id', currentUser.id)
          .limit(1);

      final fullName = (currentUser.userMetadata?['full_name']?.toString() ??
              UserProfileService.currentProfile.fullName)
          .trim();
      final list = List<CoachMember>.from(membersNotifier.value);
      final existingIdx = fullName.isNotEmpty
          ? list.indexWhere(
              (m) => m.name.trim().toLowerCase() == fullName.toLowerCase(),
            )
          : -1;

      if (planRows.isNotEmpty) {
        final row = Map<String, dynamic>.from(planRows.first);
        final customPlan = row['custom_plan'] is Map
            ? CoachWorkoutPlan.fromJson(
                Map<String, dynamic>.from(row['custom_plan'] as Map),
              )
            : null;
        final upcoming = (row['upcoming_workouts'] as List? ?? [])
            .map(
              (u) => CoachUpcomingWorkout.fromJson(
                Map<String, dynamic>.from(u as Map),
              ),
            )
            .toList();
        final assignedProgId = row['assigned_program_id']?.toString();
        final logged = (row['logged_workouts'] as List? ?? [])
            .map((l) => Map<String, dynamic>.from(l as Map))
            .toList();

        if (existingIdx != -1) {
          list[existingIdx] = list[existingIdx].copyWith(
            customPlan: customPlan,
            clearCustomPlan: customPlan == null,
            upcomingWorkouts: upcoming,
            assignedProgramId: assignedProgId,
            clearAssignedProgramId:
                assignedProgId == null || assignedProgId.isEmpty,
            loggedWorkouts: logged,
          );
          membersNotifier.value = list;
        } else if (fullName.isNotEmpty) {
          final nextId = list.isEmpty
              ? 100
              : list.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;
          final parts = fullName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
          final initials = parts.length >= 2
              ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
              : (parts.isNotEmpty ? parts.first[0].toUpperCase() : 'U');
          list.add(CoachMember(
            id: nextId,
            name: fullName,
            initials: initials,
            goal: 'Strength & Fitness',
            bodyFat: 0,
            muscleMass: 0,
            customPlan: customPlan,
            upcomingWorkouts: upcoming,
            assignedProgramId: assignedProgId,
            loggedWorkouts: logged,
          ));
          membersNotifier.value = list;
        }
      } else if (existingIdx != -1) {
        // Ensure no stale default plan leaks when member has no row in member_workout_plans
        list[existingIdx] = list[existingIdx].copyWith(
          clearCustomPlan: true,
          upcomingWorkouts: const [],
          clearAssignedProgramId: true,
        );
        membersNotifier.value = list;
      }

      _subscribeToAssignmentChanges(currentUser.id);
    } catch (e) {
      debugPrint('CoachStudioService.syncForCurrentUser notice: $e');
    }
  }

  /// Syncs the logged-in coach's real assigned clients from Supabase
  /// (`coach_assignments` + `member_enrollments`), replacing dummy default members.
  static Future<void> syncAssignedClientsForCoach({User? user}) async {
    final client = _client;
    final currentUser = user ?? client?.auth.currentUser;
    if (client == null || currentUser == null) return;

    try {
      String profileName = '';
      try {
        final pRows = await client
            .from('profiles')
            .select('full_name')
            .eq('id', currentUser.id)
            .limit(1);
        if (pRows.isNotEmpty) {
          profileName = (pRows.first['full_name']?.toString() ?? '').trim();
        }
      } catch (_) {}

      final coachName = profileName.isNotEmpty
          ? profileName
          : (currentUser.userMetadata?['full_name']?.toString() ??
                  UserProfileService.currentProfile.fullName)
              .trim();

      final byId = await client
          .from('coach_assignments')
          .select('*')
          .eq('coach_id', currentUser.id)
          .eq('active', true)
          .limit(200);

      List<dynamic> byName = const [];
      if (coachName.isNotEmpty) {
        try {
          byName = await client
              .from('coach_assignments')
              .select('*')
              .ilike('coach_name', coachName)
              .eq('active', true)
              .limit(200);
        } catch (_) {}
      }

      List<dynamic> enrollmentRows = const [];
      if (coachName.isNotEmpty) {
        try {
          enrollmentRows = await client
              .from('member_enrollments')
              .select('*')
              .ilike('trainer_name', coachName)
              .limit(200);
        } catch (_) {}
      }

      final existingByName = <String, CoachMember>{
        for (final m in membersNotifier.value) m.name.trim().toLowerCase(): m,
      };

      final seenNames = <String>{};
      final assigned = <CoachMember>[];
      int nextId = 100;

      void addClient(String rawName, {String? branch}) {
        final name = rawName.trim();
        if (name.isEmpty) return;
        final key = name.toLowerCase();
        if (!seenNames.add(key)) return;

        final prev = existingByName[key];
        if (prev != null) {
          assigned.add(prev);
          return;
        }
        final parts =
            name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
        final initials = parts.length >= 2
            ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
            : (parts.isNotEmpty ? parts.first[0].toUpperCase() : 'M');
        assigned.add(
          CoachMember(
            id: nextId++,
            name: name,
            initials: initials,
            goal: 'Strength & Fitness',
            bodyFat: 0,
            muscleMass: 0,
            upcomingWorkouts: const [],
            loggedWorkouts: const [],
          ),
        );
      }

      for (final raw in byId) {
        addClient(
          (raw['member_name']?.toString() ?? ''),
          branch: raw['branch']?.toString(),
        );
      }
      for (final raw in byName) {
        addClient(
          (raw['member_name']?.toString() ?? ''),
          branch: raw['branch']?.toString(),
        );
      }
      for (final raw in enrollmentRows) {
        addClient(
          (raw['member_name']?.toString() ?? ''),
          branch: raw['gym_branch']?.toString(),
        );
      }

      // Replace dummy list with real assigned clients for this coach
      membersNotifier.value = assigned;
    } catch (e) {
      debugPrint('CoachStudioService.syncAssignedClientsForCoach notice: $e');
    }
  }

  static void _subscribeToAssignmentChanges(String userId) {
    final client = _client;
    if (client == null) return;
    _assignmentChannel?.unsubscribe();
    _assignmentChannel = client
        .channel('member_coach_sync_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'coach_assignments',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'member_id',
            value: userId,
          ),
          callback: (_) => syncForCurrentUser(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'member_workout_plans',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'member_id',
            value: userId,
          ),
          callback: (_) => syncForCurrentUser(),
        )
        .subscribe();
  }

  static Future<void> clearForSignOut() async {
    assignedCoachNotifier.value = '';
    await _assignmentChannel?.unsubscribe();
    _assignmentChannel = null;
  }

  static bool isMemberWorkoutCompletedToday(int memberId) {
    return completedMembersTodayNotifier.value.contains(memberId);
  }

  static void clearMemberWorkoutCompletedToday(int memberId) {
    final set = Set<int>.from(completedMembersTodayNotifier.value);
    set.remove(memberId);
    completedMembersTodayNotifier.value = set;
    if (memberId == 0) {
      WorkoutService.isTodayWorkoutCompletedNotifier.value = false;
    }
    _persist();
  }

  static bool _initialized = false;
  static int _mutationEpoch = 0;

  static List<CoachSession> get _defaultSessions => [
        CoachSession(
          id: 's_0',
          time: '09:00',
          memberIndex: 0,
          type: '1-on-1 PT',
          duration: '50 min',
          status: 'Scheduled',
          date: _dateToday(),
          clientName: 'Anagh Sanil',
          title: 'Chest & Shoulders Hypertrophy',
          customPlan: const CoachWorkoutPlan(
            title: 'Chest & Shoulders Hypertrophy',
            category: 'Chest',
            duration: '50 min',
            exercises: [
              CoachExercise(name: 'Bench Press', target: '3 × 10', cue: 'Full stretch at bottom, drive up', weight: '60'),
              CoachExercise(name: 'Incline Dumbbell Press', target: '3 × 12', cue: '30 degree incline, flared elbows at 45', weight: '22'),
              CoachExercise(name: 'Chest Fly', target: '3 × 12', cue: 'Deep pec stretch, squeeze at top', weight: '14'),
              CoachExercise(name: 'Pec Deck Fly', target: '3 × 15', cue: 'Lock arms, feel chest contraction', weight: '45'),
              CoachExercise(name: 'Dumbbell Lateral Raise', target: '4 × 15', cue: 'Lead with elbows, strict control', weight: '10'),
            ],
          ),
        ),
        CoachSession(
          id: 's_1',
          time: '11:00',
          memberIndex: 1,
          type: '1-on-1 PT',
          duration: '30 min',
          status: 'Scheduled',
          date: _dateToday(),
          clientName: 'Meera Nair',
          title: 'Mobility foundations',
          customPlan: templatePlans[1],
        ),
        CoachSession(
          id: 's_2',
          time: '17:30',
          memberIndex: 2,
          type: 'Group class',
          duration: '50 min',
          status: 'Scheduled',
          date: _dateToday(),
          clientName: 'Group Class (8 booked)',
          title: 'Endurance circuit',
          customPlan: templatePlans[2],
        ),
      ];

  static List<CoachPayoutItem> get payoutHistory => const [
        CoachPayoutItem(
          month: 'October 2026',
          amount: 54200,
          status: 'Paid',
          referenceNumber: 'NEFT-U45-88219',
          date: '04 Nov 2026',
        ),
        CoachPayoutItem(
          month: 'September 2026',
          amount: 49800,
          status: 'Paid',
          referenceNumber: 'NEFT-U45-77102',
          date: '05 Oct 2026',
        ),
        CoachPayoutItem(
          month: 'August 2026',
          amount: 52000,
          status: 'Paid',
          referenceNumber: 'NEFT-U45-66190',
          date: '04 Sep 2026',
        ),
      ];

  static List<CoachMember> get _defaultMembers => [
        CoachMember(
          id: 0,
          name: 'Anagh Sanil',
          initials: 'AS',
          goal: 'Build strength',
          isPTClient: true,
          gymBranch: 'Unit 45 • Vyttila, Kochi',
          subscriptionTier: 'Elite 1-on-1 PT',
          trainingFocus: 'Strength & Hypertrophy',
          tags: const ['1-on-1 PT', 'Hypertrophy', 'Active'],
          assignedPlanIndex: 0,
          assignedProgramId: 'chest_shoulders_blast',
          customPlan: const CoachWorkoutPlan(
            title: 'Chest & Shoulders Hypertrophy',
            category: 'Chest',
            duration: '50 min',
            exercises: [
              CoachExercise(name: 'Bench Press', target: '3 × 10', cue: 'Full stretch at bottom, drive up', weight: '60'),
              CoachExercise(name: 'Incline Dumbbell Press', target: '3 × 12', cue: '30 degree incline, flared elbows at 45', weight: '22'),
              CoachExercise(name: 'Chest Fly', target: '3 × 12', cue: 'Deep pec stretch, squeeze at top', weight: '14'),
              CoachExercise(name: 'Pec Deck Fly', target: '3 × 15', cue: 'Lock arms, feel chest contraction', weight: '45'),
              CoachExercise(name: 'Dumbbell Lateral Raise', target: '4 × 15', cue: 'Lead with elbows, strict control', weight: '10'),
            ],
          ),
          assignedDietPlan: const CoachDietPlan(
            calories: 2450,
            protein: 175,
            carbs: 260,
            fat: 70,
            waterLiters: 3.5,
            notes: 'High carb pre-workout window; 5g creatine daily with meal 1.',
          ),
          bodyFat: 29,
          muscleMass: 36,
          note: 'Focus on bench stability and progressive overload.',
          upcomingWorkouts: [
            CoachUpcomingWorkout(
              name: 'Bench Press',
              date: _dateToday(),
              sets: '3',
              reps: '10',
              weight: '60',
            ),
            CoachUpcomingWorkout(
              name: 'Incline Dumbbell Press',
              date: _dateOffset(1),
              sets: '3',
              reps: '12',
              weight: '22',
            ),
            CoachUpcomingWorkout(
              name: 'Chest Fly',
              date: _dateOffset(2),
              sets: '3',
              reps: '12',
              weight: '14',
            ),
            CoachUpcomingWorkout(
              name: 'Pec Deck Fly',
              date: _dateOffset(3),
              sets: '3',
              reps: '15',
              weight: '45',
            ),
            CoachUpcomingWorkout(
              name: 'Dumbbell Lateral Raise',
              date: _dateOffset(4),
              sets: '4',
              reps: '15',
              weight: '10',
            ),
          ],
        ),
        CoachMember(
          id: 1,
          name: 'Meera Nair',
          initials: 'MN',
          goal: 'Improve mobility',
          isPTClient: true,
          gymBranch: 'Unit 45 • Vyttila, Kochi',
          subscriptionTier: 'Pro Coaching',
          trainingFocus: 'Mobility & Rehab',
          tags: const ['Pro Coaching', 'Mobility', 'Consistent'],
          assignedPlanIndex: 1,
          customPlan: templatePlans[1],
          assignedDietPlan: const CoachDietPlan(
            calories: 1850,
            protein: 140,
            carbs: 165,
            fat: 50,
            waterLiters: 3.0,
            notes: 'Moderate carb deficit; prioritize leafy greens and lean protein.',
          ),
          bodyFat: 24,
          muscleMass: 27,
          note: 'Prioritize hip openers and spinal mobility before compound sets.',
          upcomingWorkouts: [
            CoachUpcomingWorkout(
              name: 'Hip rotations',
              date: _dateToday(),
              sets: '2',
              reps: '8',
              weight: 'Bodyweight',
            ),
          ],
        ),
        CoachMember(
          id: 2,
          name: 'Arjun Menon',
          initials: 'AM',
          goal: 'Increase endurance',
          isPTClient: false,
          gymBranch: 'Unit 45 • M.G. Road, Kochi',
          subscriptionTier: 'Basic Gym Access',
          trainingFocus: 'Endurance & Cardio',
          tags: const ['Group Class', 'At-Risk'],
          assignedPlanIndex: 2,
          customPlan: templatePlans[2],
          assignedDietPlan: const CoachDietPlan(
            calories: 2100,
            protein: 150,
            carbs: 220,
            fat: 60,
            waterLiters: 3.0,
            notes: 'Electrolyte balance on conditioning days.',
          ),
          bodyFat: 21,
          muscleMass: 33,
          note: 'Pacing on intervals has improved. Target 85+ RPM.',
          upcomingWorkouts: [],
        ),
        CoachMember(
          id: 3,
          name: 'Rohan Varma',
          initials: 'RV',
          goal: 'Rapid fat loss',
          isPTClient: true,
          gymBranch: 'Unit 45 • M.G. Road, Kochi',
          subscriptionTier: 'Elite 1-on-1 PT',
          trainingFocus: 'Fat Loss & Shred',
          tags: const ['1-on-1 PT', 'Fat Loss', 'Active'],
          assignedPlanIndex: 0,
          customPlan: templatePlans[0],
          assignedDietPlan: const CoachDietPlan(
            calories: 1950,
            protein: 165,
            carbs: 170,
            fat: 55,
            waterLiters: 3.5,
            notes: 'Keep 500 kcal deficit on rest days.',
          ),
          bodyFat: 27,
          muscleMass: 34,
          note: 'High volume supersets with short rest.',
          upcomingWorkouts: [
            CoachUpcomingWorkout(
              name: 'Kettlebell Swing',
              date: _dateToday(),
              sets: '4',
              reps: '15',
              weight: '20',
            ),
          ],
        ),
        CoachMember(
          id: 4,
          name: 'Pooja Hegde',
          initials: 'PH',
          goal: 'Tone & conditioning',
          isPTClient: false,
          gymBranch: 'Unit 45 • Vyttila, Kochi',
          subscriptionTier: 'Pro Coaching',
          trainingFocus: 'Fat Loss & Shred',
          tags: const ['Pro Coaching', 'At-Risk'],
          assignedPlanIndex: 2,
          customPlan: templatePlans[2],
          assignedDietPlan: const CoachDietPlan(
            calories: 1700,
            protein: 130,
            carbs: 160,
            fat: 45,
            waterLiters: 2.8,
            notes: 'Hydration reminder at 2pm daily.',
          ),
          bodyFat: 23,
          muscleMass: 26,
          note: 'Has missed last 2 sessions. Check in via chat.',
          upcomingWorkouts: [],
        ),
        CoachMember(
          id: 5,
          name: 'Anagh Sanil',
          initials: 'AS',
          goal: 'Lean muscle gain',
          isPTClient: true,
          gymBranch: 'Unit 45 • MG Road, Kochi',
          subscriptionTier: 'Pro Coaching',
          trainingFocus: 'Hypertrophy & Strength',
          tags: const ['Pro Coaching', 'InBody380'],
          assignedPlanIndex: 0,
          customPlan: templatePlans[0],
          assignedDietPlan: const CoachDietPlan(
            calories: 2450,
            protein: 165,
            carbs: 265,
            fat: 72,
            waterLiters: 3.5,
            notes: 'InBody380 baseline: 72.4 kg · 33.2 kg SMM · 18.5% PBF · Score 79.',
          ),
          bodyFat: 19,
          muscleMass: 33,
          note: 'Phone: 6238920442 · Email: anaghsanil248@gmail.com',
          upcomingWorkouts: [],
        ),
      ];

  static String _dateToday() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static String _dateOffset(int days) {
    final d = DateTime.now().add(Duration(days: days));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  /// Intelligently resolves realistic target weight for an exercise name
  static String resolveDefaultWeightForExercise(
    String exerciseName, {
    String fallback = 'Bodyweight',
  }) {
    final lower = exerciseName.toLowerCase().trim();
    if (lower.isEmpty) return fallback;

    // Check WorkoutLibraryService master exercises first
    final match = WorkoutLibraryService.allExercises.cast<WorkoutExercise?>().firstWhere(
      (e) =>
          e!.title.toLowerCase() == lower ||
          lower.contains(e.title.toLowerCase()) ||
          e.title.toLowerCase().contains(lower),
      orElse: () => null,
    );
    if (match != null && match.recommendedWeight.isNotEmpty) {
      final w = match.recommendedWeight.split(' ').first.trim();
      if (w.isNotEmpty && w.toLowerCase() != 'bodyweight') {
        return w;
      }
    }

    // Pattern matching for gym exercises
    if (lower.contains('bench press') || lower.contains('barbell bench')) return '60';
    if (lower.contains('incline') && (lower.contains('dumbbell') || lower.contains('press'))) return '22';
    if (lower.contains('lateral raise') ||
        lower.contains('dumbell raise') ||
        lower.contains('dumbbell raise') ||
        lower.contains('side raise') ||
        lower.contains('deltoid')) {
      return '10';
    }
    if (lower.contains('pec deck') || lower.contains('pec fly') || lower.contains('peck deck')) return '45';
    if (lower.contains('chest fly') || lower.contains('dumbbell fly')) return '14';
    if (lower.contains('deadlift')) return '90';
    if (lower.contains('squat') && !lower.contains('supported') && !lower.contains('bodyweight')) return '80';
    if (lower.contains('lat pulldown') || lower.contains('pulldown')) return '55';
    if (lower.contains('seated row') || lower.contains('cable row') || lower.contains('dumbbell row')) return '50';
    if (lower.contains('barbell curl') || lower.contains('biceps curl') || lower.contains('curl')) return '15';
    if (lower.contains('tricep') || lower.contains('pushdown') || lower.contains('skull')) return '25';
    if (lower.contains('shoulder press') || lower.contains('overhead press') || lower.contains('military')) return '30';
    if (lower.contains('leg press')) return '120';
    if (lower.contains('leg curl') || lower.contains('leg extension')) return '40';
    if (lower.contains('step-up') || lower.contains('step up') || lower.contains('lunge')) return '12';

    return fallback;
  }

  /// Intelligently resolves realistic sets and reps for an exercise name
  static (String, String) resolveDefaultSetsRepsForExercise(
    String exerciseName, {
    String? explicitTarget,
  }) {
    if (explicitTarget != null && explicitTarget.isNotEmpty) {
      if (explicitTarget.contains('×')) {
        final parts = explicitTarget.split('×');
        final s = parts[0].replaceAll(RegExp(r'[^0-9]'), '').trim();
        final r = parts[1].replaceAll(RegExp(r'[^0-9]'), '').trim();
        if (s.isNotEmpty && r.isNotEmpty) return (s, r);
      } else if (explicitTarget.contains('·')) {
        final parts = explicitTarget.split('·');
        final s = parts[0].replaceAll(RegExp(r'[^0-9]'), '').trim();
        final r = parts[1].replaceAll(RegExp(r'[^0-9]'), '').trim();
        if (s.isNotEmpty && r.isNotEmpty) return (s, r);
      }
    }

    final lower = exerciseName.toLowerCase().trim();
    final match = WorkoutLibraryService.allExercises.cast<WorkoutExercise?>().firstWhere(
      (e) =>
          e!.title.toLowerCase() == lower ||
          lower.contains(e.title.toLowerCase()) ||
          e.title.toLowerCase().contains(lower),
      orElse: () => null,
    );
    if (match != null) {
      final s = match.sets.replaceAll(RegExp(r'[^0-9/]'), '').split('/').last.trim();
      final r = match.reps.replaceAll(RegExp(r'[^0-9]'), '').trim();
      if (s.isNotEmpty && r.isNotEmpty) return (s, r);
    }

    if (lower.contains('lateral raise') ||
        lower.contains('dumbell raise') ||
        lower.contains('dumbbell raise') ||
        lower.contains('side raise')) {
      return ('4', '15');
    }
    if (lower.contains('incline dumbbell')) return ('3', '12');
    if (lower.contains('pec deck')) return ('3', '15');
    if (lower.contains('chest fly')) return ('3', '12');
    if (lower.contains('bench press')) return ('3', '10');

    return ('3', '10');
  }

  /// Sanitizes any CoachUpcomingWorkout that has missing or placeholder values
  static CoachUpcomingWorkout _sanitizeUpcomingWorkout(CoachUpcomingWorkout w) {
    String targetWeight = w.weight.trim();
    String targetSets = w.sets.trim();
    String targetReps = w.reps.trim();

    final resolvedW = resolveDefaultWeightForExercise(w.name, fallback: 'Bodyweight');
    if (targetWeight.isEmpty ||
        (!w.isCoachPrescribed && targetWeight.toLowerCase() == 'bodyweight')) {
      targetWeight = resolvedW;
    }

    final (defSets, defReps) = resolveDefaultSetsRepsForExercise(w.name);
    if (targetSets.isEmpty) targetSets = defSets;
    if (targetReps.isEmpty) targetReps = defReps;
    if (w.isCoachPrescribed && targetSets == '3' && targetReps == '10') {
      targetSets = defSets;
      targetReps = defReps;
    }

    return CoachUpcomingWorkout(
      name: w.name,
      date: w.date,
      sets: targetSets,
      reps: targetReps,
      weight: targetWeight,
      isCoachPrescribed: w.isCoachPrescribed,
    );
  }

  static List<CoachMember> _sanitizeMembersList(List<CoachMember> members) {
    return members.map((m) {
      final sanitizedUpcoming = m.upcomingWorkouts.map(_sanitizeUpcomingWorkout).toList();
      return m.copyWith(upcomingWorkouts: sanitizedUpcoming);
    }).toList();
  }

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Register with cross-tab / cross-window real-time sync service
    GymSyncService.registerModule(
      key: 'coach_studio',
      exporter: exportStateMap,
      importer: (data) =>
          importStateMap(Map<String, dynamic>.from(data as Map)),
    );
    GymSyncService.registerHandler(reloadFromPrefs);

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey) ?? prefs.getString('unit45_coach_studio_v1');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final decodedMap = Map<String, dynamic>.from(decoded);
          if (decodedMap['sessions'] is List) {
            final loadedSessions = (decodedMap['sessions'] as List)
                .map((s) => CoachSession.fromJson(Map<String, dynamic>.from(s as Map)))
                .where((s) => GymClassesService.isTodayOrFutureDate(s.date))
                .toList();
            sessionsNotifier.value = loadedSessions;
          } else {
            sessionsNotifier.value = _defaultSessions;
          }

          if (decodedMap['members'] is List) {
            final list = (decodedMap['members'] as List)
                .map((m) => CoachMember.fromJson(Map<String, dynamic>.from(m as Map)))
                .toList();

            final sanitized = _sanitizeMembersList(list);

            final idx0 = sanitized.indexWhere((m) => m.id == 0);
            if (idx0 != -1) {
              // Sync prescribed hydration target to WaterService
              WaterService.dailyTargetMlNotifier.value =
                  (sanitized[idx0].assignedDietPlan.waterLiters * 1000).round();
            }
            membersNotifier.value = sanitized;
          } else {
            membersNotifier.value = _sanitizeMembersList(_defaultMembers);
          }

          if (decodedMap['completedMembersToday'] is List) {
            final compSet = (decodedMap['completedMembersToday'] as List)
                .map((e) => (e as num).toInt())
                .toSet();
            compSet.remove(0);
            completedMembersTodayNotifier.value = compSet;
          } else {
            completedMembersTodayNotifier.value = {};
          }

          WorkoutService.isTodayWorkoutCompletedNotifier.value = false;
          await _persist();
          return;
        }
      }
    } catch (e) {
      debugPrint('CoachStudioService.initialize notice: $e');
    }

    sessionsNotifier.value = _defaultSessions;
    membersNotifier.value = _sanitizeMembersList(_defaultMembers);
    completedMembersTodayNotifier.value = {};
    WorkoutService.isTodayWorkoutCompletedNotifier.value = false;
    WaterService.dailyTargetMlNotifier.value =
        (_defaultMembers.first.assignedDietPlan.waterLiters * 1000).round();
    await _persist();
  }

  /// Reload persisted state from SharedPreferences (called on cross-tab sync triggers)
  static Future<void> reloadFromPrefs() async {
    final epochAtStart = _mutationEpoch;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (_mutationEpoch != epochAtStart) return;
      final raw = prefs.getString(_prefKey) ?? prefs.getString('unit45_coach_studio_v1');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final decodedMap = Map<String, dynamic>.from(decoded);
          if (decodedMap['sessions'] is List) {
            sessionsNotifier.value = (decodedMap['sessions'] as List)
                .map((s) => CoachSession.fromJson(Map<String, dynamic>.from(s as Map)))
                .toList();
          }

          if (decodedMap['members'] is List) {
            final list = (decodedMap['members'] as List)
                .map((m) => CoachMember.fromJson(Map<String, dynamic>.from(m as Map)))
                .toList();

            final sanitized = _sanitizeMembersList(list);

            final idx0 = sanitized.indexWhere((m) => m.id == 0);
            if (idx0 != -1) {
              // Sync prescribed hydration target
              WaterService.dailyTargetMlNotifier.value =
                  (sanitized[idx0].assignedDietPlan.waterLiters * 1000).round();
            }
            membersNotifier.value = sanitized;
          }

          if (decodedMap['completedMembersToday'] is List) {
            completedMembersTodayNotifier.value = (decodedMap['completedMembersToday'] as List)
                .map((e) => (e as num).toInt())
                .toSet();
          }
        }
      }
    } catch (e) {
      debugPrint('CoachStudioService.reloadFromPrefs notice: $e');
    }
  }

  static Map<String, dynamic> exportStateMap() {
    return {
      'sessions': sessionsNotifier.value.map((s) => s.toJson()).toList(),
      'members': membersNotifier.value.map((m) => m.toJson()).toList(),
      'completedMembersToday': completedMembersTodayNotifier.value.toList(),
    };
  }

  static Future<void> importStateMap(Map<String, dynamic> decodedMap) async {
    try {
      if (decodedMap['sessions'] is List) {
        sessionsNotifier.value = (decodedMap['sessions'] as List)
            .map((s) => CoachSession.fromJson(Map<String, dynamic>.from(s as Map)))
            .toList();
      }

      if (decodedMap['members'] is List) {
        final list = (decodedMap['members'] as List)
            .map((m) => CoachMember.fromJson(Map<String, dynamic>.from(m as Map)))
            .toList();

        final sanitized = _sanitizeMembersList(list);

        final idx0 = sanitized.indexWhere((m) => m.id == 0);
        if (idx0 != -1) {
          WaterService.dailyTargetMlNotifier.value =
              (sanitized[idx0].assignedDietPlan.waterLiters * 1000).round();
        }
        membersNotifier.value = sanitized;
      }

      if (decodedMap['completedMembersToday'] is List) {
        completedMembersTodayNotifier.value =
            (decodedMap['completedMembersToday'] as List)
                .map((e) => (e as num).toInt())
                .toSet();
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, jsonEncode(decodedMap));
    } catch (e) {
      debugPrint('CoachStudioService.importStateMap error: $e');
    }
  }

  static Future<void> _persist({bool broadcast = true}) async {
    _mutationEpoch++;
    try {
      final prefs = await SharedPreferences.getInstance();
      final map = {
        'sessions': sessionsNotifier.value.map((s) => s.toJson()).toList(),
        'members': membersNotifier.value.map((m) => m.toJson()).toList(),
        'completedMembersToday': completedMembersTodayNotifier.value.toList(),
      };
      await prefs.setString(_prefKey, jsonEncode(map));
      if (broadcast) {
        GymSyncService.broadcast('coach_studio_state_updated');
      }
    } catch (e) {
      debugPrint('CoachStudioService._persist notice: $e');
    }
  }

  /// Advances a session: Scheduled -> In progress -> Completed
  static Future<void> advanceSession(int sessionIndex) async {
    final list = List<CoachSession>.from(sessionsNotifier.value);
    if (sessionIndex < 0 || sessionIndex >= list.length) return;

    final current = list[sessionIndex];
    final String nextStatus;
    if (current.status == 'Scheduled') {
      nextStatus = 'In progress';
    } else {
      nextStatus = 'Completed';
    }

    list[sessionIndex] = current.copyWith(status: nextStatus);
    sessionsNotifier.value = list;

    if (nextStatus == 'Completed') {
      final memberId = current.memberIndex;
      final set = Set<int>.from(completedMembersTodayNotifier.value);
      set.add(memberId);
      completedMembersTodayNotifier.value = set;

      // Log progress to WorkoutService for client 0 (Anagh Sanil / current user)
      if (memberId == 0) {
        final plan = current.customPlan ??
            (memberId < membersNotifier.value.length
                ? membersNotifier.value[memberId].customPlan
                : null) ??
            templatePlans[memberId.clamp(0, 2)];
        final rawDur = int.tryParse(current.duration.replaceAll(RegExp(r'[^0-9]'), '')) ?? 45;
        await WorkoutService.saveWorkoutLog(
          title: plan.title,
          caloriesBurnt: 360,
          durationMinutes: rawDur,
          exercisesCompleted: plan.exercises.length,
        );
      }

      // Sync completed status back to client My Bookings
      await BookingService.markBookingCompleted(
        sessionId: current.id,
        title: current.title,
        date: current.date,
        timeSlot: current.time,
      );
    }

    await _persist();
  }

  /// Called when the client or coach logs a workout to sync client & coach status
  static Future<void> completeWorkoutFromClient({
    required int memberId,
    required String workoutTitle,
    int calories = 320,
    int durationMinutes = 45,
    int exercisesCount = 4,
    Map<String, ({double weight, int reps, int sets})>? loggedExerciseSummaries,
    Map<String, List<({double weight, int reps})>>? loggedSetLists,
    String? loggedByCoachName,
  }) async {
    // 1. Mark scheduled session for this client as Completed
    final sList = List<CoachSession>.from(sessionsNotifier.value);
    for (int i = 0; i < sList.length; i++) {
      if (sList[i].memberIndex == memberId && sList[i].type == '1-on-1 PT') {
        sList[i] = sList[i].copyWith(status: 'Completed');
        if (memberId == 0 || resolveClientMember()?.id == memberId) {
          await BookingService.markBookingCompleted(
            sessionId: sList[i].id,
            title: sList[i].title,
            date: sList[i].date,
            timeSlot: sList[i].time,
          );
        }
      }
    }
    sessionsNotifier.value = sList;

    // 2. Mark member completed today
    final set = Set<int>.from(completedMembersTodayNotifier.value);
    set.add(memberId);
    completedMembersTodayNotifier.value = set;
    if (memberId == 0 || resolveClientMember()?.id == memberId) {
      WorkoutService.isTodayWorkoutCompletedNotifier.value = true;
    }

    // 3. Add to member's loggedWorkouts, update customPlan targets/weights, and pop completed workout(s) from upcomingWorkouts FIFO queue
    final mList = List<CoachMember>.from(membersNotifier.value);
    final mIdx = mList.indexWhere((m) => m.id == memberId);
    if (mIdx != -1) {
      final upcoming = List<CoachUpcomingWorkout>.from(mList[mIdx].upcomingWorkouts);
      if (exercisesCount > 1) {
        final removeCount = exercisesCount.clamp(0, upcoming.length);
        upcoming.removeRange(0, removeCount);
      } else {
        final normTitle = workoutTitle.trim().toLowerCase();
        var removeIdx = upcoming.indexWhere((u) => u.name.trim().toLowerCase() == normTitle);
        if (removeIdx == -1) {
          removeIdx = upcoming.indexWhere((u) =>
              u.name.toLowerCase().contains(normTitle) ||
              normTitle.contains(u.name.toLowerCase()));
        }
        if (removeIdx != -1) {
          upcoming.removeAt(removeIdx);
        } else if (upcoming.isNotEmpty) {
          upcoming.removeAt(0);
        }
      }

      // Sync recorded sets, reps, and weights into the member's customPlan if present
      var updatedCustomPlan = mList[mIdx].customPlan;
      if (updatedCustomPlan != null &&
          loggedExerciseSummaries != null &&
          loggedExerciseSummaries.isNotEmpty) {
        final updatedPlanExercises = updatedCustomPlan.exercises.map((ex) {
          final summary = loggedExerciseSummaries[ex.name];
          if (summary == null) return ex;
          final wStr = summary.weight % 1 == 0
              ? '${summary.weight.toInt()} kg'
              : '${summary.weight.toStringAsFixed(1)} kg';
          return ex.copyWith(
            target: '${summary.sets}x${summary.reps}',
            weight: summary.weight > 0 ? wStr : ex.weight,
          );
        }).toList();
        updatedCustomPlan = CoachWorkoutPlan(
          title: updatedCustomPlan.title,
          category: updatedCustomPlan.category,
          duration: updatedCustomPlan.duration,
          exercises: updatedPlanExercises,
        );
      }

      final exerciseLogs = <Map<String, dynamic>>[];
      if (loggedExerciseSummaries != null) {
        loggedExerciseSummaries.forEach((name, summary) {
          final setPairs = loggedSetLists?[name] ?? const [];
          exerciseLogs.add({
            'name': name,
            'sets': summary.sets,
            'reps': summary.reps,
            'weight': summary.weight,
            'set_logs': setPairs
                .map((s) => {'weight': s.weight, 'reps': s.reps})
                .toList(),
          });
        });
      }

      final newLog = <String, dynamic>{
        'id': 'log_${DateTime.now().millisecondsSinceEpoch}',
        'title': workoutTitle,
        'calories_burnt': calories,
        'duration_minutes': durationMinutes,
        'exercises_completed': exercisesCount,
        if (loggedByCoachName != null && loggedByCoachName.isNotEmpty)
          'logged_by': loggedByCoachName,
        if (exerciseLogs.isNotEmpty) 'exercise_logs': exerciseLogs,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      };
      final existingLogs = List<Map<String, dynamic>>.from(mList[mIdx].loggedWorkouts);
      existingLogs.insert(0, newLog);

      mList[mIdx] = mList[mIdx].copyWith(
        upcomingWorkouts: upcoming,
        loggedWorkouts: existingLogs,
        customPlan: updatedCustomPlan,
        clearCustomPlan: upcoming.isEmpty,
        clearAssignedProgramId: upcoming.isEmpty,
        assignedPlanIndex: upcoming.isEmpty ? -1 : mList[mIdx].assignedPlanIndex,
      );
      membersNotifier.value = mList;
    }

    await _persist();
  }

  /// Save coaching note for a member
  static Future<void> saveMemberNote(int memberId, String note) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    list[idx] = list[idx].copyWith(note: note.trim());
    membersNotifier.value = list;
    await _persist();
  }

  static List<CoachUpcomingWorkout> _mergeUpcomingQueue(
    List<CoachUpcomingWorkout> current,
    List<CoachUpcomingWorkout> incoming, {
    required bool updateInPlace,
  }) {
    final queue = List<CoachUpcomingWorkout>.from(current);
    if (!updateInPlace) {
      queue.addAll(incoming);
      return queue;
    }
    for (final item in incoming) {
      final norm = item.name.trim().toLowerCase();
      final matchIdx = queue.indexWhere((q) => q.name.trim().toLowerCase() == norm);
      if (matchIdx != -1) {
        queue[matchIdx] = CoachUpcomingWorkout(
          name: item.name,
          date: queue[matchIdx].date,
          sets: item.sets,
          reps: item.reps,
          weight: item.weight,
          isCoachPrescribed: true,
        );
      } else {
        queue.add(item);
      }
    }
    return queue;
  }

  /// Update custom workout plan for a PT member
  static Future<void> setMemberCustomPlan(int memberId, CoachWorkoutPlan plan) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final updatedExercises = plan.exercises.map((e) {
      final (s, r) = resolveDefaultSetsRepsForExercise(e.name, explicitTarget: e.target);
      final w = e.weight.trim().isNotEmpty
          ? e.weight.trim()
          : resolveDefaultWeightForExercise(e.name);
      return CoachUpcomingWorkout(
        name: e.name,
        date: _dateToday(),
        sets: s,
        reps: r,
        weight: w,
      );
    }).toList();

    // Update matching exercises in-place in the FIFO queue so edited weights/sets/reps
    // take effect immediately, and append any newly added exercises to the back.
    final queue = _mergeUpcomingQueue(
      list[idx].upcomingWorkouts,
      updatedExercises,
      updateInPlace: true,
    );

    list[idx] = list[idx].copyWith(
      customPlan: plan,
      upcomingWorkouts: queue,
    );
    membersNotifier.value = list;

    // Reset completed today state without firing a premature _persist()
    final completedSet = Set<int>.from(completedMembersTodayNotifier.value);
    completedSet.remove(memberId);
    completedMembersTodayNotifier.value = completedSet;
    if (memberId == 0) {
      WorkoutService.isTodayWorkoutCompletedNotifier.value = false;
    }

    // Also update any scheduled sessions for this member
    final sList = List<CoachSession>.from(sessionsNotifier.value);
    for (int i = 0; i < sList.length; i++) {
      if (sList[i].memberIndex == memberId && sList[i].type == '1-on-1 PT') {
        sList[i] = sList[i].copyWith(
          customPlan: plan,
          status: 'Scheduled',
        );
      }
    }
    sessionsNotifier.value = sList;

    await _persist();
  }

  /// Convert WorkoutProgram to CoachWorkoutPlan
  static CoachWorkoutPlan coachPlanFromProgram(WorkoutProgram program) {
    return CoachWorkoutPlan(
      title: program.title,
      category: program.category,
      duration: '${program.durationMinutes} min',
      exercises: program.exercises.map((e) {
        final rawWeight = e.recommendedWeight.split(' ').first;
        final w = rawWeight.isNotEmpty && rawWeight.toLowerCase() != 'bodyweight'
            ? rawWeight
            : resolveDefaultWeightForExercise(e.title);
        return CoachExercise(
          name: e.title,
          target: '${e.sets} · ${e.reps}',
          cue: e.proTip,
          weight: w,
        );
      }).toList(),
    );
  }

  /// Assign a full program from the central Workout Library to a member
  static Future<void> assignWorkoutProgram(WorkoutProgram program, int memberId) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final coachPlan = coachPlanFromProgram(program);

    // Populate upcoming workouts with all exercises from this program
    final upcoming = <CoachUpcomingWorkout>[];
    for (int i = 0; i < program.exercises.length; i++) {
      final ex = program.exercises[i];
      final offsetDays = i == 0 ? 0 : (i <= 2 ? 1 : 2);
      final rawSets = ex.sets.replaceAll(RegExp(r'[^0-9/]'), '').split('/').last;
      final rawReps = ex.reps.replaceAll(RegExp(r'[^0-9]'), '');
      final recLower = ex.recommendedWeight.trim().toLowerCase();
      final numMatch = RegExp(r'[0-9]+(?:\.[0-9]+)?').firstMatch(ex.recommendedWeight);
      final rawWeight = recLower == 'bodyweight'
          ? 'Bodyweight'
          : (numMatch != null ? numMatch.group(0)! : ex.recommendedWeight.split(' ').first);
      final (defSets, defReps) = resolveDefaultSetsRepsForExercise(ex.title);
      final defWeight = resolveDefaultWeightForExercise(ex.title);

      upcoming.add(CoachUpcomingWorkout(
        name: ex.title,
        date: i == 0 ? _dateToday() : _dateOffset(offsetDays),
        sets: rawSets.isNotEmpty ? rawSets : defSets,
        reps: rawReps.isNotEmpty ? rawReps : defReps,
        weight: rawWeight.isNotEmpty ? rawWeight : defWeight,
      ));
    }

    final isSameProgram = list[idx].assignedProgramId == program.id ||
        (list[idx].customPlan != null &&
            list[idx].customPlan!.title.trim().toLowerCase() ==
                program.title.trim().toLowerCase());
    final existingUpcoming = _mergeUpcomingQueue(
      list[idx].upcomingWorkouts,
      upcoming,
      updateInPlace: isSameProgram,
    );

    list[idx] = list[idx].copyWith(
      assignedProgramId: program.id,
      assignedPlanIndex: -1,
      customPlan: coachPlan,
      upcomingWorkouts: existingUpcoming,
    );
    membersNotifier.value = list;

    // Reset completed today state so client can start their new workout
    clearMemberWorkoutCompletedToday(memberId);

    // Update scheduled sessions
    final sList = List<CoachSession>.from(sessionsNotifier.value);
    for (int i = 0; i < sList.length; i++) {
      if (sList[i].memberIndex == memberId && sList[i].type == '1-on-1 PT') {
        sList[i] = sList[i].copyWith(
          customPlan: coachPlan,
          status: 'Scheduled',
        );
      }
    }
    sessionsNotifier.value = sList;

    await _persist();
  }

  /// Assign a template plan to a member
  static Future<void> assignTemplatePlan(int planIndex, int memberId) async {
    if (planIndex < 0 || planIndex >= templatePlans.length) return;
    final plan = templatePlans[planIndex];

    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final upcoming = plan.exercises.map((e) {
      final (s, r) = resolveDefaultSetsRepsForExercise(e.name, explicitTarget: e.target);
      final w = e.weight.trim().isNotEmpty && e.weight.trim().toLowerCase() != 'bodyweight'
          ? e.weight.trim()
          : resolveDefaultWeightForExercise(e.name);
      return CoachUpcomingWorkout(
        name: e.name,
        date: _dateToday(),
        sets: s,
        reps: r,
        weight: w,
      );
    }).toList();

    final isSameTemplate = list[idx].assignedPlanIndex == planIndex;
    final existingUpcoming = _mergeUpcomingQueue(
      list[idx].upcomingWorkouts,
      upcoming,
      updateInPlace: isSameTemplate,
    );

    list[idx] = list[idx].copyWith(
      assignedPlanIndex: planIndex,
      assignedProgramId: '',
      customPlan: plan,
      upcomingWorkouts: existingUpcoming,
    );
    membersNotifier.value = list;

    // Reset completed today state
    clearMemberWorkoutCompletedToday(memberId);

    // Update scheduled sessions
    final sList = List<CoachSession>.from(sessionsNotifier.value);
    for (int i = 0; i < sList.length; i++) {
      if (sList[i].memberIndex == memberId && sList[i].type == '1-on-1 PT') {
        sList[i] = sList[i].copyWith(
          customPlan: plan,
          status: 'Scheduled',
        );
      }
    }
    sessionsNotifier.value = sList;

    await _persist();
  }

  /// Add upcoming workout for a client
  static Future<void> addUpcomingWorkout({
    required int memberId,
    required String name,
    required String date,
    required String sets,
    required String reps,
    required String weight,
    bool isCoachPrescribed = true,
    bool useExplicitTargets = false,
  }) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final trimmedWeight = weight.trim();
    final resolvedWeight = trimmedWeight.isEmpty || trimmedWeight.toLowerCase() == 'bodyweight'
        ? resolveDefaultWeightForExercise(name, fallback: 'Bodyweight')
        : trimmedWeight;

    final (defSets, defReps) = resolveDefaultSetsRepsForExercise(name);
    final finalSets = useExplicitTargets && sets.trim().isNotEmpty
        ? sets.trim()
        : (sets.trim().isNotEmpty && sets.trim() != '3' ? sets.trim() : defSets);
    final finalReps = useExplicitTargets && reps.trim().isNotEmpty
        ? reps.trim()
        : (reps.trim().isNotEmpty && reps.trim() != '10' ? reps.trim() : defReps);

    final upcoming = List<CoachUpcomingWorkout>.from(list[idx].upcomingWorkouts);
    upcoming.add(CoachUpcomingWorkout(
      name: name,
      date: date,
      sets: finalSets,
      reps: finalReps,
      weight: resolvedWeight,
      isCoachPrescribed: isCoachPrescribed,
    ));

    list[idx] = list[idx].copyWith(upcomingWorkouts: upcoming);
    membersNotifier.value = list;
    await _persist();
  }

  /// Sync user-edited weight, sets, and reps to any user-added upcoming workout item
  static Future<void> syncClientUpcomingWorkoutTargets({
    required String exerciseName,
    required String sets,
    required String reps,
    required String weight,
    int memberId = 0,
  }) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final upcoming = List<CoachUpcomingWorkout>.from(list[idx].upcomingWorkouts);
    bool changed = false;
    for (int i = 0; i < upcoming.length; i++) {
      final uw = upcoming[i];
      if (!uw.isCoachPrescribed &&
          uw.name.toLowerCase().trim() == exerciseName.toLowerCase().trim()) {
        upcoming[i] = uw.copyWith(
          sets: sets,
          reps: reps,
          weight: weight,
        );
        changed = true;
      }
    }
    if (changed) {
      list[idx] = list[idx].copyWith(upcomingWorkouts: upcoming);
      membersNotifier.value = list;
      await _persist();
    }
  }

  /// Add all exercises of a workout program to client's upcoming workouts
  static Future<void> addProgramToUpcoming(WorkoutProgram program, {int memberId = 0}) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final upcoming = List<CoachUpcomingWorkout>.from(list[idx].upcomingWorkouts);
    for (final ex in program.exercises) {
      final (s, r) = resolveDefaultSetsRepsForExercise(ex.title);
      final rawWeight = ex.recommendedWeight.replaceAll(RegExp(r'[^0-9.]'), '').trim();
      final w = rawWeight.isNotEmpty
          ? rawWeight
          : resolveDefaultWeightForExercise(ex.title, fallback: 'Bodyweight');
      upcoming.add(CoachUpcomingWorkout(
        name: ex.title,
        date: _dateToday(),
        sets: ex.sets.isNotEmpty ? ex.sets.replaceAll(RegExp(r'[^0-9]'), '') : s,
        reps: ex.reps.isNotEmpty ? ex.reps.replaceAll(RegExp(r'[^0-9]'), '') : r,
        weight: w,
        isCoachPrescribed: false,
      ));
    }

    list[idx] = list[idx].copyWith(upcomingWorkouts: upcoming);
    membersNotifier.value = list;
    await _persist();
    await GymSyncService.broadcast('upcoming_workout_added');
  }

  /// Delete upcoming workout/plan for a client
  static Future<void> deleteUpcomingWorkout({
    required int memberId,
    required int workoutIndex,
  }) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final upcoming = List<CoachUpcomingWorkout>.from(list[idx].upcomingWorkouts);
    if (workoutIndex < 0 || workoutIndex >= upcoming.length) return;
    upcoming.removeAt(workoutIndex);

    list[idx] = list[idx].copyWith(
      upcomingWorkouts: upcoming,
      clearCustomPlan: upcoming.isEmpty,
      clearAssignedProgramId: upcoming.isEmpty,
      assignedPlanIndex: upcoming.isEmpty ? -1 : list[idx].assignedPlanIndex,
    );
    membersNotifier.value = list;
    await _persist();
  }

  /// Remove/reset assigned workout plan for a member
  static Future<void> removeMemberAssignedPlan(int memberId) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    list[idx] = list[idx].copyWith(
      clearCustomPlan: true,
      clearAssignedProgramId: true,
      assignedPlanIndex: -1,
      upcomingWorkouts: const [],
    );
    membersNotifier.value = list;

    // Also update any scheduled sessions for this member
    final sList = List<CoachSession>.from(sessionsNotifier.value);
    for (int i = 0; i < sList.length; i++) {
      if (sList[i].memberIndex == memberId && sList[i].type == '1-on-1 PT') {
        sList[i] = sList[i].copyWith(clearCustomPlan: true);
      }
    }
    sessionsNotifier.value = sList;

    // Reset completed today state
    clearMemberWorkoutCompletedToday(memberId);

    await _persist();
  }

  static int _findMatchingSessionIndex(
    List<CoachSession> list,
    CoachSession target,
  ) {
    final byId = list.indexWhere((s) => s.id == target.id);
    if (byId != -1) return byId;
    final tTitle = target.title.trim().toLowerCase();
    final tDate = target.date.trim();
    final tTime = target.time.trim().toLowerCase();
    if (tTitle.isEmpty) return -1;
    return list.indexWhere((s) {
      if (s.status.toLowerCase() == 'cancelled') return false;
      return s.title.trim().toLowerCase() == tTitle &&
          s.date.trim() == tDate &&
          s.time.trim().toLowerCase() == tTime;
    });
  }

  /// Add or update a session booked by a client
  static Future<void> addOrUpdateSession(
    CoachSession session, {
    bool persist = true,
    bool broadcast = true,
  }) async {
    final sessionWithDate = session.date.isEmpty
        ? session.copyWith(date: _dateToday())
        : session;
    final list = List<CoachSession>.from(sessionsNotifier.value);
    final idx = _findMatchingSessionIndex(list, sessionWithDate);
    if (idx != -1) {
      final existing = list[idx];
      final effectiveStatus =
          existing.status == 'Completed' && sessionWithDate.status == 'Scheduled'
              ? 'Completed'
              : sessionWithDate.status;
      // Preserve trainer-posted class_/pt_ prefix ID so class counts & details stay linked
      final keepExistingId = existing.id.startsWith('class_') || existing.id.startsWith('pt_');
      list[idx] = sessionWithDate.copyWith(
        id: keepExistingId ? existing.id : sessionWithDate.id,
        status: effectiveStatus,
      );
    } else {
      list.insert(0, sessionWithDate);
    }
    sessionsNotifier.value = list;
    if (persist) {
      await _persist(broadcast: broadcast);
    }
  }

  /// Bulk sync incoming sessions from client bookings without triggering broadcast recursion
  static Future<void> syncSessionsFromBookings(List<CoachSession> incomingSessions) async {
    final list = List<CoachSession>.from(sessionsNotifier.value);
    bool changed = false;
    for (final session in incomingSessions) {
      final sessionWithDate = session.date.isEmpty
          ? session.copyWith(date: _dateToday())
          : session;
      final idx = _findMatchingSessionIndex(list, sessionWithDate);
      if (idx != -1) {
        final existing = list[idx];
        final effectiveStatus =
            existing.status == 'Completed' && sessionWithDate.status == 'Scheduled'
                ? 'Completed'
                : sessionWithDate.status;
        final keepExistingId = existing.id.startsWith('class_') || existing.id.startsWith('pt_');
        final merged = sessionWithDate.copyWith(
          id: keepExistingId ? existing.id : sessionWithDate.id,
          status: effectiveStatus,
        );
        if (existing.status != merged.status ||
            existing.time != merged.time ||
            existing.date != merged.date) {
          list[idx] = merged;
          changed = true;
        }
      } else {
        list.insert(0, sessionWithDate);
        changed = true;
      }
    }
    if (changed) {
      sessionsNotifier.value = list;
      await _persist(broadcast: false);
    }
  }

  /// Cancel a session by ID or matching identifier
  static Future<void> cancelSession(String sessionId) async {
    final list = List<CoachSession>.from(sessionsNotifier.value);
    final idx = list.indexWhere((s) => s.id == sessionId);
    if (idx != -1) {
      list[idx] = list[idx].copyWith(status: 'Cancelled');
      sessionsNotifier.value = list;
      await _persist();
    }
  }

  /// Update diet plan for a member
  static Future<void> setMemberDietPlan(int memberId, CoachDietPlan dietPlan) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    list[idx] = list[idx].copyWith(assignedDietPlan: dietPlan);
    membersNotifier.value = list;

    // Immediately sync prescribed water goal if client is Anagh Sanil (id 0)
    if (memberId == 0) {
      WaterService.dailyTargetMlNotifier.value = (dietPlan.waterLiters * 1000).round();
    }

    await _persist();
  }

  /// Update member segmentation (Subscription Tier & Training Focus)
  static Future<void> updateMemberSegmentation(
    int memberId, {
    String? subscriptionTier,
    String? trainingFocus,
  }) async {
    final list = List<CoachMember>.from(membersNotifier.value);
    final idx = list.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;

    final current = list[idx];
    final newTags = List<String>.from(current.tags);

    if (subscriptionTier != null) {
      newTags.removeWhere((t) =>
          t == '1-on-1 PT' || t == 'Pro Coaching' || t == 'Basic Member' || t == 'Group Class');
      if (subscriptionTier == 'Elite 1-on-1 PT') {
        newTags.insert(0, '1-on-1 PT');
      } else if (subscriptionTier == 'Pro Coaching') {
        newTags.insert(0, 'Pro Coaching');
      } else {
        newTags.insert(0, 'Group Class');
      }
    }

    list[idx] = current.copyWith(
      subscriptionTier: subscriptionTier,
      trainingFocus: trainingFocus,
      isPTClient: subscriptionTier != null ? subscriptionTier == 'Elite 1-on-1 PT' : current.isPTClient,
      tags: newTags,
    );

    membersNotifier.value = list;
    await _persist();
  }

  /// Syncs a client's membership tier change into Coach Studio's member record.
  static Future<void> syncMemberSubscriptionTier({
    required String memberName,
    required String tier,
  }) async {
    final cleanTier = tier.toLowerCase().trim();
    final mappedTier = cleanTier == 'elite'
        ? 'Elite 1-on-1 PT'
        : (cleanTier == 'pro' ? 'Pro Coaching' : 'Basic Gym Access');
    final lowerName = memberName.trim().toLowerCase();
    final members = membersNotifier.value;
    final idx = members.indexWhere((m) =>
        m.name.trim().toLowerCase() == lowerName ||
        (m.id == 0 && lowerName.contains('anagh')));
    if (idx == -1) return;
    await updateMemberSegmentation(
      members[idx].id,
      subscriptionTier: mappedTier,
    );
  }
}
