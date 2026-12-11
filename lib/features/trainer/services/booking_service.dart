import 'dart:convert';
import 'package:fitnessapp/core/sync/gym_sync_service.dart';
import 'package:fitnessapp/features/profile/services/user_profile_service.dart';
import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingService {
  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
  static const String _prefKey = 'unit45_local_bookings_v2';

  /// Reactive list of the user's active bookings
  static final ValueNotifier<List<BookingModel>> myBookingsNotifier =
      ValueNotifier<List<BookingModel>>([]);

  /// Local fallback cache in case Supabase table is not yet created
  static final List<BookingModel> _localBookingsCache = [];
  static bool _hasLoadedFromPrefs = false;

  static bool isTodayOrFuture(DateTime date, [DateTime? now]) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final local = date.toLocal();
    final bookingDay = DateTime(local.year, local.month, local.day);
    return !bookingDay.isBefore(today);
  }

  static List<BookingModel> filterUpcoming(
    List<BookingModel> bookings, {
    DateTime? now,
  }) {
    final upcoming = bookings
        .where((b) => b.isConfirmed && isTodayOrFuture(b.bookingDate, now))
        .toList();
    upcoming.sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
    return upcoming;
  }

  /// Includes both confirmed and completed bookings for today or future
  /// so the client's My Bookings tab reflects trainer-completed sessions.
  static List<BookingModel> filterMyBookings(
    List<BookingModel> bookings, {
    DateTime? now,
  }) {
    final list = bookings
        .where(
          (b) =>
              (b.isConfirmed || b.isCompleted) &&
              isTodayOrFuture(b.bookingDate, now),
        )
        .toList();
    list.sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
    return list;
  }

  static List<BookingModel> get activeBookings =>
      filterUpcoming(myBookingsNotifier.value);

  static Future<void> initialize() => _loadFromPrefs();

  static String formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  /// Syncs all bookings into CoachStudioService sessions
  static Future<void> syncBookingsToCoachSessions(List<BookingModel> bookings) async {
    final sessions = <CoachSession>[];
    for (final b in bookings) {
      final isClass = b.bookingType.toLowerCase().contains('class');
      final sessionType = isClass ? 'Group class' : '1-on-1 PT';
      final dateStr = formatDate(b.bookingDate);
      sessions.add(
        CoachSession(
          id: b.id ?? 'sess_${b.bookingDate.millisecondsSinceEpoch}_${b.timeSlot}',
          time: b.timeSlot,
          memberIndex: 0, // Anagh Sanil
          type: sessionType,
          duration: '${b.durationMinutes} min',
          status: b.isCompleted
              ? 'Completed'
              : (b.isCancelled ? 'Cancelled' : 'Scheduled'),
          date: dateStr,
          clientName: 'Anagh Sanil',
          title: b.title,
        ),
      );
    }
    await CoachStudioService.syncSessionsFromBookings(sessions);
  }

  static List<Map<String, dynamic>> exportStateList() {
    return _localBookingsCache.map((b) => b.toJson()).toList();
  }

  static Future<void> importStateList(List<dynamic> list) async {
    try {
      final decoded = list
          .map((item) =>
              BookingModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      _localBookingsCache.clear();
      _localBookingsCache.addAll(decoded);
      myBookingsNotifier.value = List.from(_localBookingsCache);
      await _saveToPrefs();
      await syncBookingsToCoachSessions(decoded);
    } catch (e) {
      debugPrint('BookingService.importStateList error: $e');
    }
  }

  static Future<void> _loadFromPrefs() async {
    if (_hasLoadedFromPrefs) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = (jsonDecode(raw) as List)
            .map((item) => BookingModel.fromJson(item as Map<String, dynamic>))
            .toList();
        _localBookingsCache.clear();
        _localBookingsCache.addAll(decoded);
        await syncBookingsToCoachSessions(decoded);
      }
      _hasLoadedFromPrefs = true;
      GymSyncService.registerModule(
        key: 'bookings',
        exporter: () => {'items': exportStateList()},
        importer: (data) =>
            importStateList(((data as Map)['items'] as List?) ?? []),
      );
      GymSyncService.registerHandler(reloadFromPrefs);
    } catch (e) {
      debugPrint('BookingService._loadFromPrefs notice: $e');
    }
  }

  /// Reload persisted bookings from SharedPreferences
  static Future<void> reloadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_prefKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = (jsonDecode(raw) as List)
            .map((item) => BookingModel.fromJson(item as Map<String, dynamic>))
            .toList();
        _localBookingsCache.clear();
        _localBookingsCache.addAll(decoded);
        myBookingsNotifier.value = List.from(_localBookingsCache);
        // Do NOT invoke syncBookingsToCoachSessions here;
        // reloadFromPrefs is triggered by broadcast events and peer syncs.
      }
    } catch (e) {
      debugPrint('BookingService.reloadFromPrefs notice: $e');
    }
  }

  static Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          jsonEncode(_localBookingsCache.map((b) => b.toJson()).toList());
      await prefs.setString(_prefKey, encoded);
    } catch (e) {
      debugPrint('BookingService._saveToPrefs notice: $e');
    }
  }

  /// Fetch all bookings for the logged-in user
  static Future<List<BookingModel>> fetchMyBookings() async {
    await _loadFromPrefs();
    await reloadFromPrefs();
    myBookingsNotifier.value = List.from(_localBookingsCache);

    final client = _client;
    final user = client?.auth.currentUser;
    if (user == null || client == null) {
      return myBookingsNotifier.value;
    }

    try {
      final response = await client
          .from('bookings')
          .select()
          .eq('user_id', user.id)
          .order('booking_date', ascending: true);

      final remoteList = (response as List)
          .map((item) => BookingModel.fromJson(item as Map<String, dynamic>))
          .toList();

      if (remoteList.isNotEmpty) {
        // Merge remote bookings with local cache without wiping trainer-posted PT sessions
        // or locally completed statuses.
        final byKey = <String, BookingModel>{};
        for (final local in _localBookingsCache) {
          final key = local.id ??
              '${local.title}_${formatDate(local.bookingDate)}_${local.timeSlot}';
          byKey[key] = local;
        }
        for (final remote in remoteList) {
          final key = remote.id ??
              '${remote.title}_${formatDate(remote.bookingDate)}_${remote.timeSlot}';
          final existing = byKey[key];
          if (existing != null && existing.isCompleted && !remote.isCompleted) {
            byKey[key] = remote.copyWith(status: 'completed');
          } else {
            byKey[key] = remote;
          }
        }
        _localBookingsCache
          ..clear()
          ..addAll(byKey.values);
        await _saveToPrefs();
      }

      myBookingsNotifier.value = List.from(_localBookingsCache);
      return myBookingsNotifier.value;
    } catch (e) {
      debugPrint('BookingService.fetchMyBookings notice: $e');
      // If remote table not yet migrated, fallback to local cache
      return myBookingsNotifier.value;
    }
  }

  /// Create a new Class or Personal Training booking
  static Future<bool> createBooking(BookingModel booking) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final bookingDay = DateTime(
      booking.bookingDate.year,
      booking.bookingDate.month,
      booking.bookingDate.day,
    );
    if (bookingDay.isBefore(today)) {
      return false; // Reject bookings on past dates
    }

    await _loadFromPrefs();

    // Assign temporary local id if missing
    final bookingWithId = booking.id != null && booking.id!.isNotEmpty
        ? booking
        : BookingModel(
            id: 'bk_local_${DateTime.now().millisecondsSinceEpoch}',
            userId: booking.userId,
            bookingType: booking.bookingType,
            title: booking.title,
            instructor: booking.instructor,
            bookingDate: booking.bookingDate,
            timeSlot: booking.timeSlot,
            durationMinutes: booking.durationMinutes,
            location: booking.location,
            status: booking.status,
            notes: booking.notes,
            createdAt: DateTime.now(),
          );

    // Save to local cache first
    _localBookingsCache.removeWhere((b) =>
        b.bookingDate.year == bookingWithId.bookingDate.year &&
        b.bookingDate.month == bookingWithId.bookingDate.month &&
        b.bookingDate.day == bookingWithId.bookingDate.day &&
        b.timeSlot == bookingWithId.timeSlot &&
        b.title == bookingWithId.title);
    _localBookingsCache.insert(0, bookingWithId);
    await _saveToPrefs();
    myBookingsNotifier.value = List.from(_localBookingsCache);

    // Synchronize to Trainer / Coach Studio sessions in real-time ONLY if booking is for Coach Georgia
    final attendeeName = UserProfileService.currentProfile.fullName.trim().isNotEmpty
        ? UserProfileService.currentProfile.fullName.trim()
        : 'Member';
    final isClass = bookingWithId.bookingType.toLowerCase().contains('class');
    if (isClass) {
      await GymClassesService.recordClassBooking(
        classTitle: bookingWithId.title,
        memberName: attendeeName,
      );
    }

    final instructorLower = bookingWithId.instructor.toLowerCase();
    final isForCoachGeorgia = instructorLower.contains('georgia') || instructorLower.contains('miller');
    if (isForCoachGeorgia) {
      final sessionType = isClass ? 'Group class' : '1-on-1 PT';
      final dateStr = formatDate(bookingWithId.bookingDate);
      await CoachStudioService.addOrUpdateSession(
        CoachSession(
          id: bookingWithId.id ?? 'sess_${DateTime.now().millisecondsSinceEpoch}',
          time: bookingWithId.timeSlot,
          memberIndex: 0,
          type: sessionType,
          duration: '${bookingWithId.durationMinutes} min',
          status: 'Scheduled',
          date: dateStr,
          clientName: attendeeName,
          title: bookingWithId.title,
          instructor: bookingWithId.instructor,
        ),
        broadcast: false,
      );
    }

    await GymSyncService.broadcast('client_booking_created');

    final client = _client;
    final user = client?.auth.currentUser;
    if (user == null || client == null) return true;

    try {
      final payload = bookingWithId.toJson();
      if (payload['user_id'] == null || (payload['user_id'] as String).isEmpty) {
        payload['user_id'] = user.id;
      }

      await client
          .from('bookings')
          .insert(payload)
          .timeout(const Duration(seconds: 4));
      return true;
    } catch (e) {
      debugPrint('BookingService.createBooking notice: $e');
      // Optimistic local state remains valid
      return true;
    }
  }

  /// Cancel an existing booking
  static Future<bool> cancelBooking(String bookingId) async {
    await _loadFromPrefs();
    final index = _localBookingsCache.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final b = _localBookingsCache[index];
      _localBookingsCache[index] = BookingModel(
        id: b.id,
        userId: b.userId,
        bookingType: b.bookingType,
        title: b.title,
        instructor: b.instructor,
        bookingDate: b.bookingDate,
        timeSlot: b.timeSlot,
        durationMinutes: b.durationMinutes,
        location: b.location,
        status: 'cancelled',
        notes: b.notes,
        createdAt: b.createdAt,
      );
      await _saveToPrefs();
      myBookingsNotifier.value = List.from(_localBookingsCache);
    }

    // Also cancel or remove from Coach Studio sessions
    await CoachStudioService.cancelSession(bookingId);
    await GymSyncService.broadcast('client_booking_cancelled');

    final client = _client;
    final user = client?.auth.currentUser;
    if (user == null || client == null) return true;

    try {
      await client
          .from('bookings')
          .update({'status': 'cancelled'})
          .eq('id', bookingId)
          .eq('user_id', user.id)
          .timeout(const Duration(seconds: 4));
      return true;
    } catch (e) {
      debugPrint('BookingService.cancelBooking notice: $e');
      return true;
    }
  }

  /// Marks a matching client booking as completed when the trainer completes
  /// the session from the Coach Schedule tab.
  static Future<void> markBookingCompleted({
    required String sessionId,
    String? title,
    String? date,
    String? timeSlot,
  }) async {
    await _loadFromPrefs();
    bool updatedAny = false;
    final normTitle = title?.trim().toLowerCase() ?? '';
    final normTime = timeSlot?.trim().toLowerCase() ?? '';

    for (int i = 0; i < _localBookingsCache.length; i++) {
      final b = _localBookingsCache[i];
      if (b.isCancelled || b.isCompleted) continue;
      final idMatch = b.id != null && b.id == sessionId;
      final dateMatch =
          date == null || date.isEmpty || formatDate(b.bookingDate) == date;
      final timeMatch =
          normTime.isEmpty || b.timeSlot.trim().toLowerCase() == normTime;
      final titleMatch =
          normTitle.isEmpty || b.title.trim().toLowerCase() == normTitle;

      if (idMatch || (dateMatch && timeMatch && titleMatch)) {
        _localBookingsCache[i] = b.copyWith(status: 'completed');
        updatedAny = true;
      }
    }

    if (updatedAny) {
      await _saveToPrefs();
      myBookingsNotifier.value = List.from(_localBookingsCache);
      await GymSyncService.broadcast('session_completed');
    }

    final client = _client;
    final user = client?.auth.currentUser;
    if (user == null || client == null) return;
    try {
      await client
          .from('bookings')
          .update({'status': 'completed'})
          .eq('id', sessionId)
          .eq('user_id', user.id)
          .timeout(const Duration(seconds: 4));
    } catch (e) {
      debugPrint('BookingService.markBookingCompleted notice: $e');
    }
  }
}
