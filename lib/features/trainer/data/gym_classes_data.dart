class GymClassItem {
  final String id;
  final String title;
  final String instructor;
  final String category; // 'PT' or 'Class'
  final int durationMinutes;
  final String intensity;
  final String caloriesBurn;
  final String description;
  final List<String> availableSlots;
  final String imageTag;

  const GymClassItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    required this.durationMinutes,
    required this.intensity,
    required this.caloriesBurn,
    required this.description,
    required this.availableSlots,
    this.imageTag = 'strength',
  });
}

const List<GymClassItem> availableGymClasses = [
  GymClassItem(
    id: 'pt-georgia',
    title: '1-on-1 PT Coaching',
    instructor: 'Georgia',
    category: 'PT',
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
  ),
  GymClassItem(
    id: 'hiit-blast',
    title: 'HIIT Metabolic Blast',
    instructor: 'Coach Alex',
    category: 'Class',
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
  ),
  GymClassItem(
    id: 'strength-cond',
    title: 'Strength & Conditioning Group',
    instructor: 'Georgia',
    category: 'Class',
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
  ),
  GymClassItem(
    id: 'power-yoga',
    title: 'Power Yoga & Deep Mobility',
    instructor: 'Elena Smith',
    category: 'Class',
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
  ),
  GymClassItem(
    id: 'spin-cycle',
    title: 'Spin & Cardio Cycling',
    instructor: 'Coach Marcus',
    category: 'Class',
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
  ),
  GymClassItem(
    id: 'boxing-agility',
    title: 'Boxing & Functional Agility',
    instructor: 'Georgia',
    category: 'Class',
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
  ),
];
