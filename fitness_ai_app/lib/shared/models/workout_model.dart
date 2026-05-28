import 'package:cloud_firestore/cloud_firestore.dart';

class ExerciseModel {
  final String name;
  final String? sets;
  final String? reps;
  final String? duration;
  final String emoji;
  final int estimatedCalories;
  bool isCompleted;

  ExerciseModel({
    required this.name,
    this.sets,
    this.reps,
    this.duration,
    this.emoji = '💪',
    this.estimatedCalories = 20,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'sets': sets,
        'reps': reps,
        'duration': duration,
        'emoji': emoji,
        'estimatedCalories': estimatedCalories,
        'isCompleted': isCompleted,
      };

  factory ExerciseModel.fromMap(Map<String, dynamic> m) => ExerciseModel(
        name: m['name'] as String? ?? '',
        sets: m['sets'] as String?,
        reps: m['reps'] as String?,
        duration: m['duration'] as String?,
        emoji: m['emoji'] as String? ?? '💪',
        estimatedCalories: (m['estimatedCalories'] as num?)?.toInt() ?? 20,
        isCompleted: m['isCompleted'] as bool? ?? false,
      );
}

class WorkoutModel {
  final String id;
  final String name;
  final String category;  // hiit / strength / yoga / cardio / stretch
  final int durationMinutes;
  final double estimatedCalories;
  final String difficulty; // easy / medium / hard
  final List<ExerciseModel> exercises;
  final bool isAiGenerated;
  final String emoji;

  const WorkoutModel({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.difficulty,
    required this.exercises,
    this.isAiGenerated = false,
    this.emoji = '🏋️',
  });

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'name': name,
        'category': category,
        'durationMinutes': durationMinutes,
        'estimatedCalories': estimatedCalories,
        'difficulty': difficulty,
        'exercises': exercises.map((e) => e.toMap()).toList(),
        'isAiGenerated': isAiGenerated,
        'emoji': emoji,
      };

  factory WorkoutModel.fromFirestore(Map<String, dynamic> m) => WorkoutModel(
        id: m['id'] as String? ?? '',
        name: m['name'] as String? ?? '',
        category: m['category'] as String? ?? 'strength',
        durationMinutes: (m['durationMinutes'] as num?)?.toInt() ?? 30,
        estimatedCalories: (m['estimatedCalories'] as num?)?.toDouble() ?? 200,
        difficulty: m['difficulty'] as String? ?? 'medium',
        exercises: (m['exercises'] as List? ?? [])
            .map((e) => ExerciseModel.fromMap(e as Map<String, dynamic>))
            .toList(),
        isAiGenerated: m['isAiGenerated'] as bool? ?? false,
        emoji: m['emoji'] as String? ?? '🏋️',
      );
}

class WorkoutHistoryModel {
  final String id;
  final String userId;
  final String workoutName;
  final String category;
  final int durationMinutes;
  final double caloriesBurned;
  final String difficulty;
  final DateTime completedAt;
  final bool isAiGenerated;
  final List<ExerciseModel> exercises;

