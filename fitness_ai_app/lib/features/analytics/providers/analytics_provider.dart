import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/daily_stats_model.dart';
import '../../../shared/models/workout_model.dart';
import '../data/analytics_repository.dart';

// ── Repository provider ────────────────────────────────────────────────────────

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository();
});

// ── Data providers ─────────────────────────────────────────────────────────────

/// Fetches the last 7 days of [DailyStatsModel] for the given user.
/// Always emits exactly 7 items (zeroed-out when no Firestore doc exists).
final weeklyStatsProvider =
    FutureProvider.family<List<DailyStatsModel>, String>((ref, uid) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getWeeklyStats(uid);
});

/// Aggregated weekly summary: totalCalories, totalSteps, totalWater,
/// avgSleep, workoutCount.
final weeklySummaryProvider =
    FutureProvider.family<Map<String, double>, String>((ref, uid) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getWeeklySummary(uid);
});

/// Recent workout history (up to 10 items).
final recentWorkoutsProvider =
    FutureProvider.family<List<WorkoutHistoryModel>, String>((ref, uid) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getRecentWorkouts(uid);
});

// ── Monthly summary sub-providers ─────────────────────────────────────────────

final workoutsThisMonthProvider =
    FutureProvider.family<int, String>((ref, uid) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getWorkoutsThisMonth(uid);
});

final activeDaysThisMonthProvider =
    FutureProvider.family<int, String>((ref, uid) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getActiveDaysThisMonth(uid);
});

final totalCaloriesThisMonthProvider =
    FutureProvider.family<double, String>((ref, uid) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getTotalCaloriesThisMonth(uid);
});

// ── Notifier ───────────────────────────────────────────────────────────────────

class AnalyticsState {
  final bool isRefreshing;
  final String? error;

  const AnalyticsState({this.isRefreshing = false, this.error});

  AnalyticsState copyWith({bool? isRefreshing, String? error}) =>
      AnalyticsState(
        isRefreshing: isRefreshing ?? this.isRefreshing,
        error: error,
      );
}

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  final Ref _ref;

  AnalyticsNotifier(this._ref) : super(const AnalyticsState());

  /// Invalidates all analytics providers for [uid] so they re-fetch from
  /// Firestore. Call this after a workout is logged or stats are updated.
  Future<void> refresh(String uid) async {
    state = state.copyWith(isRefreshing: true, error: null);
    try {
      _ref.invalidate(weeklyStatsProvider(uid));
      _ref.invalidate(weeklySummaryProvider(uid));
      _ref.invalidate(recentWorkoutsProvider(uid));
      _ref.invalidate(workoutsThisMonthProvider(uid));
      _ref.invalidate(activeDaysThisMonthProvider(uid));
      _ref.invalidate(totalCaloriesThisMonthProvider(uid));
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isRefreshing: false);
    }
  }

  void clearError() => state = state.copyWith(error: null);
}

final analyticsNotifierProvider =
    StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  return AnalyticsNotifier(ref);
});
