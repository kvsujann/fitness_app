import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DailyStatsModel {
  final String id;          // yyyy-MM-dd
  final String userId;
  final DateTime date;
  final int steps;
  final double caloriesBurned;
  final double waterIntake;      // litres
  final double sleepHours;
  final double weight;           // kg (can be 0 if not logged)
  final int heartRate;           // bpm
  final double activeMinutes;
  final List<String> completedWorkoutIds;

  const DailyStatsModel({
    required this.id,
    required this.userId,
    required this.date,
    this.steps = 0,
    this.caloriesBurned = 0,
    this.waterIntake = 0,
    this.sleepHours = 0,
    this.weight = 0,
    this.heartRate = 0,
    this.activeMinutes = 0,
    this.completedWorkoutIds = const [],
  });

  static String dateToId(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static DailyStatsModel empty(String userId, DateTime date) => DailyStatsModel(
        id: dateToId(date),
        userId: userId,
        date: date,
      );

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'userId': userId,
        'date': Timestamp.fromDate(date),
        'steps': steps,
        'caloriesBurned': caloriesBurned,
        'waterIntake': waterIntake,
        'sleepHours': sleepHours,
        'weight': weight,
        'heartRate': heartRate,
        'activeMinutes': activeMinutes,
        'completedWorkoutIds': completedWorkoutIds,
      };

  factory DailyStatsModel.fromFirestore(Map<String, dynamic> map) =>
      DailyStatsModel(
        id: map['id'] as String? ?? '',
        userId: map['userId'] as String? ?? '',
        date: map['date'] != null
            ? (map['date'] as Timestamp).toDate()
            : DateTime.now(),
        steps: (map['steps'] as num?)?.toInt() ?? 0,
        caloriesBurned: (map['caloriesBurned'] as num?)?.toDouble() ?? 0,
        waterIntake: (map['waterIntake'] as num?)?.toDouble() ?? 0,
        sleepHours: (map['sleepHours'] as num?)?.toDouble() ?? 0,
        weight: (map['weight'] as num?)?.toDouble() ?? 0,
        heartRate: (map['heartRate'] as num?)?.toInt() ?? 0,
        activeMinutes: (map['activeMinutes'] as num?)?.toDouble() ?? 0,
        completedWorkoutIds: List<String>.from(
            map['completedWorkoutIds'] as List? ?? []),
      );

  DailyStatsModel copyWith({
    int? steps,
    double? caloriesBurned,
    double? waterIntake,
    double? sleepHours,
    double? weight,
    int? heartRate,
    double? activeMinutes,
    List<String>? completedWorkoutIds,
  }) =>
      DailyStatsModel(
        id: id,
        userId: userId,
        date: date,
        steps: steps ?? this.steps,
        caloriesBurned: caloriesBurned ?? this.caloriesBurned,
        waterIntake: waterIntake ?? this.waterIntake,
        sleepHours: sleepHours ?? this.sleepHours,
        weight: weight ?? this.weight,
        heartRate: heartRate ?? this.heartRate,
        activeMinutes: activeMinutes ?? this.activeMinutes,
        completedWorkoutIds: completedWorkoutIds ?? this.completedWorkoutIds,
      );
}
