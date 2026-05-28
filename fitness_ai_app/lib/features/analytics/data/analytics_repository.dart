import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/daily_stats_model.dart';
import '../../../shared/models/workout_model.dart';

/// Handles all Firestore reads needed by the Analytics feature.
///
/// Paths used:
///   users/{uid}/daily_stats/{dateId}      – DailyStatsModel documents
///   users/{uid}/workout_history/{id}      – WorkoutHistoryModel documents
class AnalyticsRepository {
  final FirebaseFirestore _db;

  AnalyticsRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  // ── Internal helpers ────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _statsCol(String uid) =>
      _db.collection('users').doc(uid).collection('daily_stats');

  CollectionReference<Map<String, dynamic>> _historyCol(String uid) =>
      _db.collection('users').doc(uid).collection('workout_history');

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Returns the [DailyStatsModel] for each of the last 7 days (today − 6 …
  /// today). If a day has no Firestore document a zeroed-out model is returned
  /// so charts always receive exactly 7 data points.
  Future<List<DailyStatsModel>> getWeeklyStats(String uid) async {
    final today = DateTime.now();
    final days = List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return DateTime(d.year, d.month, d.day);
    });

    final ids = days.map(DailyStatsModel.dateToId).toList();

    // Firestore whereIn supports up to 30 items — 7 is fine.
    final snap = await _statsCol(uid)
        .where(FieldPath.documentId, whereIn: ids)
        .get();

    final Map<String, DailyStatsModel> fetched = {
      for (final doc in snap.docs)
        doc.id: DailyStatsModel.fromFirestore(doc.data()),
    };

    return days.map((d) {
      final id = DailyStatsModel.dateToId(d);
      return fetched[id] ?? DailyStatsModel.empty(uid, d);
    }).toList();
  }

  /// Aggregates the weekly stats into summary numbers.
  ///
  /// Returns a map with keys:
  ///   totalCalories, totalSteps, totalWater, avgSleep, workoutCount
  Future<Map<String, double>> getWeeklySummary(String uid) async {
    final stats = await getWeeklyStats(uid);

    double totalCalories = 0;
    double totalSteps = 0;
    double totalWater = 0;
    double totalSleep = 0;
    double workoutCount = 0;

    for (final s in stats) {
      totalCalories += s.caloriesBurned;
      totalSteps += s.steps;
      totalWater += s.waterIntake;
      totalSleep += s.sleepHours;
      workoutCount += s.completedWorkoutIds.length;
    }

    final daysWithData = stats.where((s) => s.sleepHours > 0).length;
    final avgSleep =
        daysWithData > 0 ? totalSleep / daysWithData : 0.0;

    return {
      'totalCalories': totalCalories,
      'totalSteps': totalSteps,
      'totalWater': totalWater,
      'avgSleep': avgSleep,
      'workoutCount': workoutCount,
    };
  }

  /// Returns up to [limit] most-recent workout history entries.
  Future<List<WorkoutHistoryModel>> getRecentWorkouts(
    String uid, {
    int limit = 10,
  }) async {
    final snap = await _historyCol(uid)
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .get();

    return snap.docs
        .map((doc) => WorkoutHistoryModel.fromFirestore(doc.data()))
        .toList();
  }

  /// Returns the count of workouts completed in the current calendar month.
  Future<int> getWorkoutsThisMonth(String uid) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    final snap = await _historyCol(uid)
        .where('completedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .get();

    return snap.docs.length;
  }

  /// Returns the number of days in the current month that have at least one
  /// completed workout or non-zero step count.
  Future<int> getActiveDaysThisMonth(String uid) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    final snap = await _statsCol(uid)
        .where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .get();

    final activeDays = snap.docs.where((doc) {
      final data = doc.data();
      final steps = (data['steps'] as num?)?.toInt() ?? 0;
      final workouts =
          (data['completedWorkoutIds'] as List?)?.length ?? 0;
      return steps > 0 || workouts > 0;
    }).length;

    return activeDays;
  }

  /// Returns total calories burned this calendar month.
  Future<double> getTotalCaloriesThisMonth(String uid) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    final snap = await _statsCol(uid)
        .where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .get();

    double total = 0;
    for (final doc in snap.docs) {
      total +=
          (doc.data()['caloriesBurned'] as num?)?.toDouble() ?? 0;
    }
    return total;
  }
}
