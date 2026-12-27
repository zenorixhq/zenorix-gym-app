import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/trainer/data/gym_classes_data.dart';
import 'package:fitnessapp/features/trainer/models/booking_model.dart';
import 'package:fitnessapp/features/trainer/services/booking_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TrainerDetailsScreen extends StatefulWidget {
  final int initialTabIndex;

  const TrainerDetailsScreen({super.key, this.initialTabIndex = 0});

  @override
  State<TrainerDetailsScreen> createState() => _TrainerDetailsScreenState();
}

class _TrainerDetailsScreenState extends State<TrainerDetailsScreen> {
  late int _selectedTabIndex; // 0: Classes, 1: Trainers, 2: My Bookings
  late DateTime _selectedDate;
  String _selectedCategory = 'All types';

  static const List<String> _classCategories = [
    'All types',
    'PT',
    'HIIT',
    'Strength',
    'Yoga',
    'Cycling',
    'Boxing',
  ];

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = widget.initialTabIndex;
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    GymClassesService.initialize();
    BookingService.fetchMyBookings();
  }

  // Centered 7-day strip: past 3 days, today in middle, future 3 days
  List<DateTime> get _weekDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) => today.add(Duration(days: i - 3)));
  }

  Future<void> _pickScheduleDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF443056),
              onPrimary: Colors.white,
              onSurface: Color(0xFF211C2A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  String _shortWeekday(DateTime d) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(d.weekday - 1).clamp(0, 6)];
  }

  String _fullWeekday(DateTime d) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return names[(d.weekday - 1).clamp(0, 6)];
  }

  String _shortMonth(DateTime d) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return names[(d.month - 1).clamp(0, 11)];
  }

  String _formatDateHeading(DateTime d) {
    return '${_fullWeekday(d)}, ${d.day} ${_shortMonth(d)}';
  }

  String _formatModalMeta(DateTime d, GymClassItem item) {
    return '${_shortWeekday(d)}, ${d.day} ${_shortMonth(d)} · ${item.time} · ${item.durationMinutes} min';
  }

  bool _isBooked(GymClassItem item, DateTime date) {
    final active = BookingService.filterMyBookings(BookingService.myBookingsNotifier.value);
    return active.any((b) =>
        b.title.trim().toLowerCase() == item.title.trim().toLowerCase() &&
        b.bookingDate.year == date.year &&
        b.bookingDate.month == date.month &&
        b.bookingDate.day == date.day);
  }

  BookingModel? _getBooking(GymClassItem item, DateTime date) {
    final active = BookingService.filterMyBookings(BookingService.myBookingsNotifier.value);
    try {
      return active.firstWhere((b) =>
          b.title.trim().toLowerCase() == item.title.trim().toLowerCase() &&
          b.bookingDate.year == date.year &&
          b.bookingDate.month == date.month &&
          b.bookingDate.day == date.day);
    } catch (_) {
      return null;
    }
  }

  int _getAvailableSpots(GymClassItem item, DateTime date) {
    final bookedByUser = _isBooked(item, date);
    final count = item.remainingSpots - (bookedByUser ? 1 : 0);
    return count.clamp(0, item.maxCapacity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 18),
                  _buildSegmentedTabNav(),
                  const SizedBox(height: 18),
                  NativeTabSwitcher(
                    tabIndex: _selectedTabIndex,
                    child: _selectedTabIndex == 0
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCalendarStrip(),
                              const SizedBox(height: 18),
                              _buildDateAndFilterBar(),
                              const SizedBox(height: 10),
                              _buildClassesList(),
                            ],
                          )
                        : _selectedTabIndex == 1
                            ? _buildTrainersTab()
                            : _buildMyBookingsTab(),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 1. Header with back button, ClashDisplay title, and "45" brand badge
  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF211C2A),
            size: 20,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Trainers & Classes',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: 'ClashDisplay',
              color: Color(0xFF211C2A),
              letterSpacing: -0.5,
            ),
          ),
        ),
        Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFF292330),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Image.asset(
            'assets/images/unit45_emblem_white.png',
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }

  // 2. Segmented Pill Tab Switcher: Classes, Trainers, My bookings
  Widget _buildSegmentedTabNav() {
    final tabs = ['Classes', 'Trainers', 'My bookings'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E7ED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _selectedTabIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTabIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x14261733),
                            blurRadius: 5,
                            offset: Offset(0, 1),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: isSelected ? 'ClashDisplay' : 'Satoshi',
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFF211C2A)
                          : const Color(0xFF656171),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // 3. Mon to Sun 7-Day Calendar Strip (static strip; past dates disabled for booking)
  Widget _buildCalendarStrip() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Row(
      children: _weekDays.map((day) {
        final isPast = day.isBefore(today);
        final isSelected = day.year == _selectedDate.year &&
            day.month == _selectedDate.month &&
            day.day == _selectedDate.day;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: GestureDetector(
              onTap: () {
                if (isPast) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Older dates cannot be booked.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                setState(() => _selectedDate = day);
              },
              child: Opacity(
                opacity: isPast ? 0.42 : 1.0,
                child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF443056) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF443056)
                        : const Color(0xFFEBE7EF),
                    width: 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF443056).withOpacity(0.22),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _shortWeekday(day),
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Satoshi',
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white.withOpacity(0.85)
                            : const Color(0xFF656171),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color:
                            isSelected ? Colors.white : const Color(0xFF211C2A),
                      ),
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 4. Section Bar below Calendar: Full Date + Calendar Picker + Category Filter Dropdown
  Widget _buildDateAndFilterBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: InkWell(
            onTap: _pickScheduleDate,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _formatDateHeading(_selectedDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: Color(0xFF211C2A),
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.calendar_month_rounded,
                    size: 18,
                    color: Color(0xFF7C3AED),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFDDD7E5)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: Color(0xFF656171),
              ),
              isDense: true,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'Satoshi',
                fontWeight: FontWeight.w600,
                color: Color(0xFF211C2A),
              ),
              items: _classCategories.map((c) {
                return DropdownMenuItem(value: c, child: Text(c));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedCategory = val);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // 5. Classes Tab - List of Class Cards (filtered by _selectedDate & category)
  Widget _buildClassesList() {
    final selectedDateStr =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

    return ValueListenableBuilder<List<GymClassItem>>(
      valueListenable: GymClassesService.classesNotifier,
      builder: (context, allClasses, _) {
        final filtered = allClasses.where((c) {
          if (!GymClassesService.isTodayOrFutureDate(c.scheduledDate)) {
            return false;
          }
          final categoryMatches = _selectedCategory == 'All types' ||
              c.categoryTag.toLowerCase() == _selectedCategory.toLowerCase();
          if (!categoryMatches) return false;
          // Dated sessions posted by trainers appear strictly on their scheduled date.
          if (c.scheduledDate != null && c.scheduledDate!.isNotEmpty) {
            return c.scheduledDate == selectedDateStr;
          }
          return true;
        }).toList();

        if (filtered.isEmpty) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEBF2)),
            ),
            child: Center(
              child: Text(
                'No classes found for "$_selectedCategory"',
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Satoshi',
                  color: Color(0xFF656171),
                ),
              ),
            ),
          );
        }

        return Column(
          children: filtered.map((item) {
            return _buildClassCard(item, _selectedDate);
          }).toList(),
        );
      },
    );
  }

  // Individual Class Card matching reference web app
  Widget _buildClassCard(
    GymClassItem item,
    DateTime date, {
    bool inModal = false,
  }) {
    final isBooked = _isBooked(item, date);
    final spots = _getAvailableSpots(item, date);
    final isLimited = spots <= 3 && spots > 0 && !isBooked;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEEEBF2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () {
            if (inModal) Navigator.pop(context);
            _showClassDetailDialog(context, item, date);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                // Time column
                SizedBox(
                  width: 72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.time,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF211C2A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.durationMinutes} min',
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'Satoshi',
                          color: Color(0xFF656171),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 38,
                  width: 1,
                  color: const Color(0xFFEAE6EF),
                  margin: const EdgeInsets.only(right: 12),
                ),
                // Middle details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF211C2A),
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.instructor,
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'Satoshi',
                          color: Color(0xFF656171),
                        ),
                      ),
                      if (isLimited) ...[
                        const SizedBox(height: 2),
                        Text(
                          '$spots ${spots == 1 ? "spot" : "spots"} left',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Satoshi',
                            color: Color(0xFF9B4B28), // Burnt orange
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Right Action Button
                GestureDetector(
                  onTap: () {
                    if (inModal) Navigator.pop(context);
                    _showClassDetailDialog(context, item, date);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isBooked
                          ? const Color(0xFFD1FAE5) // Soft green
                          : const Color(0xFFEEE7FB), // Soft purple
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isBooked ? 'Booked' : 'Book',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'ClashDisplay',
                        color: isBooked
                            ? const Color(0xFF047857) // Deep emerald
                            : const Color(0xFF6632A9), // Rich purple
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 6. Trainers Tab
  Widget _buildTrainersTab() {
    return ValueListenableBuilder<List<TrainerProfile>>(
      valueListenable: GymClassesService.trainersNotifier,
      builder: (context, trainers, _) {
        if (trainers.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'No coaches available yet.',
                style: TextStyle(
                  fontFamily: 'Satoshi',
                  fontSize: 14,
                  color: Color(0xFF6B6573),
                ),
              ),
            ),
          );
        }
        return Column(
          children: trainers.map((trainer) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFEEEBF2)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: () => _showTrainerRosterDialog(context, trainer, _selectedDate),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    // Circular initials avatar
                    Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: Color(0xFFECE6F4),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          trainer.initials,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'ClashDisplay',
                            color: Color(0xFF623A89),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Trainer info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trainer.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF211C2A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            trainer.specialization,
                            style: const TextStyle(
                              fontSize: 13,
                              fontFamily: 'Satoshi',
                              color: Color(0xFF656171),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // "Message" & "Classes" buttons
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            context.push(
                              AppRoutes.trainerChat,
                              extra: trainer,
                            );
                          },
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: Color(0xFF7C3AED),
                            size: 20,
                          ),
                          tooltip: 'Message ${trainer.shortName}',
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEE7FB),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Classes',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF6632A9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
          }).toList(),
        );
      },
    );
  }

  // 7. My Bookings Tab (Reactive with ValueListenableBuilder)
  Widget _buildMyBookingsTab() {
    return ValueListenableBuilder<List<BookingModel>>(
      valueListenable: BookingService.myBookingsNotifier,
      builder: (context, bookings, _) {
        final active = BookingService.filterMyBookings(bookings);

        if (active.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEBF2)),
            ),
            child: Column(
              children: [
                const Text(
                  'No upcoming bookings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'ClashDisplay',
                    color: Color(0xFF211C2A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your reserved classes will appear here.',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Satoshi',
                    color: Color(0xFF656171),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => setState(() => _selectedTabIndex = 0),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEEE7FB),
                    foregroundColor: const Color(0xFF6632A9),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'Browse classes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Sort active by date
        active.sort((a, b) => a.bookingDate.compareTo(b.bookingDate));

        // Group by day heading
        final Map<String, List<BookingModel>> grouped = {};
        for (final b in active) {
          final key = _formatDateHeading(b.bookingDate);
          grouped.putIfAbsent(key, () => []).add(b);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: grouped.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ClashDisplay',
                      color: Color(0xFF211C2A),
                    ),
                  ),
                ),
                ...entry.value.map((b) => _buildBookingCard(b)),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  // Booking Card in My Bookings
  Widget _buildBookingCard(BookingModel b) {
    // Find corresponding GymClassItem for rich modal data
    GymClassItem? matchedClass;
    try {
      matchedClass = availableGymClasses.firstWhere(
        (c) => c.title.trim().toLowerCase() == b.title.trim().toLowerCase(),
      );
    } catch (_) {
      matchedClass = GymClassItem(
        id: b.id ?? 'bk_item',
        title: b.title,
        instructor: b.instructor,
        category: b.bookingType,
        categoryTag: b.bookingType.toUpperCase(),
        time: b.timeSlot,
        durationMinutes: b.durationMinutes,
        intensity: 'Moderate',
        caloriesBurn: '',
        description: 'Scheduled gym session.',
        availableSlots: [b.timeSlot],
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEEEBF2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => _showClassDetailDialog(context, matchedClass!, b.bookingDate),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.timeSlot,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF211C2A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${b.durationMinutes} min',
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'Satoshi',
                          color: Color(0xFF656171),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 38,
                  width: 1,
                  color: const Color(0xFFEAE6EF),
                  margin: const EdgeInsets.only(right: 12),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.title,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF211C2A),
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        b.instructor,
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'Satoshi',
                          color: Color(0xFF656171),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: b.isCompleted
                        ? const Color(0xFFEDE9FE)
                        : const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (b.isCompleted) ...[
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Color(0xFF683AD1),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        b.isCompleted ? 'Completed' : 'Booked',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: b.isCompleted
                              ? const Color(0xFF683AD1)
                              : const Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 8. Class Detail Modal Dialog
  void _showClassDetailDialog(
    BuildContext context,
    GymClassItem item,
    DateTime date,
  ) {
    bool isSubmitting = false;
    showDialog(
      context: context,
      barrierColor: const Color(0x66211C2A),
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isBooked = _isBooked(item, date);
            final availableSpots = _getAvailableSpots(item, date);

            return Dialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Category tag + Close button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.categoryTag.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'ClashDisplay',
                              color: Color(0xFF6F3ABD),
                              letterSpacing: 0.5,
                            ),
                          ),
                          InkWell(
                            onTap: () => Navigator.pop(dialogCtx),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF0EEF4),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Color(0xFF211C2A),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Title
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'ClashDisplay',
                          color: Color(0xFF211C2A),
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Meta: Wed, 25 Nov · 07:00 · 60 min
                      Text(
                        _formatModalMeta(date, item),
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: 'Satoshi',
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF655E70),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Description
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: 'Satoshi',
                          height: 1.45,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Facts table
                      _buildFactRow('Trainer', item.instructor),
                      _buildFactRow('Intensity', item.intensity),
                      if (item.caloriesBurn.trim().isNotEmpty)
                        _buildFactRow('Estimated burn', item.caloriesBurn),
                      _buildFactRow('Availability', '$availableSpots open'),
                      const SizedBox(height: 20),
                      // Reserve / Cancel CTA (hidden for completed sessions)
                      Builder(
                        builder: (_) {
                          final existing = _getBooking(item, date);
                          final isCompleted = existing?.isCompleted ?? false;
                          if (isCompleted) {
                            return Container(
                              width: double.infinity,
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDE9FE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: Color(0xFF683AD1),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Session Completed',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'ClashDisplay',
                                      color: Color(0xFF683AD1),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: isBooked
                                ? ElevatedButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : () async {
                                            setModalState(() => isSubmitting = true);
                                            try {
                                              if (existing != null && existing.id != null) {
                                                await BookingService.cancelBooking(existing.id!);
                                              }
                                              if (context.mounted) {
                                                Navigator.pop(dialogCtx);
                                                ScaffoldMessenger.of(this.context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text('Reservation cancelled'),
                                                    backgroundColor: Color(0xFFDC2626),
                                                    behavior: SnackBarBehavior.floating,
                                                  ),
                                                );
                                                setState(() {});
                                              }
                                            } finally {
                                              if (dialogCtx.mounted) {
                                                setModalState(() => isSubmitting = false);
                                              }
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFEE2E2),
                                      foregroundColor: const Color(0xFFDC2626),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      'Cancel reservation',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'ClashDisplay',
                                      ),
                                    ),
                                  )
                                : ElevatedButton(
                                onPressed: isSubmitting ||
                                        DateTime(date.year, date.month, date.day).isBefore(
                                          DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
                                        )
                                    ? null
                                    : () async {
                                        setModalState(() => isSubmitting = true);
                                        try {
                                          final newBooking = BookingModel(
                                            id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
                                            userId: 'client_me',
                                            bookingType: item.category.toLowerCase() == 'pt'
                                                ? 'pt'
                                                : 'class',
                                            title: item.title,
                                            instructor: item.instructor,
                                            bookingDate: date,
                                            timeSlot: item.time,
                                            durationMinutes: item.durationMinutes,
                                            location: 'Unit 45 Gym',
                                            status: 'confirmed',
                                          );
                                          await BookingService.createBooking(newBooking);
                                          if (context.mounted) {
                                            Navigator.pop(dialogCtx);
                                            ScaffoldMessenger.of(this.context).showSnackBar(
                                              SnackBar(
                                                content: Text('Spot reserved for ${item.title}!'),
                                                backgroundColor: const Color(0xFF6F3ABD),
                                                behavior: SnackBarBehavior.floating,
                                              ),
                                            );
                                            setState(() {});
                                          }
                                        } finally {
                                          if (dialogCtx.mounted) {
                                            setModalState(() => isSubmitting = false);
                                          }
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6F3ABD),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Reserve spot',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'ClashDisplay',
                                        ),
                                      ),
                              ),
                      );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFactRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFECE9F0), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Satoshi',
              color: Color(0xFF656171),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              fontFamily: 'Satoshi',
              color: Color(0xFF211C2A),
            ),
          ),
        ],
      ),
    );
  }

  // 9. Trainer Roster Modal Dialog
  void _showTrainerRosterDialog(
    BuildContext context,
    TrainerProfile trainer,
    DateTime date,
  ) {
    final trainerClasses = availableGymClasses.where((c) {
      final tName = trainer.name.toLowerCase();
      final cName = c.instructor.toLowerCase();
      return tName.contains(cName) ||
          cName.contains(trainer.shortName.toLowerCase());
    }).toList();

    showDialog(
      context: context,
      barrierColor: const Color(0x66211C2A),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trainer.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'ClashDisplay',
                                color: Color(0xFF211C2A),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _formatDateHeading(date),
                              style: const TextStyle(
                                fontSize: 13,
                                fontFamily: 'Satoshi',
                                color: Color(0xFF655E70),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(dialogCtx),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0EEF4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Color(0xFF211C2A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (trainerClasses.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No classes scheduled for this trainer on this day.',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Satoshi',
                            color: Color(0xFF656171),
                          ),
                        ),
                      ),
                    )
                  else
                    ...trainerClasses.map((item) {
                      return _buildClassCard(item, date, inModal: true);
                    }),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        context.push(
                          AppRoutes.trainerChat,
                          extra: trainer,
                        );
                      },
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                        color: Color(0xFF7C3AED),
                      ),
                      label: Text(
                        'Message ${trainer.shortName}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF7C3AED),
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFDDD6FE), width: 1.2),
                        backgroundColor: const Color(0xFFFAF5FF),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
