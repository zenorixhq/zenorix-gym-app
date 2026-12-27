class TrainerProfile {
  final String id;
  final String name;
  final String shortName;
  final String role;
  final String email;
  final String phone;
  final String imageUrl;
  final String experience;
  final String specialization;
  final String trainingFocus;
  final String certification;
  final double rating;
  final int reviewsCount;
  final List<String> availableSlots;
  final String bio;
  final String badgeText;

  const TrainerProfile({
    required this.id,
    required this.name,
    required this.shortName,
    required this.role,
    required this.email,
    required this.phone,
    required this.imageUrl,
    required this.experience,
    required this.specialization,
    required this.trainingFocus,
    required this.certification,
    required this.rating,
    required this.reviewsCount,
    required this.availableSlots,
    required this.bio,
    required this.badgeText,
  });

  String get initials => name
      .split(' ')
      .where((p) => p.isNotEmpty)
      .map((p) => p[0])
      .take(2)
      .join('')
      .toUpperCase();
}

const List<TrainerProfile> gymTrainers = [];

class GymClassItem {
  final String id;
  final String title;
  final String instructor;
  final String category; // 'PT' or 'Class'
  final String categoryTag; // 'PT', 'Strength', 'HIIT', 'Yoga', 'Cycling', 'Boxing'
  final String time;
  final int durationMinutes;
  final String intensity;
  final String caloriesBurn;
  final String description;
  final List<String> availableSlots;
  final String imageTag;
  final int maxCapacity;
  final int bookedCount;
  /// Optional YYYY-MM-DD date for trainer-posted one-off sessions.
  /// Null indicates a recurring daily class available on every calendar day.
  final String? scheduledDate;

  const GymClassItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    this.categoryTag = 'Strength',
    this.time = '08:00',
    required this.durationMinutes,
    required this.intensity,
    required this.caloriesBurn,
    required this.description,
    required this.availableSlots,
    this.imageTag = 'strength',
    this.maxCapacity = 20,
    this.bookedCount = 12,
    this.scheduledDate,
  });

  int get remainingSpots => (maxCapacity - bookedCount).clamp(0, maxCapacity);
  bool get isFull => remainingSpots <= 0;
  bool get isFillingFast => remainingSpots <= 3 && remainingSpots > 0;
}

const List<GymClassItem> availableGymClasses = [
  GymClassItem(
    id: 'pt-georgia',
    title: '1-on-1 PT Coaching',
    instructor: 'Georgia Miller',
    category: 'PT',
    categoryTag: 'PT',
    time: '07:00',
    durationMinutes: 60,
    intensity: 'High',
    caloriesBurn: '450–600 kcal',
    description:
        'Personalized strength and hypertrophy work with individual form coaching.',
    availableSlots: ['07:00'],
    imageTag: 'pt',
    maxCapacity: 2,
    bookedCount: 1, // 1 spot left
  ),
  GymClassItem(
    id: 'hiit-blast',
    title: 'HIIT Metabolic Blast',
    instructor: 'Alex Rivera',
    category: 'Class',
    categoryTag: 'HIIT',
    time: '08:00',
    durationMinutes: 45,
    intensity: 'Very high',
    caloriesBurn: '500–650 kcal',
    description:
        'A circuit of plyometrics, kettlebells and bodyweight intervals.',
    availableSlots: ['08:00'],
    imageTag: 'hiit',
    maxCapacity: 10,
    bookedCount: 7, // 3 spots left
  ),
  GymClassItem(
    id: 'strength-cond',
    title: 'Strength & Conditioning',
    instructor: 'Georgia Miller',
    category: 'Class',
    categoryTag: 'Strength',
    time: '10:00',
    durationMinutes: 60,
    intensity: 'High',
    caloriesBurn: '400–550 kcal',
    description:
        'Practice compound barbell lifts followed by conditioning work.',
    availableSlots: ['10:00'],
    imageTag: 'strength',
    maxCapacity: 12,
    bookedCount: 4, // 8 open
  ),
  GymClassItem(
    id: 'midday-flow',
    title: 'Midday Flow',
    instructor: 'Maya Nair',
    category: 'Class',
    categoryTag: 'Yoga',
    time: '12:30',
    durationMinutes: 45,
    intensity: 'Low',
    caloriesBurn: '',
    description:
        'Move through a sequence of poses with guided breathwork.',
    availableSlots: ['12:30'],
    imageTag: 'yoga',
    maxCapacity: 15,
    bookedCount: 6, // 9 open
  ),
  GymClassItem(
    id: 'ride-club',
    title: 'Ride Club',
    instructor: 'Alex Rivera',
    category: 'Class',
    categoryTag: 'Cycling',
    time: '17:00',
    durationMinutes: 45,
    intensity: 'High',
    caloriesBurn: '',
    description:
        'A coached indoor ride with climbs and recovery intervals.',
    availableSlots: ['17:00'],
    imageTag: 'spin',
    maxCapacity: 16,
    bookedCount: 10, // 6 open
  ),
  GymClassItem(
    id: 'boxing-basics',
    title: 'Boxing Basics',
    instructor: 'Alex Rivera',
    category: 'Class',
    categoryTag: 'Boxing',
    time: '18:30',
    durationMinutes: 50,
    intensity: 'Moderate',
    caloriesBurn: '',
    description:
        'Work on footwork, combinations and pad drills.',
    availableSlots: ['18:30'],
    imageTag: 'boxing',
    maxCapacity: 14,
    bookedCount: 9, // 5 open
  ),
];
