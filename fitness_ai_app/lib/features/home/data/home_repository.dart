import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/daily_stats_model.dart';

class HomeRepository {
  final FirebaseFirestore _db;

  HomeRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  // ── Collection helpers ────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _statsCol(String uid) =>
      _db.collection('users').doc(uid).collection('daily_stats');

  DocumentReference<Map<String, dynamic>> _todayDoc(String uid) =>
      _statsCol(uid).doc(DailyStatsModel.dateToId(DateTime.now()));

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  // ── Public API ────────────────────────────────────────────────────────────

  /// Real-time stream of today's stats. Creates the document if it doesn't exist.
  Stream<DailyStatsModel> watchToday(String uid) {
    final docRef = _todayDoc(uid);
    return docRef.snapshots().asyncMap((snap) async {
      if (!snap.exists) {
        final empty = DailyStatsModel.empty(uid, DateTime.now());
        await docRef.set(empty.toFirestore());
        return empty;
      }
      return DailyStatsModel.fromFirestore(snap.data()!);
    });
  }

  /// One-shot fetch of today's stats, creating the document if missing.
  Future<DailyStatsModel> getToday(String uid) async {
    final docRef = _todayDoc(uid);
    final snap = await docRef.get();
    if (!snap.exists) {
      final empty = DailyStatsModel.empty(uid, DateTime.now());
      await docRef.set(empty.toFirestore());
      return empty;
    }
    return DailyStatsModel.fromFirestore(snap.data()!);
  }

  /// Increments waterIntake using FieldValue.increment (atomic server-side add).
  Future<void> addWater(String uid, double amount) async {
    await _todayDoc(uid).set(
      {
        'waterIntake': FieldValue.increment(amount),
        'id': DailyStatsModel.dateToId(DateTime.now()),
        'userId': uid,
        'date': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  /// Sets sleepHours for today.
  Future<void> logSleep(String uid, double hours) async {
    await _todayDoc(uid).set(
      {
        'sleepHours': hours,
        'id': DailyStatsModel.dateToId(DateTime.now()),
        'userId': uid,
        'date': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  /// Sets steps for today.
  Future<void> logSteps(String uid, int steps) async {
    await _todayDoc(uid).set(
      {
        'steps': steps,
        'id': DailyStatsModel.dateToId(DateTime.now()),
        'userId': uid,
        'date': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  /// Sets caloriesBurned for today.
  Future<void> logCalories(String uid, double kcal) async {
    await _todayDoc(uid).set(
      {
        'caloriesBurned': kcal,
        'id': DailyStatsModel.dateToId(DateTime.now()),
        'userId': uid,
        'date': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  /// Generic merge-update for arbitrary fields.
  Future<void> updateStats(String uid, Map<String, dynamic> fields) async {
    await _todayDoc(uid).set(
      {
        ...fields,
        'id': DailyStatsModel.dateToId(DateTime.now()),
        'userId': uid,
        'date': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  /// Returns the last [n] days of stats, ordered newest-first.
  Future<List<DailyStatsModel>> getLastNDays(String uid, int n) async {
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: n - 1));
    final snap = await _statsCol(uid)
        .where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(
              DateTime(cutoff.year, cutoff.month, cutoff.day),
            ))
        .orderBy('date', descending: true)
        .limit(n)
        .get();
    return snap.docs.map((d) => DailyStatsModel.fromFirestore(d.data())).toList();
  }

  /// Atomically increments the user's currentStreak by 1.
  Future<void> incrementStreak(String uid) async {
    await _userDoc(uid).update({
      'currentStreak': FieldValue.increment(1),
      'lastActiveDate': Timestamp.fromDate(DateTime.now()),
    });
  }
}
