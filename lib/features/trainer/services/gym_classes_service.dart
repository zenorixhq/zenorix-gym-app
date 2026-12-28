import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Central dynamic service managing gym classes posted by trainers
class GymClassesService {
  static const String _storageKey = 'u45_dynamic_gym_classes_v1';

  /// Reactive notifier holding real coaches loaded from Supabase `profiles`
  static final ValueNotifier<List<TrainerProfile>> trainersNotifier =
      ValueNotifier<List<TrainerProfile>>([]);

  /// Finds a trainer by name from [trainersNotifier], or returns a safe fallback.
  static TrainerProfile findTrainerOrFallback([String name = '']) {
    final list = trainersNotifier.value;
    final clean = name.trim();
    if (clean.isNotEmpty && list.isNotEmpty) {
      final lower = clean.toLowerCase();
      for (final t in list) {
        if (lower.contains(t.shortName.toLowerCase()) ||
            t.name.toLowerCase().contains(lower)) {
          return t;
        }
      }
    }
    if (list.isNotEmpty) return list.first;
    final display = clean.isNotEmpty ? clean : 'Unit 45 Coach';
    final short = display.split(RegExp(r'\s+')).first;
    return TrainerProfile(
      id: 'coach_${short.toLowerCase()}',
      name: display,
      shortName: short,
      role: 'Unit 45 Coach',
      email: '',
      phone: '',
      imageUrl: '',
      experience: '',
      specialization: 'Personal Training',
      trainingFocus: '',
      certification: '',
      rating: 5.0,
      reviewsCount: 0,
      availableSlots: const ['07:00 AM', '10:00 AM', '05:00 PM'],
      bio: '',
      badgeText: 'Coach',
    );
  }

  /// Fetches real trainers/coaches from Supabase `profiles` table.
  static Future<void> syncTrainersFromSupabase() async {
    try {
      final client = Supabase.instance.client;
      final rows = await client
          .from('profiles')
          .select()
          .inFilter('role', ['trainer', 'coach']);
      final seenEmails = <String>{};
      final loaded = <TrainerProfile>[];
      for (final raw in rows) {
        final name = (raw['full_name']?.toString() ?? '').trim();
        if (name.isEmpty) continue;
        final email = (raw['email']?.toString() ?? '').trim();
        if (email.isNotEmpty) seenEmails.add(email.toLowerCase());
        final parts = name.split(RegExp(r'\s+'));
        loaded.add(
          TrainerProfile(
            id: raw['id']?.toString() ?? name.toLowerCase().replaceAll(' ', '-'),
            name: name,
            shortName: parts.first,
            role: 'Unit 45 Coach',
            email: email,
            phone: (raw['phone']?.toString() ?? '').trim(),
            imageUrl: (raw['avatar_url']?.toString() ?? '').trim(),
            experience: '',
            specialization: (raw['specialization']?.toString() ?? 'Personal Training').trim(),
            trainingFocus: '',
            certification: '',
            rating: 5.0,
            reviewsCount: 0,
            availableSlots: const ['07:00 AM', '10:00 AM', '05:00 PM'],
            bio: (raw['bio']?.toString() ?? '').trim(),
            badgeText: 'Coach',
          ),
        );
      }

      try {
        final invitedRows = await client.from('invited_coaches').select();
        for (final raw in invitedRows) {
          final email = (raw['email']?.toString() ?? '').trim();
          if (email.isNotEmpty && seenEmails.contains(email.toLowerCase())) {
            continue;
          }
          final name = (raw['full_name']?.toString() ?? '').trim();
          final displayName = name.isNotEmpty ? name : email.split('@').first;
          if (displayName.isEmpty) continue;
          if (email.isNotEmpty) seenEmails.add(email.toLowerCase());
          final parts = displayName.split(RegExp(r'\s+'));
          loaded.add(
            TrainerProfile(
              id: 'invited_${email.isNotEmpty ? email.toLowerCase() : displayName.toLowerCase().replaceAll(' ', '-')}',
              name: displayName,
              shortName: parts.first,
              role: 'Unit 45 Coach',
              email: email,
              phone: '',
              imageUrl: '',
              experience: '',
              specialization: 'Personal Training',
              trainingFocus: '',
              certification: '',
              rating: 5.0,
              reviewsCount: 0,
              availableSlots: const ['07:00 AM', '10:00 AM', '05:00 PM'],
              bio: '',
              badgeText: 'Coach',
            ),
          );
        }
      } catch (e) {
        debugPrint('GymClassesService invited_coaches fetch error: $e');
      }

      trainersNotifier.value = loaded;
    } catch (e) {
      debugPrint('GymClassesService.syncTrainersFromSupabase error: $e');
    }
  }

