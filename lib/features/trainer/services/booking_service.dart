import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Reactive list of the user's active bookings
  static final ValueNotifier<List<BookingModel>> myBookingsNotifier =
      ValueNotifier<List<BookingModel>>([]);

  /// Local fallback cache in case Supabase table is not yet created
  static final List<BookingModel> _localBookingsCache = [];

  static List<BookingModel> get activeBookings =>
      myBookingsNotifier.value.where((b) => b.isConfirmed).toList();

  /// Fetch all bookings for the logged-in user
  static Future<List<BookingModel>> fetchMyBookings() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      myBookingsNotifier.value = List.from(_localBookingsCache);
      return myBookingsNotifier.value;
    }

    try {
      final response = await _client
          .from('bookings')
          .select()
          .eq('user_id', user.id)
          .order('booking_date', ascending: true);

      final remoteList = (response as List)
          .map((item) => BookingModel.fromJson(item as Map<String, dynamic>))
          .toList();

      myBookingsNotifier.value = remoteList;
      return remoteList;
    } catch (e) {
      debugPrint('BookingService.fetchMyBookings notice: $e');
      // If remote table not yet migrated, fallback to local cache
      myBookingsNotifier.value = List.from(_localBookingsCache);
      return myBookingsNotifier.value;
    }
  }

  /// Create a new Class or Personal Training booking
  static Future<bool> createBooking(BookingModel booking) async {
    final user = _client.auth.currentUser;

    // Save to local cache first
    _localBookingsCache.removeWhere((b) =>
        b.bookingDate.year == booking.bookingDate.year &&
        b.bookingDate.month == booking.bookingDate.month &&
        b.bookingDate.day == booking.bookingDate.day &&
        b.timeSlot == booking.timeSlot &&
        b.title == booking.title);
    _localBookingsCache.insert(0, booking);
    myBookingsNotifier.value = List.from(_localBookingsCache);

    if (user == null) return true;

    try {
      final payload = booking.toJson();
      if (payload['user_id'] == null || (payload['user_id'] as String).isEmpty) {
        payload['user_id'] = user.id;
      }

      await _client.from('bookings').insert(payload);
      await fetchMyBookings();
      return true;
    } catch (e) {
      debugPrint('BookingService.createBooking notice: $e');
      // Optimistic local state remains valid
      return true;
    }
  }

  /// Cancel an existing booking
  static Future<bool> cancelBooking(String bookingId) async {
    _localBookingsCache.removeWhere((b) => b.id == bookingId);
    myBookingsNotifier.value = myBookingsNotifier.value
        .map((b) => b.id == bookingId ? BookingModel(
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
            ) : b)
        .toList();

    final user = _client.auth.currentUser;
    if (user == null) return true;

    try {
      await _client
          .from('bookings')
          .update({'status': 'cancelled'})
          .eq('id', bookingId)
          .eq('user_id', user.id);
      await fetchMyBookings();
      return true;
    } catch (e) {
      debugPrint('BookingService.cancelBooking notice: $e');
      return true;
    }
  }
}
