import 'package:cloud_firestore/cloud_firestore.dart';
import 'workout_plan_model.dart';

class ChatMessageModel {
  final String id;
  final String userId;
  final String text;
  final bool isAI;
  final DateTime timestamp;

  /// Non-null when this AI message contains a generated workout plan.
  final Map<String, dynamic>? workoutPlanData;

  const ChatMessageModel({
    required this.id,
    required this.userId,
    required this.text,
    required this.isAI,
    required this.timestamp,
    this.workoutPlanData,
  });

  bool get hasWorkoutPlan => workoutPlanData != null;

  WorkoutPlanModel? get workoutPlan =>
      workoutPlanData != null ? WorkoutPlanModel.fromMap(workoutPlanData!) : null;

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'userId': userId,
        'text': text,
        'isAI': isAI,
        'timestamp': Timestamp.fromDate(timestamp),
        if (workoutPlanData != null) 'workoutPlanData': workoutPlanData,
      };

  factory ChatMessageModel.fromFirestore(Map<String, dynamic> m) =>
      ChatMessageModel(
        id: m['id'] as String? ?? '',
        userId: m['userId'] as String? ?? '',
        text: m['text'] as String? ?? '',
        isAI: m['isAI'] as bool? ?? false,
        timestamp: m['timestamp'] != null
            ? (m['timestamp'] as Timestamp).toDate()
            : DateTime.now(),
        workoutPlanData: m['workoutPlanData'] as Map<String, dynamic>?,
      );
}