  /// Reactive notifier holding all available gym classes (built-in + trainer posted)
  static final ValueNotifier<List<GymClassItem>> classesNotifier =
      ValueNotifier<List<GymClassItem>>(List.from(availableGymClasses));

  static bool _initialized = false;

  static Map<String, dynamic> exportStateMap() {
    return {
      'classes': classesNotifier.value
          .map((c) => {
                'id': c.id,
                'title': c.title,
                'instructor': c.instructor,
                'category': c.category,
                'categoryTag': c.categoryTag,
                'time': c.time,
                'durationMinutes': c.durationMinutes,
                'intensity': c.intensity,
                'caloriesBurn': c.caloriesBurn,
                'description': c.description,
                'availableSlots': c.availableSlots,
                'imageTag': c.imageTag,
                'maxCapacity': c.maxCapacity,
                'bookedCount': c.bookedCount,
                'scheduledDate': c.scheduledDate,
              })
          .toList(),
    };
  }

  static Future<void> importStateMap(dynamic data) async {
    if (data is Map && data['classes'] is List) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final incoming = (data['classes'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .where((m) => isTodayOrFutureDate(m['scheduledDate']?.toString()))
            .toList();

        // Keep custom (non-default) classes in SharedPreferences
        final defaultIds = availableGymClasses.map((c) => c.id).toSet();
        final customIncoming = incoming
            .where((m) => !defaultIds.contains(m['id']?.toString()))
            .map((m) => jsonEncode(m))
            .toList();

        if (customIncoming.isNotEmpty) {
          await prefs.setStringList(_storageKey, customIncoming);
        }
      } catch (e) {
        debugPrint('GymClassesService.importStateMap error: $e');
      }
    }
    await _loadFromPrefs();
  }

  /// Initialize and load trainer posted classes from local storage
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await _loadFromPrefs();
    syncTrainersFromSupabase().catchError((_) {});

    // Register with cross-module sync service
    GymSyncService.registerModule(
      key: 'gym_classes',
      exporter: exportStateMap,
      importer: importStateMap,
    );

