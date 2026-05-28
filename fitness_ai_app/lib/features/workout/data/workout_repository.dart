import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/daily_stats_model.dart';
import '../../../shared/models/workout_model.dart';

/// Manages Firestore read/write for workout history.
/// Collection path: users/{uid}/workout_history/{workoutId}
class WorkoutRepository {
  final FirebaseFirestore _db;

  WorkoutRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  // ── Internal helpers ──────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _historyCol(String uid) =>
      _db.collection('users').doc(uid).collection('workout_history');

  DocumentReference<Map<String, dynamic>> _todayStatsDoc(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('daily_stats')
      .doc(DailyStatsModel.dateToId(DateTime.now()));

  // ── Public API ────────────────────────────────────────────────────────────

  /// Saves a completed workout to Firestore and updates today's daily stats
  /// (adds the workout id to completedWorkoutIds, increments caloriesBurned).
  Future<void> saveCompletedWorkout(
      String uid, WorkoutHistoryModel history) async {
    final batch = _db.batch();

    // 1. Write workout history document
    final histRef = _historyCol(uid).doc(history.id);
    batch.set(histRef, history.toFirestore());

    // 2. Merge-update today's daily_stats
    final statsRef = _todayStatsDoc(uid);
    batch.set(
      statsRef,
      {
        'id': DailyStatsModel.dateToId(DateTime.now()),
        'userId': uid,
        'date': Timestamp.fromDate(DateTime.now()),
        'caloriesBurned': FieldValue.increment(history.caloriesBurned),
        'activeMinutes': FieldValue.increment(history.durationMinutes),
        'completedWorkoutIds': FieldValue.arrayUnion([history.id]),
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  /// Real-time stream of workout history, ordered by completedAt descending.
  Stream<List<WorkoutHistoryModel>> watchHistory(String uid,
      {int limit = 20}) {
    return _historyCol(uid)
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => WorkoutHistoryModel.fromFirestore(d.data()))
            .toList());
  }

  /// One-shot fetch of the most recent [limit] workout history entries.
  Future<List<WorkoutHistoryModel>> getHistory(String uid,
      {int limit = 20}) async {
    final snap = await _historyCol(uid)
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((d) => WorkoutHistoryModel.fromFirestore(d.data()))
        .toList();
  }

  /// Returns all workouts completed between [start] (inclusive) and [end] (inclusive).
  Future<List<WorkoutHistoryModel>> getHistoryForDateRange(
      String uid, DateTime start, DateTime end) async {
    final snap = await _historyCol(uid)
        .where('completedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('completedAt',
            isLessThanOrEqualTo:
                Timestamp.fromDate(end.add(const Duration(days: 1))))
        .orderBy('completedAt', descending: true)
        .get();
    return snap.docs
        .map((d) => WorkoutHistoryModel.fromFirestore(d.data()))
        .toList();
  }
}