  const WorkoutHistoryModel({
    required this.id,
    required this.userId,
    required this.workoutName,
    required this.category,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.difficulty,
    required this.completedAt,
    this.isAiGenerated = false,
    this.exercises = const [],
  });

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'userId': userId,
        'workoutName': workoutName,
        'category': category,
        'durationMinutes': durationMinutes,
        'caloriesBurned': caloriesBurned,
        'difficulty': difficulty,
        'completedAt': Timestamp.fromDate(completedAt),
        'isAiGenerated': isAiGenerated,
        'exercises': exercises.map((e) => e.toMap()).toList(),
      };

  factory WorkoutHistoryModel.fromFirestore(Map<String, dynamic> m) =>
      WorkoutHistoryModel(
        id: m['id'] as String? ?? '',
        userId: m['userId'] as String? ?? '',
        workoutName: m['workoutName'] as String? ?? '',
        category: m['category'] as String? ?? '',
        durationMinutes: (m['durationMinutes'] as num?)?.toInt() ?? 0,
        caloriesBurned: (m['caloriesBurned'] as num?)?.toDouble() ?? 0,
        difficulty: m['difficulty'] as String? ?? 'medium',
        completedAt: m['completedAt'] != null
            ? (m['completedAt'] as Timestamp).toDate()
            : DateTime.now(),
        isAiGenerated: m['isAiGenerated'] as bool? ?? false,
        exercises: (m['exercises'] as List? ?? [])
            .map((e) => ExerciseModel.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
}

// ── Built-in workout catalog ──────────────────────────────────────────────────
final List<WorkoutModel> kBuiltInWorkouts = [
  WorkoutModel(
    id: 'hiit_morning',
    name: 'Morning HIIT',
    category: 'hiit',
    durationMinutes: 25,
    estimatedCalories: 280,
    difficulty: 'medium',
    emoji: '⚡',
    exercises: [
      ExerciseModel(name: 'Jumping Jacks', sets: '3', reps: '30', emoji: '🏃', estimatedCalories: 15),
      ExerciseModel(name: 'Burpees', sets: '3', reps: '15', emoji: '💥', estimatedCalories: 45),
      ExerciseModel(name: 'High Knees', duration: '1 min', emoji: '🦵', estimatedCalories: 20),
      ExerciseModel(name: 'Mountain Climbers', sets: '3', reps: '20', emoji: '🧗', estimatedCalories: 30),
      ExerciseModel(name: 'Jump Squats', sets: '3', reps: '15', emoji: '⬆️', estimatedCalories: 35),
    ],
  ),
  WorkoutModel(
    id: 'strength_full',
    name: 'Full Body Strength',
    category: 'strength',
    durationMinutes: 45,
    estimatedCalories: 420,
    difficulty: 'hard',
    emoji: '💪',
    exercises: [
      ExerciseModel(name: 'Push-ups', sets: '4', reps: '20', emoji: '💪', estimatedCalories: 30),
      ExerciseModel(name: 'Squats', sets: '4', reps: '25', emoji: '🦵', estimatedCalories: 35),
      ExerciseModel(name: 'Pull-ups', sets: '3', reps: '10', emoji: '🏋️', estimatedCalories: 40),
      ExerciseModel(name: 'Deadlift', sets: '3', reps: '12', emoji: '🔥', estimatedCalories: 50),
      ExerciseModel(name: 'Plank', duration: '3 x 1 min', emoji: '🧘', estimatedCalories: 20),
    ],
  ),
  WorkoutModel(
    id: 'yoga_morning',
    name: 'Morning Yoga Flow',
    category: 'yoga',
    durationMinutes: 30,
    estimatedCalories: 120,
    difficulty: 'easy',
    emoji: '🧘',
    exercises: [
      ExerciseModel(name: 'Sun Salutation', sets: '5', reps: 'flows', emoji: '☀️', estimatedCalories: 20),
      ExerciseModel(name: 'Warrior I & II', duration: '3 min each side', emoji: '⚔️', estimatedCalories: 15),
      ExerciseModel(name: 'Downward Dog', duration: '2 min', emoji: '🐕', estimatedCalories: 10),
      ExerciseModel(name: 'Child\'s Pose', duration: '2 min', emoji: '🙇', estimatedCalories: 5),
      ExerciseModel(name: 'Savasana', duration: '5 min', emoji: '😌', estimatedCalories: 5),
    ],
  ),
  WorkoutModel(
    id: 'cardio_run',
    name: 'Steady State Cardio',
    category: 'cardio',
    durationMinutes: 40,
    estimatedCalories: 350,
    difficulty: 'medium',
    emoji: '🏃',
    exercises: [
      ExerciseModel(name: '5-min Warm-up Walk', duration: '5 min', emoji: '🚶', estimatedCalories: 20),
      ExerciseModel(name: 'Jogging', duration: '25 min', emoji: '🏃', estimatedCalories: 250),
      ExerciseModel(name: '5-min Sprint Intervals', duration: '5 min', emoji: '⚡', estimatedCalories: 60),
      ExerciseModel(name: 'Cool-down Walk', duration: '5 min', emoji: '🌬️', estimatedCalories: 20),
    ],
  ),
  WorkoutModel(
    id: 'core_blast',
    name: 'Core Blast',
    category: 'strength',
    durationMinutes: 20,
    estimatedCalories: 180,
    difficulty: 'medium',
    emoji: '🎯',
    exercises: [
      ExerciseModel(name: 'Crunches', sets: '3', reps: '25', emoji: '💥', estimatedCalories: 20),
      ExerciseModel(name: 'Bicycle Crunches', sets: '3', reps: '20 each', emoji: '🚴', estimatedCalories: 25),
      ExerciseModel(name: 'Leg Raises', sets: '3', reps: '15', emoji: '🦵', estimatedCalories: 20),
      ExerciseModel(name: 'Russian Twists', sets: '3', reps: '20', emoji: '🔄', estimatedCalories: 20),
      ExerciseModel(name: 'Plank', duration: '3 x 1 min', emoji: '🧘', estimatedCalories: 15),
    ],
  ),
];
