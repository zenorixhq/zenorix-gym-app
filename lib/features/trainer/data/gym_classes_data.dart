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
}

const List<TrainerProfile> gymTrainers = [
  TrainerProfile(
    id: 'trainer-georgia',
    name: 'Georgia Miller',
    shortName: 'Georgia',
    role: 'Senior Strength & Conditioning Coach',
    email: 'georgia@unit45gym.com',
    phone: '+91 98765 43210',
    imageUrl:
        'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=600&q=80',
    experience: '6+ years',
    specialization: 'Strength & Hypertrophy',
    trainingFocus: 'Barbell Compound & Glute Hypertrophy',
    certification: 'ACE Certified PT, CSCS',
    rating: 4.9,
    reviewsCount: 142,
    badgeText: 'Strength Specialist',
    bio:
        'Specializing in progressive overload, biomechanics, and sustainable nutrition. Passionate about empowering athletes to shatter PRs safely.',
    availableSlots: [
      '06:30 AM',
      '08:00 AM',
      '10:30 AM',
      '04:30 PM',
      '06:00 PM',
      '07:30 PM',
    ],
  ),
  TrainerProfile(
    id: 'trainer-alex',
    name: 'Alex Rivera',
    shortName: 'Coach Alex',
    role: 'Head of HIIT & Functional Conditioning',
    email: 'alex@unit45gym.com',
    phone: '+91 98765 43211',
    imageUrl:
        'https://images.unsplash.com/photo-1567013127542-490d757e51fc?auto=format&fit=crop&w=600&q=80',
    experience: '8+ years',
    specialization: 'HIIT & Calisthenics',
    trainingFocus: 'VO2 Max, Agility & Core Power',
    certification: 'NSCA-CSCS, EXOS Performance',
    rating: 4.8,
    reviewsCount: 98,
    badgeText: 'HIIT Master',
    bio:
        'Former collegiate track athlete dedicated to torching fat, building relentless stamina, and sharpening athletic reflexes.',
    availableSlots: [
      '07:00 AM',
      '09:00 AM',
      '11:30 AM',
      '05:00 PM',
      '06:30 PM',
    ],
  ),
  TrainerProfile(
    id: 'trainer-elena',
    name: 'Elena Smith',
    shortName: 'Elena',
    role: 'Master Yoga & Joint Mobility Specialist',
    email: 'elena@unit45gym.com',
    phone: '+91 98765 43212',
    imageUrl:
        'https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=600&q=80',
    experience: '7+ years',
    specialization: 'Vinyasa & Mobility',
    trainingFocus: 'Deep Hip Openers, Spine Health & Recovery',
    certification: 'RYT-500 Yoga Alliance, FRC Coach',
    rating: 4.95,
    reviewsCount: 116,
    badgeText: 'Mobility Guru',
    bio:
        'Blending athletic flexibility drills with breathwork to unlock tight joints, reverse desk posture, and accelerate muscle recovery.',
    availableSlots: [
      '06:30 AM',
      '08:30 AM',
      '12:00 PM',
      '06:00 PM',
      '07:30 PM',
    ],
  ),
  TrainerProfile(
    id: 'trainer-marcus',
    name: 'Marcus Vance',
    shortName: 'Coach Marcus',
    role: 'Director of Cardio Endurance & Cycling',
    email: 'marcus@unit45gym.com',
    phone: '+91 98765 43213',
    imageUrl:
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=600&q=80',
    experience: '5+ years',
    specialization: 'Indoor Cycling & Thresholds',
    trainingFocus: 'Heart Rate Zone Training & Lactate Threshold',
    certification: 'NASM-CPT, Schwinn Master Trainer',
    rating: 4.85,
    reviewsCount: 84,
    badgeText: 'Cardio Pro',
    bio:
        'High-energy rhythm riding with simulated mountain climbs and sprint intervals calibrated to your target heart rate zones.',
    availableSlots: [
      '07:30 AM',
      '09:30 AM',
      '04:00 PM',
      '05:30 PM',
      '07:00 PM',
    ],
  ),
];

class GymClassItem {
  final String id;
  final String title;
  final String instructor;
  final String category; // 'PT' or 'Class'
  final String categoryTag; // 'Strength', 'HIIT', 'Yoga', 'Cycling', 'Boxing'
  final int durationMinutes;
  final String intensity;
  final String caloriesBurn;
  final String description;
  final List<String> availableSlots;
  final String imageTag;
  final int maxCapacity;
  final int bookedCount;

