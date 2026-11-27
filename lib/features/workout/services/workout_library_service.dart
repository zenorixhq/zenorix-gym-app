import 'package:fitnessapp/features/trainer/models/coach_studio_models.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutLibraryService {
  static const String _bookmarkKey = 'unit45_bookmarked_workouts';

  static final ValueNotifier<Set<String>> bookmarkedIdsNotifier =
      ValueNotifier<Set<String>>({});

  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList(_bookmarkKey) ?? [];
      bookmarkedIdsNotifier.value = savedList.toSet();
    } catch (e) {
      debugPrint('Error loading bookmarked workouts: $e');
    }
  }

  static Future<void> toggleBookmark(String workoutId) async {
    final current = Set<String>.from(bookmarkedIdsNotifier.value);
    if (current.contains(workoutId)) {
      current.remove(workoutId);
    } else {
      current.add(workoutId);
    }
    bookmarkedIdsNotifier.value = current;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_bookmarkKey, current.toList());
    } catch (e) {
      debugPrint('Error saving bookmarked workouts: $e');
    }
  }

  static bool isBookmarked(String workoutId) {
    return bookmarkedIdsNotifier.value.contains(workoutId);
  }

  // ===================== EXERCISES MASTER REPOSITORY =====================

  static const WorkoutExercise benchPress = WorkoutExercise(
    title: 'Bench Press',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '10 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '60 kg Recommended',
    primaryMuscle: 'Pectoralis Major',
    secondaryMuscles: ['Anterior Deltoids', 'Triceps Brachii'],
    equipment: 'Olympic Barbell & Flat Bench',
    difficulty: 'Intermediate',
    category: 'Chest',
    restSeconds: 90,
    setupSteps: [
      'Lie flat on the bench with your eyes aligned beneath the racked bar.',
      'Plant your feet firmly on the ground, squeeze shoulder blades back and down into the pad.',
      'Grip the bar slightly wider than shoulder-width with a secure, thumb-wrapped grip.',
    ],
    executionSteps: [
      'Unrack the barbell with locked arms, stabilizing it directly over your upper chest.',
      'Lower the bar with control in a gentle arc down to your lower sternum/nipple line.',
      'Touch your chest gently without bouncing, pause for 0.5s, then press up explosively.',
      'Lock out at the top while keeping shoulder blades retracted against the bench.',
    ],
    commonMistakes: [
      'Bouncing the bar violently off the ribcage or sternum.',
      'Flaring elbows outward at a 90-degree angle, risking shoulder impingement.',
      'Lifting your hips and lower glutes off the bench to assist the lift.',
    ],
    proTip: 'Tuck your elbows to roughly 45 degrees relative to your torso for the best leverage and chest recruitment.',
  );

  static const WorkoutExercise inclineDumbbellPress = WorkoutExercise(
    title: 'Incline Dumbbell Press',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '12 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '22 kg Recommended',
    primaryMuscle: 'Clavicular Head (Upper Chest)',
    secondaryMuscles: ['Anterior Deltoids', 'Triceps Brachii'],
    equipment: 'Adjustable Bench & Dumbbells',
    difficulty: 'Intermediate',
    category: 'Chest',
    restSeconds: 60,
    setupSteps: [
      'Set an incline bench between 30 and 45 degrees angle.',
      'Sit back holding dumbbells upright on your thighs.',
      'Kick the dumbbells up with your knees one at a time as you lean back onto the pad.',
    ],
    executionSteps: [
      'Hold the dumbbells at chest height with palms angled slightly inward (semi-pronated).',
      'Press dumbbells upwards along a slight curve until arms are fully extended above the upper chest.',
      'Squeeze your upper pectorals at the peak contraction for 1 second.',
      'Lower the dumbbells slowly over 3 seconds until you feel a deep stretch in the upper chest.',
    ],
    commonMistakes: [
      'Setting the bench too steep (>45 degrees), which turns the exercise into a shoulder press.',
      'Clanking the dumbbells violently together at the top of the movement.',
    ],
    proTip: 'Focus on driving your biceps inward toward your collarbone rather than just pushing the weights up.',
  );

  static const WorkoutExercise chestFly = WorkoutExercise(
    title: 'Chest Fly',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '15 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '14 kg Recommended',
    primaryMuscle: 'Pectoralis Major (Sternal Head)',
    secondaryMuscles: ['Anterior Deltoids'],
    equipment: 'Flat Bench & Dumbbells / Cable',
    difficulty: 'Beginner',
    category: 'Chest',
    restSeconds: 60,
    setupSteps: [
      'Lie flat on a bench holding dumbbells above your chest with palms facing each other.',
      'Maintain a slight, fixed bend in your elbows (approx 15-20 degrees).',
    ],
    executionSteps: [
      'Inhale and lower the weights out in a wide hugging arc until a full pectoral stretch is felt.',
      'Keep the elbow angle frozen throughout the entire movement.',
      'Exhale and bring the weights back together over your chest, squeezing your pecs hard.',
    ],
    commonMistakes: [
      'Bending elbows excessively during the descent, turning the fly into a standard press.',
      'Lowering the weights too far below bench level, over-stressing the rotator cuff.',
    ],
    proTip: 'Imagine hugging a massive tree trunk to maintain the correct curvature of your arms.',
  );

  static const WorkoutExercise pecDeckFly = WorkoutExercise(
    title: 'Pec Deck Fly',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '12 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '45 kg Recommended',
    primaryMuscle: 'Inner Pectoralis Major',
    secondaryMuscles: ['Anterior Deltoids'],
    equipment: 'Pec Deck / Butterfly Machine',
    difficulty: 'Beginner',
    category: 'Chest',
    restSeconds: 60,
    setupSteps: [
      'Adjust seat height so handles or elbow pads line up with mid-chest.',
      'Sit with your back flat against the pad and feet grounded.',
    ],
    executionSteps: [
      'Grip the handles and bring them smoothly together in front of your chest.',
      'Pause and flex your chest hard for 1 full second at peak contraction.',
      'Return slowly under complete muscular control until you feel a comfortable stretch.',
    ],
    commonMistakes: [
      'Allowing the weight stack to slam down at the end of each repetition.',
      'Shrugging shoulders up toward ears, taking tension off the pectorals.',
    ],
    proTip: 'Lead with your elbows and keep your chest puffed out tall to isolate the sternal fibers.',
  );

  static const WorkoutExercise lateralRaise = WorkoutExercise(
    title: 'Dumbbell Lateral Raise',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '15 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '10 kg Recommended',
    primaryMuscle: 'Lateral Deltoids (Side Shoulders)',
    secondaryMuscles: ['Upper Trapezius', 'Anterior Deltoids'],
    equipment: 'Dumbbells',
    difficulty: 'Beginner',
    category: 'Shoulders',
    restSeconds: 45,
    setupSteps: [
      'Stand with feet shoulder-width apart, knees slightly soft.',
      'Hold dumbbells at your sides with palms facing your thighs, chest up and core braced.',
    ],
    executionSteps: [
      'Raise the dumbbells outward to the sides, leading with your elbows.',
      'Lift until arms are parallel to the floor (shoulder level).',
      'Pause briefly at the top, then lower under a slow 2-second tempo.',
    ],
    commonMistakes: [
      'Using swinging momentum from the lower back and knees to jerk the weight up.',
      'Raising hands significantly higher than elbows.',
    ],
    proTip: 'Tilt pinkies slightly upward at the apex, like pouring from a pitcher, to isolate the side delts.',
  );

  // Back exercises
  static const WorkoutExercise deadlift = WorkoutExercise(
    title: 'Barbell Deadlift',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '6 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '100 kg Recommended',
    primaryMuscle: 'Erector Spinae & Posterior Chain',
    secondaryMuscles: ['Hamstrings', 'Glutes', 'Lats', 'Trapezius', 'Forearms'],
    equipment: 'Olympic Barbell & Bumper Plates',
    difficulty: 'Advanced',
    category: 'Back',
    restSeconds: 120,
    setupSteps: [
      'Stand with feet hip-width apart, barbell cutting across mid-foot.',
      'Hinge at hips, grip bar just outside knees with double-overhand or mixed grip.',
      'Drop hips, pull chest through arms, pull slack out of the bar, brace core tightly.',
    ],
    executionSteps: [
      'Drive through the floor with your legs, keeping the bar sliding against your shins.',
      'Once past knees, push hips forward into full lockout standing tall.',
      'Lower the bar by hinging at the hips first, maintaining a flat neutral spine.',
    ],
    commonMistakes: [
      'Rounding the lumbar spine under heavy loads.',
      'Hyperextending backward at the top lockout position.',
      'Allowing the barbell to drift away from the legs.',
    ],
    proTip: 'Think of the deadlift as pushing the floor away with your legs rather than pulling with your arms.',
  );

  static const WorkoutExercise latPulldown = WorkoutExercise(
    title: 'Lat Pulldown',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '10 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '55 kg Recommended',
    primaryMuscle: 'Latissimus Dorsi',
    secondaryMuscles: ['Biceps Brachii', 'Rhomboids', 'Posterior Deltoids'],
    equipment: 'Lat Pulldown Cable Machine',
    difficulty: 'Beginner',
    category: 'Back',
    restSeconds: 60,
    setupSteps: [
      'Secure thigh pads so knees are anchored firmly.',
      'Grip the wide bar slightly wider than shoulder-width with an overhand grip.',
      'Sit down tall, leaning back slightly (10-15 degrees), chest elevated.',
    ],
    executionSteps: [
      'Retract scapula downward and pull the bar smoothly down to your upper chest.',
      'Squeeze lats hard at the bottom with elbows driven down and back.',
      'Control the ascent all the way up until arms are fully stretched overhead.',
    ],
    commonMistakes: [
      'Swinging torso excessively backward to use momentum.',
      'Pulling the bar behind the neck, placing extreme stress on cervical spine.',
    ],
    proTip: 'Focus on pulling through your elbows rather than gripping the bar too tightly with your hands.',
  );

  static const WorkoutExercise seatedCableRow = WorkoutExercise(
    title: 'Seated Cable Row',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '12 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '50 kg Recommended',
    primaryMuscle: 'Rhomboids & Mid-Trapezius',
    secondaryMuscles: ['Latissimus Dorsi', 'Biceps Brachii', 'Erector Spinae'],
    equipment: 'Low Row Cable Machine & V-Grip Handle',
    difficulty: 'Intermediate',
    category: 'Back',
    restSeconds: 60,
    setupSteps: [
      'Sit on the bench, place feet on footrests with knees slightly bent.',
      'Grip the V-handle, sit upright with spine neutral and shoulders relaxed.',
    ],
    executionSteps: [
      'Pull the handle into your lower abdomen while driving elbows back.',
      'Pinch your shoulder blades tightly together and hold for 1 second.',
      'Slowly release the weight forward, feeling a stretch in your upper back without hunching.',
    ],
    commonMistakes: [
      'Rocking back and forth from the lower back.',
      'Shrugging shoulders into ears instead of pulling low.',
    ],
    proTip: 'Keep your chest pushed forward and shoulders packed down throughout the set.',
  );

  // Legs exercises
  static const WorkoutExercise barbellSquat = WorkoutExercise(
    title: 'Barbell Back Squat',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '8 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '85 kg Recommended',
    primaryMuscle: 'Quadriceps Femoris',
    secondaryMuscles: ['Gluteus Maximus', 'Hamstrings', 'Adductors', 'Core'],
    equipment: 'Squat Rack & Olympic Barbell',
    difficulty: 'Advanced',
    category: 'Legs',
    restSeconds: 120,
    setupSteps: [
      'Step under bar, resting it across upper traps (high bar) or rear delts (low bar).',
      'Unrack, take two controlled steps back into shoulder-width stance, toes angled 15-30 degrees out.',
      'Take a deep belly breath and brace your core 360 degrees.',
    ],
    executionSteps: [
      'Hinge at hips and bend knees simultaneously, tracking knees over toes.',
      'Descend until thighs are at least parallel to the floor.',
      'Drive powerfully out of the hole, keeping chest tall and knees tracking wide.',
    ],
    commonMistakes: [
      'Knees caving inward (valgus collapse) on the ascent.',
      'Heels lifting off the ground, shifting weight to toes.',
    ],
    proTip: 'Screw your feet into the floor like corkscrews to create external hip torque and stability.',
  );

  static const WorkoutExercise romanianDeadlift = WorkoutExercise(
    title: 'Romanian Deadlift (RDL)',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '10 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '60 kg Recommended',
    primaryMuscle: 'Hamstrings',
    secondaryMuscles: ['Gluteus Maximus', 'Erector Spinae'],
    equipment: 'Barbell or Heavy Dumbbells',
    difficulty: 'Intermediate',
    category: 'Legs',
    restSeconds: 90,
    setupSteps: [
      'Hold the bar at hip height with an overhand grip, feet hip-width apart.',
      'Keep knees softly unlocked (15 degrees bend) but rigid in place.',
    ],
    executionSteps: [
      'Push your hips straight backward like shutting a car door behind you.',
      'Lower the bar along your thighs until you feel a deep hamstring stretch (mid-shin).',
      'Drive hips forward and squeeze glutes hard to return to standing.',
    ],
    commonMistakes: [
      'Bending knees into a regular squat, removing tension from hamstrings.',
      'Rounding the lower back to reach lower than mobility permits.',
    ],
    proTip: 'The movement is horizontal (hips moving backward) rather than vertical (bar moving down).',
  );

  static const WorkoutExercise legExtension = WorkoutExercise(
    title: 'Seated Leg Extension',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '15 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '40 kg Recommended',
    primaryMuscle: 'Rectus Femoris & Vastus Lateralis',
    secondaryMuscles: ['Vastus Medialis (Teardrop)'],
    equipment: 'Leg Extension Machine',
    difficulty: 'Beginner',
    category: 'Legs',
    restSeconds: 60,
    setupSteps: [
      'Adjust backrest so knee joints align precisely with the machine pivot axis.',
      'Position lower leg pad just above the ankle joint.',
    ],
    executionSteps: [
      'Grip the side handles tightly to lock hips down into the seat.',
      'Extend legs upward until knees are almost fully straight.',
      'Squeeze quadriceps hard at the peak for 1 second, then lower under 3-second control.',
    ],
    commonMistakes: [
      'Kicking the weight up with jerky momentum.',
      'Lifting glutes off the seat during the top contraction.',
    ],
    proTip: 'Point your toes slightly outward to hit the inner teardrop muscle (vastus medialis).',
  );

  // Arms exercises
  static const WorkoutExercise barbellCurl = WorkoutExercise(
    title: 'Barbell Bicep Curl',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '12 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '25 kg Recommended',
    primaryMuscle: 'Biceps Brachii',
    secondaryMuscles: ['Brachialis', 'Brachioradialis'],
    equipment: 'Straight Barbell or EZ-Bar',
    difficulty: 'Beginner',
    category: 'Arms',
    restSeconds: 60,
    setupSteps: [
      'Stand tall with feet shoulder-width apart, holding barbell with underhand grip.',
      'Elbows tucked tight against ribs, core braced.',
    ],
    executionSteps: [
      'Curl the barbell upward toward shoulders keeping elbows pinned in place.',
      'Peak flex your biceps at the top for 1 count.',
      'Lower bar with complete eccentric control until arms are fully straightened.',
    ],
    commonMistakes: [
      'Swinging torso back and forth to generate momentum.',
      'Drifting elbows forward, transferring load to anterior deltoids.',
    ],
    proTip: 'Squeeze the bar as hard as possible to recruit maximum motor units through irradiation.',
  );

  static const WorkoutExercise tricepPushdown = WorkoutExercise(
    title: 'Cable Tricep Pushdown',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '15 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '25 kg Recommended',
    primaryMuscle: 'Triceps Lateral & Medial Head',
    secondaryMuscles: ['Anconeus'],
    equipment: 'Cable Machine & Straight Bar or Rope',
    difficulty: 'Beginner',
    category: 'Arms',
    restSeconds: 60,
    setupSteps: [
      'Attach bar or rope to high pulley. Stand with a slight forward torso lean.',
      'Pin elbows firmly at your side ribs at a 90-degree angle.',
    ],
    executionSteps: [
      'Push the cable down until elbows are fully locked out and triceps are contracted.',
      'If using rope, spread the ends outward at the bottom of the movement.',
      'Allow hands to rise back to chest height while elbows remain glued to your sides.',
    ],
    commonMistakes: [
      'Letting elbows flare outward or drift forward during the set.',
      'Using bodyweight momentum to press down.',
    ],
    proTip: 'Lock the elbows as hinges; the only joint moving should be the elbow joint.',
  );

  // Core exercises
  static const WorkoutExercise hangingLegRaise = WorkoutExercise(
    title: 'Hanging Leg Raise',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '15 Reps',
    sets: 'Set 1/3',
    recommendedWeight: 'Bodyweight',
    primaryMuscle: 'Lower Rectus Abdominis',
    secondaryMuscles: ['Iliopsoas (Hip Flexors)', 'Obliques', 'Forearms'],
    equipment: 'Pull-Up Bar',
    difficulty: 'Intermediate',
    category: 'Core',
    restSeconds: 60,
    setupSteps: [
      'Hang from a pull-up bar with an overhand grip, shoulders engaged.',
      'Keep legs straight and feet together, eliminating body swing.',
    ],
    executionSteps: [
      'Engage your abs and curl your pelvis upward as you raise legs to 90 degrees.',
      'For maximum abdominal activation, curl legs higher toward chest level.',
      'Lower legs slowly with zero swinging momentum.',
    ],
    commonMistakes: [
      'Swinging body back and forth like a pendulum.',
      'Only flexing hip flexors without actually curling the pelvis upward.',
    ],
    proTip: 'Think about tilting your belt buckle up toward your sternum on each rep.',
  );

  // HIIT exercises
  static const WorkoutExercise kettlebellSwing = WorkoutExercise(
    title: 'Kettlebell Russian Swing',
    image: 'assets/images/workout/exercise_card_image.png',
    reps: '20 Reps',
    sets: 'Set 1/3',
    recommendedWeight: '20 kg Recommended',
    primaryMuscle: 'Posterior Chain (Glutes & Hamstrings)',
    secondaryMuscles: ['Core', 'Lats', 'Cardiovascular System'],
    equipment: 'Cast Iron Kettlebell',
    difficulty: 'Intermediate',
    category: 'HIIT',
    restSeconds: 45,
    setupSteps: [
      'Stand with feet slightly wider than shoulder-width, kettlebell on floor 1 foot ahead.',
      'Hinge back, grab handle with both hands, tip bell back toward you.',
    ],
    executionSteps: [
      'Hike the kettlebell between your legs like a football center snap.',
      'Snap your hips forward explosively, standing tall and projecting the bell to chest height.',
      'Let the bell freefall back into the hip hinge without squatting.',
    ],
    commonMistakes: [
      'Squatting the weight up with knees instead of snapping the hips.',
      'Lifting the kettlebell with shoulder muscles rather than hip thrust power.',
    ],
    proTip: 'Your arms are merely ropes; 100% of the propulsion power comes from the glute snap.',
  );

  // ===================== COMPLETE WORKOUT PROGRAMS =====================

  static final List<WorkoutProgram> programs = [
    WorkoutProgram(
      id: 'chest_shoulders_blast',
      title: 'Chest & Shoulders Hypertrophy',
      subtitle: 'Upper Body Pushing Power & V-Taper',
      category: 'Chest',
      difficulty: 'Intermediate',
      durationMinutes: 50,
      estimatedCalories: 245,
      imageBanner: 'assets/images/workout/workout_detail_screen_banner.png',
      description:
          'A powerhouse push day routine engineered to build thick pectoral density and broad, 3D deltoids with progressive overload mechanics.',
      tags: ['Hypertrophy', 'Chest', 'Shoulders', 'Push Day'],
      exercises: const [
        benchPress,
        inclineDumbbellPress,
        chestFly,
        pecDeckFly,
        lateralRaise,
      ],
    ),
    WorkoutProgram(
      id: 'back_biceps_power',
      title: 'Back & Biceps Power Pull',
      subtitle: 'V-Taper Width & Posterior Dominance',
      category: 'Back',
      difficulty: 'Advanced',
      durationMinutes: 55,
      estimatedCalories: 380,
      imageBanner: 'assets/images/workout/workout_library_card_image.png',
      description:
          'Comprehensive pulling routine starting with foundational heavy deadlifts followed by vertical and horizontal rowing to sculpt complete back thickness and arm size.',
      tags: ['Pull Day', 'Back', 'Biceps', 'Strength'],
      exercises: const [
        deadlift,
        latPulldown,
        seatedCableRow,
        barbellCurl,
      ],
    ),
    WorkoutProgram(
      id: 'quad_glute_overload',
      title: 'Leg Day: Quad & Glute Hypertrophy',
      subtitle: 'Complete Lower Body Foundation',
      category: 'Legs',
      difficulty: 'Advanced',
      durationMinutes: 60,
      estimatedCalories: 490,
      imageBanner: 'assets/images/workout/workout_detail_screen_banner.png',
      description:
          'High-intensity lower body blast featuring heavy back squats, Romanian deadlifts for posterior chain stretch, and targeted isolation for quadriceps.',
      tags: ['Leg Day', 'Quads', 'Glutes', 'Hamstrings'],
      exercises: const [
        barbellSquat,
        romanianDeadlift,
        legExtension,
      ],
    ),
    WorkoutProgram(
      id: 'shoulder_trap_sculpt',
      title: 'Shoulder Boulder & Trap Sculpt',
      subtitle: 'Deltoid Width & 3D Cap Shoulders',
      category: 'Shoulders',
      difficulty: 'Intermediate',
      durationMinutes: 45,
      estimatedCalories: 260,
      imageBanner: 'assets/images/workout/workout_library_card_image.png',
      description:
          'Target all three deltoid heads (anterior, lateral, and posterior) along with upper traps for a broad, aesthetic athletic silhouette.',
      tags: ['Deltoids', 'Traps', 'Shoulders', 'Aesthetics'],
      exercises: const [
        lateralRaise,
        inclineDumbbellPress,
        pecDeckFly,
      ],
    ),
    WorkoutProgram(
      id: 'armageddon_pump',
      title: 'Armageddon: Biceps & Triceps Blast',
      subtitle: 'Upper Arm Super-pump Protocol',
      category: 'Arms',
      difficulty: 'Intermediate',
      durationMinutes: 40,
      estimatedCalories: 230,
      imageBanner: 'assets/images/workout/workout_detail_screen_banner.png',
      description:
          'Agonist-antagonist arm routine alternating between heavy tricep pushdowns and precision bicep curls to maximize sleeve-stretching muscular pumps.',
      tags: ['Arms', 'Biceps', 'Triceps', 'Pump'],
      exercises: const [
        barbellCurl,
        tricepPushdown,
        benchPress,
      ],
    ),
    WorkoutProgram(
      id: 'core_abs_shred',
      title: 'Core & Abs Shred Protocol',
      subtitle: 'Midsection Stability & Definition',
      category: 'Core',
      difficulty: 'Beginner',
      durationMinutes: 25,
      estimatedCalories: 175,
      imageBanner: 'assets/images/workout/workout_library_card_image.png',
      description:
          'Direct core isolation targeting lower abs, obliques, and rotational spine stability without aggravating the lumbar spine.',
      tags: ['Abs', 'Core', 'Six Pack', 'Stability'],
      exercises: const [
        hangingLegRaise,
        kettlebellSwing,
      ],
    ),
    WorkoutProgram(
      id: 'full_body_hiit',
      title: 'Full Body Functional HIIT',
      subtitle: 'High Intensity Calorie Incinerator',
      category: 'HIIT',
      difficulty: 'Advanced',
      durationMinutes: 35,
      estimatedCalories: 420,
      imageBanner: 'assets/images/workout/workout_detail_screen_banner.png',
      description:
          'Full-body metabolic conditioning circuit combining kettlebell power swings, compound strength movements, and rapid interval pacing for maximum cardiovascular burn.',
      tags: ['HIIT', 'Full Body', 'Cardio', 'Fat Loss'],
      exercises: const [
        kettlebellSwing,
        barbellSquat,
        deadlift,
        benchPress,
      ],
    ),
  ];

  static WorkoutProgram get defaultWorkout => programs.first;

  static WorkoutProgram getProgramById(String id) {
    if (id.isEmpty) return defaultWorkout;
    for (final p in programs) {
      if (p.id == id) return p;
    }
    final clean = id.toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ').trim();
    for (final p in programs) {
      final pClean = p.id.toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ');
      final titleClean = p.title.toLowerCase();
      if (pClean.contains(clean) ||
          clean.contains(pClean) ||
          titleClean.contains(clean) ||
          clean.contains(titleClean)) {
        return p;
      }
    }
    return defaultWorkout;
  }

  static WorkoutProgram programFromCoachPlan(CoachWorkoutPlan plan) {
    WorkoutProgram? matchedTemplate;
    final clean = plan.title.trim().toLowerCase();
    for (final p in programs) {
      if (p.title.trim().toLowerCase() == clean ||
          p.title.toLowerCase().contains(clean) ||
          clean.contains(p.title.toLowerCase())) {
        matchedTemplate = p;
        break;
      }
    }

    final exercises = plan.exercises.map((ce) {
      final (defSets, defReps) = CoachStudioService.resolveDefaultSetsRepsForExercise(
        ce.name,
        explicitTarget: ce.target,
      );

      final hasWeight = ce.weight.isNotEmpty && ce.weight.toLowerCase() != 'bodyweight';
      final resolvedWeight = hasWeight
          ? (ce.weight.toLowerCase().contains('kg') ? ce.weight : '${ce.weight} kg Recommended')
          : (CoachStudioService.resolveDefaultWeightForExercise(ce.name) != 'Bodyweight'
              ? '${CoachStudioService.resolveDefaultWeightForExercise(ce.name)} kg Recommended'
              : 'Bodyweight');

      final found = allExercises.firstWhere(
        (e) =>
            e.title.toLowerCase().trim() == ce.name.toLowerCase().trim() ||
            e.title.toLowerCase().contains(ce.name.toLowerCase()) ||
            ce.name.toLowerCase().contains(e.title.toLowerCase()),
        orElse: () => WorkoutExercise(
          title: ce.name,
          image: 'assets/images/workout/exercise_card_image.png',
          sets: '$defSets Sets',
          reps: '$defReps Reps',
          recommendedWeight: resolvedWeight,
          primaryMuscle: plan.category,
          equipment: 'Gym Equipment',
          difficulty: 'Intermediate',
          category: 'Coach Prescribed',
          proTip: ce.cue.isNotEmpty
              ? ce.cue
              : 'Maintain controlled tempo and strict form.',
        ),
      );

      return found.copyWith(
        sets: '$defSets Sets',
        reps: '$defReps Reps',
        recommendedWeight: resolvedWeight,
        category: 'Coach Prescribed',
        proTip: ce.cue.isNotEmpty ? ce.cue : found.proTip,
      );
    }).toList();

    return WorkoutProgram(
      id: matchedTemplate?.id ?? 'coach_${plan.title.toLowerCase().replaceAll(RegExp(r'\s+'), '_')}',
      title: plan.title,
      subtitle: matchedTemplate?.subtitle ?? 'Coach Georgia Assigned Protocol',
      category: plan.category.isNotEmpty ? plan.category : (matchedTemplate?.category ?? 'Strength'),
      difficulty: matchedTemplate?.difficulty ?? 'Custom',
      durationMinutes: int.tryParse(plan.duration.split(' ').first) ?? (matchedTemplate?.durationMinutes ?? 45),
      estimatedCalories: matchedTemplate?.estimatedCalories ?? 320,
      imageBanner: matchedTemplate?.imageBanner ?? 'assets/images/workout/workout_detail_screen_banner.png',
      description: plan.title.isNotEmpty
          ? 'Custom training routine assigned and tailored for you by Coach Georgia.'
          : (matchedTemplate?.description ?? 'Personalized training protocol.'),
      tags: ['Coach Georgia', plan.category, 'Personalized'],
      exercises: exercises.isNotEmpty ? exercises : (matchedTemplate?.exercises ?? defaultWorkout.exercises),
    );
  }

  static List<WorkoutExercise> get allExercises {
    final Map<String, WorkoutExercise> map = {};
    for (final program in programs) {
      for (final ex in program.exercises) {
        map[ex.title] = ex;
      }
    }
    return map.values.toList();
  }

  static List<WorkoutProgram> searchPrograms({
    String query = '',
    String? category,
    String? difficulty,
    bool onlyBookmarked = false,
  }) {
    final cleanQuery = query.trim().toLowerCase();
    final bookmarkedSet = bookmarkedIdsNotifier.value;

    return programs.where((p) {
      if (onlyBookmarked && !bookmarkedSet.contains(p.id)) {
        return false;
      }
      if (category != null &&
          category != 'All' &&
          p.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (difficulty != null &&
          difficulty != 'All' &&
          p.difficulty.toLowerCase() != difficulty.toLowerCase()) {
        return false;
      }
      if (cleanQuery.isNotEmpty) {
        final matchesTitle = p.title.toLowerCase().contains(cleanQuery);
        final matchesSubtitle = p.subtitle.toLowerCase().contains(cleanQuery);
        final matchesTags =
            p.tags.any((t) => t.toLowerCase().contains(cleanQuery));
        final matchesExercise =
            p.exercises.any((e) => e.title.toLowerCase().contains(cleanQuery));
        return matchesTitle ||
            matchesSubtitle ||
            matchesTags ||
            matchesExercise;
      }
      return true;
    }).toList();
  }

  static List<WorkoutExercise> searchExercises({
    String query = '',
    String? category,
    String? equipment,
  }) {
    final cleanQuery = query.trim().toLowerCase();
    return allExercises.where((e) {
      if (category != null &&
          category != 'All' &&
          e.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (equipment != null &&
          equipment != 'All' &&
          !e.equipment.toLowerCase().contains(equipment.toLowerCase())) {
        return false;
      }
      if (cleanQuery.isNotEmpty) {
        final matchesTitle = e.title.toLowerCase().contains(cleanQuery);
        final matchesMuscle =
            e.primaryMuscle.toLowerCase().contains(cleanQuery);
        final matchesCategory = e.category.toLowerCase().contains(cleanQuery);
        return matchesTitle || matchesMuscle || matchesCategory;
      }
      return true;
    }).toList();
  }
}