    GymSyncService.registerHandler(_loadFromPrefs);
  }

  /// Returns true if [dateStr] is null/empty (recurring template) or represents today / a future date.
  static bool isTodayOrFutureDate(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return true;
    final clean = dateStr.trim();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Try ISO YYYY-MM-DD
    final iso = DateTime.tryParse(clean);
    if (iso != null) {
      final d = DateTime(iso.year, iso.month, iso.day);
      return !d.isBefore(today);
    }

    // Try DD Mon YYYY (e.g. "04 Nov 2026")
    const months = {
      'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
      'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    };
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = months[parts[1].toLowerCase()];
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        final d = DateTime(year, month, day);
        return !d.isBefore(today);
      }
    }
    return true;
  }

  /// Load custom classes from SharedPreferences and merge with default availableGymClasses
  static Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customJsonList = prefs.getStringList(_storageKey) ?? [];

      final customClasses = <GymClassItem>[];
      final validJsonList = <String>[];
      for (final jsonStr in customJsonList) {
        try {
          final map = jsonDecode(jsonStr) as Map<String, dynamic>;
          final scheduledDate = map['scheduledDate']?.toString();
          if (!isTodayOrFutureDate(scheduledDate)) {
            continue; // Prune outdated classes
          }
          validJsonList.add(jsonStr);
          customClasses.add(
            GymClassItem(
              id: map['id']?.toString() ?? 'custom_${DateTime.now().millisecondsSinceEpoch}',
              title: map['title']?.toString() ?? 'Custom Class',
              instructor: map['instructor']?.toString() ?? 'Coach',
              category: map['category']?.toString() ?? 'Class',
              categoryTag: map['categoryTag']?.toString() ?? 'Strength',
              time: map['time']?.toString() ?? '09:00',
              durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 60,
              intensity: map['intensity']?.toString() ?? 'High',
              caloriesBurn: map['caloriesBurn']?.toString() ?? '400–550 kcal',
              description: map['description']?.toString() ?? 'Trainer coached group session.',
              availableSlots: (map['availableSlots'] as List?)?.map((e) => e.toString()).toList() ?? [map['time']?.toString() ?? '09:00'],
              imageTag: map['imageTag']?.toString() ?? 'strength',
              maxCapacity: (map['maxCapacity'] as num?)?.toInt() ?? 15,
              bookedCount: (map['bookedCount'] as num?)?.toInt() ?? 0,
              scheduledDate: scheduledDate,
            ),
          );
        } catch (e) {
          debugPrint('GymClassesService: Error decoding custom class: $e');
        }
      }

      if (validJsonList.length != customJsonList.length) {
        await prefs.setStringList(_storageKey, validJsonList);
      }

      // Merge: Custom classes at the front, followed by defaults (excluding any outdated)
      final merged = <GymClassItem>[
        ...customClasses,
        ...availableGymClasses.where((c) => isTodayOrFutureDate(c.scheduledDate)),
      ];
      classesNotifier.value = merged;
    } catch (e) {
      debugPrint('GymClassesService._loadFromPrefs error: $e');
    }
  }

  /// Post a new class or 1-on-1 client session created by a trainer or admin.
  static Future<void> postClass(
    GymClassItem newClass, {
    String? targetClientName,
  }) async {
    try {
      final isGroupSession = targetClientName == null ||
          targetClientName.trim().isEmpty ||
          targetClientName == 'Group session';

      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final sessionDate =
          (newClass.scheduledDate != null && newClass.scheduledDate!.isNotEmpty)
              ? newClass.scheduledDate!
              : todayStr;

      if (isGroupSession) {
        final prefs = await SharedPreferences.getInstance();
        final customJsonList = prefs.getStringList(_storageKey) ?? [];

        final classMap = <String, dynamic>{
          'id': newClass.id,
          'title': newClass.title,
          'instructor': newClass.instructor,
          'category': newClass.category,
          'categoryTag': newClass.categoryTag,
          'time': newClass.time,
          'durationMinutes': newClass.durationMinutes,
          'intensity': newClass.intensity,
          'caloriesBurn': newClass.caloriesBurn,
          'description': newClass.description,
          'availableSlots': newClass.availableSlots,
          'imageTag': newClass.imageTag,
          'maxCapacity': newClass.maxCapacity,
          'bookedCount': newClass.bookedCount,
          'scheduledDate': newClass.scheduledDate,
        };

        customJsonList.insert(0, jsonEncode(classMap));
        await prefs.setStringList(_storageKey, customJsonList);

        // Update reactive notifier immediately
        final updatedList = List<GymClassItem>.from(classesNotifier.value);
        updatedList.removeWhere((c) => c.id == newClass.id);
        updatedList.insert(0, newClass);
        classesNotifier.value = updatedList;

        await CoachStudioService.addOrUpdateSession(
          CoachSession(
            id: 'class_${newClass.id}',
            time: newClass.time,
            memberIndex: 2, // Group Class index
            type: 'Group class',
            duration: '${newClass.durationMinutes} min',
            status: 'Scheduled',
            date: sessionDate,
            clientName: 'Group Class (${newClass.title})',
            title: newClass.title,
            instructor: newClass.instructor,
          ),
          broadcast: false,
        );
      } else {
        final clientName = targetClientName.trim();
        final members = CoachStudioService.membersNotifier.value;
        final matchedIdx = members.indexWhere(
          (m) => m.name.trim().toLowerCase() == clientName.toLowerCase(),
        );
        final resolvedMemberId = matchedIdx >= 0 ? members[matchedIdx].id : 0;
        final ptId = 'pt_${newClass.id}';
        await CoachStudioService.addOrUpdateSession(
          CoachSession(
            id: ptId,
            time: newClass.time,
            memberIndex: resolvedMemberId,
            type: '1-on-1 PT',
            duration: '${newClass.durationMinutes} min',
            status: 'Scheduled',
            date: sessionDate,
            clientName: clientName,
            title: newClass.title,
            instructor: newClass.instructor,
          ),
          broadcast: false,
        );

        // Sync 1-on-1 PT session into client's BookingService so it appears in
        // client's Home Upcoming Sessions & Schedule -> My Bookings
        final parsedDate = DateTime.tryParse(sessionDate) ?? now;
        await BookingService.createBooking(
          BookingModel(
            id: ptId,
            userId: 'client_me',
            bookingType: 'pt',
            title: newClass.title,
            instructor: newClass.instructor,
            bookingDate: parsedDate,
            timeSlot: newClass.time,
            durationMinutes: newClass.durationMinutes,
            location: 'Unit 45 Gym',
            status: 'confirmed',
          ),
        );
      }

      // Broadcast event so client and trainer views refresh in real time
      await GymSyncService.broadcast('gym_class_posted');
    } catch (e) {
      debugPrint('GymClassesService.postClass error: $e');
    }
  }

  static final ValueNotifier<Map<String, List<String>>> classAttendeesNotifier =
      ValueNotifier<Map<String, List<String>>>({});

  static List<String> attendeesForClass(String classTitle) {
    final key = classTitle.trim().toLowerCase();
    return List<String>.from(classAttendeesNotifier.value[key] ?? const []);
  }

  static Future<void> recordClassBooking({
    required String classTitle,
    required String memberName,
  }) async {
    final key = classTitle.trim().toLowerCase();
    final cleanMember = memberName.trim();
    if (key.isEmpty || cleanMember.isEmpty) return;

    final map = Map<String, List<String>>.from(classAttendeesNotifier.value);
    final list = List<String>.from(map[key] ?? const []);
    final alreadyBooked =
        list.any((n) => n.trim().toLowerCase() == cleanMember.toLowerCase());
    if (!alreadyBooked) {
      list.add(cleanMember);
      map[key] = list;
      classAttendeesNotifier.value = map;

      final classes = List<GymClassItem>.from(classesNotifier.value);
      for (int i = 0; i < classes.length; i++) {
        if (classes[i].title.trim().toLowerCase() == key) {
          final c = classes[i];
          classes[i] = GymClassItem(
            id: c.id,
            title: c.title,
            instructor: c.instructor,
            category: c.category,
            categoryTag: c.categoryTag,
            time: c.time,
            durationMinutes: c.durationMinutes,
            intensity: c.intensity,
            caloriesBurn: c.caloriesBurn,
            description: c.description,
            availableSlots: c.availableSlots,
            imageTag: c.imageTag,
            maxCapacity: c.maxCapacity,
            bookedCount: c.bookedCount + 1,
            scheduledDate: c.scheduledDate,
          );
        }
      }
      classesNotifier.value = classes;
    }
    await GymSyncService.broadcast('gym_class_booked');
  }
}