  const GymClassItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    this.categoryTag = 'Strength',
    required this.durationMinutes,
    required this.intensity,
    required this.caloriesBurn,
    required this.description,
    required this.availableSlots,
    this.imageTag = 'strength',
    this.maxCapacity = 20,
    this.bookedCount = 12,
  });

  int get remainingSpots => (maxCapacity - bookedCount).clamp(0, maxCapacity);
  bool get isFull => remainingSpots <= 0;
  bool get isFillingFast => remainingSpots <= 4 && remainingSpots > 0;
}

const List<GymClassItem> availableGymClasses = [
  GymClassItem(
    id: 'pt-georgia',
    title: '1-on-1 PT Coaching',
    instructor: 'Georgia Miller',
    category: 'PT',
    categoryTag: 'Strength',
    durationMinutes: 60,
    intensity: 'High',
    caloriesBurn: '450 - 600 kcal',
    description:
        'Personalized strength & hypertrophy workout with Georgia. Form coaching, progressive overload, and tailored recovery.',
    availableSlots: [
      '06:30 AM',
      '08:00 AM',
      '10:30 AM',
      '04:30 PM',
      '06:00 PM',
      '07:30 PM',
    ],
    imageTag: 'pt',
    maxCapacity: 1,
    bookedCount: 0,
  ),
  GymClassItem(
    id: 'hiit-blast',
    title: 'HIIT Metabolic Blast',
    instructor: 'Alex Rivera',
    category: 'Class',
    categoryTag: 'HIIT',
    durationMinutes: 45,
    intensity: 'Very High',
    caloriesBurn: '500 - 650 kcal',
    description:
        'Fast-paced circuit training with plyometrics, kettlebells, and bodyweight intervals to push your VO2 max.',
    availableSlots: [
      '07:00 AM',
      '09:00 AM',
      '05:00 PM',
      '06:30 PM',
    ],
    imageTag: 'hiit',
    maxCapacity: 20,
    bookedCount: 17,
  ),
  GymClassItem(
    id: 'strength-cond',
    title: 'Strength & Conditioning Group',
    instructor: 'Georgia Miller',
    category: 'Class',
    categoryTag: 'Strength',
    durationMinutes: 60,
    intensity: 'High',
    caloriesBurn: '400 - 550 kcal',
    description:
        'Compound barbell movements (squat, bench, deadlift) combined with functional accessory work.',
    availableSlots: [
      '08:00 AM',
      '11:00 AM',
      '05:30 PM',
      '07:00 PM',
    ],
    imageTag: 'strength',
    maxCapacity: 16,
    bookedCount: 14,
  ),
  GymClassItem(
    id: 'power-yoga',
    title: 'Power Yoga & Deep Mobility',
    instructor: 'Elena Smith',
    category: 'Class',
    categoryTag: 'Yoga',
    durationMinutes: 60,
    intensity: 'Moderate',
    caloriesBurn: '250 - 350 kcal',
    description:
        'Athletic Vinyasa flow focusing on joint mobility, hip openers, hamstring flexibility, and mental calm.',
    availableSlots: [
      '06:30 AM',
      '08:30 AM',
      '06:00 PM',
    ],
    imageTag: 'yoga',
    maxCapacity: 24,
    bookedCount: 22,
  ),
  GymClassItem(
    id: 'spin-cycle',
    title: 'Spin & Cardio Cycling',
    instructor: 'Marcus Vance',
    category: 'Class',
    categoryTag: 'Cycling',
    durationMinutes: 45,
    intensity: 'High',
    caloriesBurn: '450 - 600 kcal',
    description:
        'Rhythmic indoor cycling with climb simulations, sprint intervals, and cardio endurance beats.',
    availableSlots: [
      '07:30 AM',
      '09:30 AM',
      '05:00 PM',
      '06:30 PM',
    ],
    imageTag: 'spin',
    maxCapacity: 25,
    bookedCount: 21,
  ),
  GymClassItem(
    id: 'boxing-agility',
    title: 'Boxing & Functional Agility',
    instructor: 'Georgia Miller',
    category: 'Class',
    categoryTag: 'Boxing',
    durationMinutes: 50,
    intensity: 'High',
    caloriesBurn: '480 - 620 kcal',
    description:
        'Punching combinations on heavy bags, jump rope footwork, reaction drills, and rotational core work.',
    availableSlots: [
      '08:00 AM',
      '10:00 AM',
      '06:00 PM',
      '07:30 PM',
    ],
    imageTag: 'boxing',
    maxCapacity: 18,
    bookedCount: 11,
  ),
];
