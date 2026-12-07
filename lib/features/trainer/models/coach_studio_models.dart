class CoachExercise {
  final String name;
  final String target;
  final String cue;
  final String weight;

  const CoachExercise({
    required this.name,
    required this.target,
    this.cue = '',
    this.weight = '',
  });

  factory CoachExercise.fromJson(Map<String, dynamic> json) {
    return CoachExercise(
      name: json['name'] as String? ?? '',
      target: json['target'] as String? ?? '',
      cue: json['cue'] as String? ?? '',
      weight: json['weight'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'target': target,
        'cue': cue,
        'weight': weight,
      };

  CoachExercise copyWith({
    String? name,
    String? target,
    String? cue,
    String? weight,
  }) {
    return CoachExercise(
      name: name ?? this.name,
      target: target ?? this.target,
      cue: cue ?? this.cue,
      weight: weight ?? this.weight,
    );
  }
}

class CoachWorkoutPlan {
  final String title;
  final String category;
  final String duration;
  final List<CoachExercise> exercises;

  const CoachWorkoutPlan({
    required this.title,
    this.category = 'Strength',
    this.duration = '45 min',
    required this.exercises,
  });

  factory CoachWorkoutPlan.fromJson(Map<String, dynamic> json) {
    return CoachWorkoutPlan(
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Strength',
      duration: json['duration'] as String? ?? '45 min',
      exercises: (json['exercises'] as List? ?? [])
          .map((e) => CoachExercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'duration': duration,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };
}

class CoachSession {
  final String id;
  final String time;
  final int memberIndex;
  final String type; // '1-on-1 PT' or 'Group class'
  final String duration;
  final String status; // 'Scheduled', 'In progress', 'Completed'
  final CoachWorkoutPlan? customPlan;
  final String date; // YYYY-MM-DD
  final String clientName;
  final String title;
  final String? instructor;

  const CoachSession({
    required this.id,
    required this.time,
    required this.memberIndex,
    required this.type,
    required this.duration,
    this.status = 'Scheduled',
    this.customPlan,
    this.date = '',
    this.clientName = '',
    this.title = '',
    this.instructor,
  });

  bool get isCompleted => status == 'Completed';
  bool get isInProgress => status == 'In progress';
  bool get isScheduled => status == 'Scheduled';

  CoachSession copyWith({
    String? id,
    String? status,
    CoachWorkoutPlan? customPlan,
    bool clearCustomPlan = false,
    String? date,
    String? clientName,
    String? title,
    String? instructor,
  }) {
    return CoachSession(
      id: id ?? this.id,
      time: time,
      memberIndex: memberIndex,
      type: type,
      duration: duration,
      status: status ?? this.status,
      customPlan: clearCustomPlan ? null : (customPlan ?? this.customPlan),
      date: date ?? this.date,
      clientName: clientName ?? this.clientName,
      title: title ?? this.title,
      instructor: instructor ?? this.instructor,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'memberIndex': memberIndex,
        'type': type,
        'duration': duration,
        'status': status,
        if (customPlan != null) 'customPlan': customPlan!.toJson(),
        if (date.isNotEmpty) 'date': date,
        if (clientName.isNotEmpty) 'clientName': clientName,
        if (title.isNotEmpty) 'title': title,
        if (instructor != null && instructor!.isNotEmpty) 'instructor': instructor,
      };

  factory CoachSession.fromJson(Map<String, dynamic> json) {
    return CoachSession(
      id: json['id'] as String? ?? 'session_0',
      time: json['time'] as String? ?? '09:00',
      memberIndex: json['memberIndex'] as int? ?? 0,
      type: json['type'] as String? ?? '1-on-1 PT',
      duration: json['duration'] as String? ?? '45 min',
      status: json['status'] as String? ?? 'Scheduled',
      customPlan: json['customPlan'] != null
          ? CoachWorkoutPlan.fromJson(Map<String, dynamic>.from(json['customPlan'] as Map))
          : null,
      date: json['date'] as String? ?? '',
      clientName: json['clientName'] as String? ?? '',
      title: json['title'] as String? ?? '',
      instructor: json['instructor'] as String?,
    );
  }
}

class CoachUpcomingWorkout {
  final String name;
  final String date;
  final String sets;
  final String reps;
  final String weight; // kg or 'Bodyweight'
  final bool isCoachPrescribed;

  const CoachUpcomingWorkout({
    required this.name,
    required this.date,
    required this.sets,
    required this.reps,
    required this.weight,
    this.isCoachPrescribed = true,
  });

  CoachUpcomingWorkout copyWith({
    String? name,
    String? date,
    String? sets,
    String? reps,
    String? weight,
    bool? isCoachPrescribed,
  }) {
    return CoachUpcomingWorkout(
      name: name ?? this.name,
      date: date ?? this.date,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      isCoachPrescribed: isCoachPrescribed ?? this.isCoachPrescribed,
    );
  }

  factory CoachUpcomingWorkout.fromJson(Map<String, dynamic> json) {
    return CoachUpcomingWorkout(
      name: json['name'] as String? ?? '',
      date: json['date'] as String? ?? '',
      sets: '${json['sets'] ?? '3'}',
      reps: '${json['reps'] ?? '10'}',
      weight: '${json['weight'] ?? ''}',
      isCoachPrescribed: json['isCoachPrescribed'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'date': date,
        'sets': sets,
        'reps': reps,
        'weight': weight,
        'isCoachPrescribed': isCoachPrescribed,
      };
}

class CoachDietPlan {
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final double waterLiters;
  final String notes;

  const CoachDietPlan({
    this.calories = 2200,
    this.protein = 165,
    this.carbs = 220,
    this.fat = 65,
    this.waterLiters = 3.5,
    this.notes = 'Focus on high-protein breakfast and intra-workout hydration.',
  });

  factory CoachDietPlan.fromJson(Map<String, dynamic> json) {
    return CoachDietPlan(
      calories: json['calories'] as int? ?? 2200,
      protein: json['protein'] as int? ?? 165,
      carbs: json['carbs'] as int? ?? 220,
      fat: json['fat'] as int? ?? 65,
      waterLiters: (json['waterLiters'] as num?)?.toDouble() ?? 3.5,
      notes: json['notes'] as String? ?? 'Focus on high-protein meals.',
    );
  }

  Map<String, dynamic> toJson() => {
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'waterLiters': waterLiters,
        'notes': notes,
      };

  CoachDietPlan copyWith({
    int? calories,
    int? protein,
    int? carbs,
    int? fat,
    double? waterLiters,
    String? notes,
  }) {
    return CoachDietPlan(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      waterLiters: waterLiters ?? this.waterLiters,
      notes: notes ?? this.notes,
    );
  }
}

class CoachPayoutItem {
  final String month;
  final int amount;
  final String status;
  final String referenceNumber;
  final String date;

  const CoachPayoutItem({
    required this.month,
    required this.amount,
    required this.status,
    required this.referenceNumber,
    required this.date,
  });
}

class CoachMember {
  final int id;
  final String name;
  final String initials;
  final String avatarUrl;
  final String goal;
  final bool isPTClient;
  final int assignedPlanIndex;
  final String? assignedProgramId;
  final CoachWorkoutPlan? customPlan;
  final CoachDietPlan assignedDietPlan;
  final List<String> tags;
  final int bodyFat;
  final int muscleMass;
  final String note;
  final List<CoachUpcomingWorkout> upcomingWorkouts;
  final List<Map<String, dynamic>> loggedWorkouts;
  final String subscriptionTier; // 'Elite 1-on-1 PT', 'Pro Coaching', 'Basic Member'
  final String trainingFocus; // 'Strength & Hypertrophy', 'Fat Loss & Shred', 'Mobility & Rehab', 'Endurance & Cardio'
  final String gymBranch; // 'Unit 45 • Vyttila, Kochi' or 'Unit 45 • M.G. Road, Kochi'

  const CoachMember({
    required this.id,
    required this.name,
    required this.initials,
    this.avatarUrl = '',
    required this.goal,
    this.isPTClient = true,
    this.assignedPlanIndex = 0,
    this.assignedProgramId,
    this.customPlan,
    this.assignedDietPlan = const CoachDietPlan(),
    this.tags = const ['1-on-1 PT', 'Fat Loss'],
    required this.bodyFat,
    required this.muscleMass,
    this.note = '',
    this.upcomingWorkouts = const [],
    this.loggedWorkouts = const [],
    this.subscriptionTier = 'Elite 1-on-1 PT',
    this.trainingFocus = 'Strength & Hypertrophy',
    this.gymBranch = 'Unit 45 • Vyttila, Kochi',
  });

  CoachMember copyWith({
    bool? isPTClient,
    int? assignedPlanIndex,
    String? assignedProgramId,
    bool clearAssignedProgramId = false,
    CoachWorkoutPlan? customPlan,
    bool clearCustomPlan = false,
    CoachDietPlan? assignedDietPlan,
    List<String>? tags,
    String? note,
    List<CoachUpcomingWorkout>? upcomingWorkouts,
    List<Map<String, dynamic>>? loggedWorkouts,
    String? subscriptionTier,
    String? trainingFocus,
    String? gymBranch,
  }) {
    return CoachMember(
      id: id,
      name: name,
      initials: initials,
      goal: goal,
      isPTClient: isPTClient ?? this.isPTClient,
      assignedPlanIndex: assignedPlanIndex ?? this.assignedPlanIndex,
      assignedProgramId: clearAssignedProgramId ? null : (assignedProgramId ?? this.assignedProgramId),
      customPlan: clearCustomPlan ? null : (customPlan ?? this.customPlan),
      assignedDietPlan: assignedDietPlan ?? this.assignedDietPlan,
      tags: tags ?? this.tags,
      bodyFat: bodyFat,
      muscleMass: muscleMass,
      note: note ?? this.note,
      upcomingWorkouts: upcomingWorkouts ?? this.upcomingWorkouts,
      loggedWorkouts: loggedWorkouts ?? this.loggedWorkouts,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      trainingFocus: trainingFocus ?? this.trainingFocus,
      gymBranch: gymBranch ?? this.gymBranch,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'initials': initials,
        'goal': goal,
        'isPTClient': isPTClient,
        'assignedPlanIndex': assignedPlanIndex,
        if (assignedProgramId != null) 'assignedProgramId': assignedProgramId,
        if (customPlan != null) 'customPlan': customPlan!.toJson(),
        'assignedDietPlan': assignedDietPlan.toJson(),
        'tags': tags,
        'bodyFat': bodyFat,
        'muscleMass': muscleMass,
        'note': note,
        'upcomingWorkouts': upcomingWorkouts.map((w) => w.toJson()).toList(),
        'loggedWorkouts': loggedWorkouts,
        'subscriptionTier': subscriptionTier,
        'trainingFocus': trainingFocus,
        'gymBranch': gymBranch,
      };

  factory CoachMember.fromJson(Map<String, dynamic> json) {
    return CoachMember(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      initials: json['initials'] as String? ?? 'M',
      goal: json['goal'] as String? ?? '',
      isPTClient: json['isPTClient'] as bool? ?? true,
      assignedPlanIndex: json['assignedPlanIndex'] as int? ?? 0,
      assignedProgramId: json['assignedProgramId'] as String?,
      customPlan: json['customPlan'] != null
          ? CoachWorkoutPlan.fromJson(Map<String, dynamic>.from(json['customPlan'] as Map))
          : null,
      assignedDietPlan: json['assignedDietPlan'] != null
          ? CoachDietPlan.fromJson(Map<String, dynamic>.from(json['assignedDietPlan'] as Map))
          : const CoachDietPlan(),
      tags: (json['tags'] as List?)?.map((t) => t.toString()).toList() ??
          (json['isPTClient'] == false ? const ['Group Class', 'At-Risk'] : const ['1-on-1 PT', 'Fat Loss']),
      bodyFat: json['bodyFat'] as int? ?? 25,
      muscleMass: json['muscleMass'] as int? ?? 30,
      note: json['note'] as String? ?? '',
      upcomingWorkouts: (json['upcomingWorkouts'] as List? ?? [])
          .map((w) => CoachUpcomingWorkout.fromJson(Map<String, dynamic>.from(w as Map)))
          .toList(),
      loggedWorkouts: (json['loggedWorkouts'] as List? ?? [])
          .map((l) => Map<String, dynamic>.from(l as Map))
          .toList(),
      subscriptionTier: json['subscriptionTier'] as String? ??
          (json['isPTClient'] == false ? 'Basic Member' : 'Elite 1-on-1 PT'),
      trainingFocus: json['trainingFocus'] as String? ??
          (json['goal'] as String? ?? 'Strength & Hypertrophy'),
      gymBranch: json['gymBranch'] as String? ?? 'Unit 45 • Vyttila, Kochi',
    );
  }
}

class CoachWorkoutCollection {
  final String name;
  final String group;
  final String imageUrl;
  final List<String> exercises;

  const CoachWorkoutCollection({
    required this.name,
    required this.group,
    required this.imageUrl,
    required this.exercises,
  });
}
