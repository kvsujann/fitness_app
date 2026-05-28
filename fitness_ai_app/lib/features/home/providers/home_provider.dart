import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/daily_stats_model.dart';
import '../data/home_repository.dart';

// ── Repository ─────────────────────────────────────────────────────────────────

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

// ── Real-time today stream ─────────────────────────────────────────────────────

final todayStatsProvider =
    StreamProvider.family<DailyStatsModel, String>((ref, uid) {
  final repo = ref.watch(homeRepositoryProvider);
  return repo.watchToday(uid);
});

// ── HomeState ──────────────────────────────────────────────────────────────────

class HomeState {
  final bool isLoading;
  final DailyStatsModel? todayStats;
  final String? error;

  const HomeState({
    this.isLoading = false,
    this.todayStats,
    this.error,
  });

  HomeState copyWith({
    bool? isLoading,
    DailyStatsModel? todayStats,
    String? error,
  }) =>
      HomeState(
        isLoading: isLoading ?? this.isLoading,
        todayStats: todayStats ?? this.todayStats,
        error: error,
      );
}

// ── HomeNotifier ───────────────────────────────────────────────────────────────

class HomeNotifier extends StateNotifier<HomeState> {
  final HomeRepository _repo;

  HomeNotifier(this._repo) : super(const HomeState());

  /// One-shot fetch of today's stats.
  Future<void> loadToday(String uid) async {
    state = state.copyWith(isLoading: true);
    try {
      final stats = await _repo.getToday(uid);
      state = state.copyWith(isLoading: false, todayStats: stats);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Optimistically increments waterIntake locally, then persists to Firestore.
  Future<void> addWater(String uid, double amount) async {
    final current = state.todayStats;
    if (current != null) {
      state = state.copyWith(
        todayStats: current.copyWith(
          waterIntake: current.waterIntake + amount,
        ),
      );
    }
    try {
      await _repo.addWater(uid, amount);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Sets sleep hours for today.
  Future<void> logSleep(String uid, double hours) async {
    final current = state.todayStats;
    if (current != null) {
      state = state.copyWith(
        todayStats: current.copyWith(sleepHours: hours),
      );
    }
    try {
      await _repo.logSleep(uid, hours);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Sets calories burned for today.
  Future<void> logCalories(String uid, double kcal) async {
    final current = state.todayStats;
    if (current != null) {
      state = state.copyWith(
        todayStats: current.copyWith(caloriesBurned: kcal),
      );
    }
    try {
      await _repo.logCalories(uid, kcal);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Sets step count for today.
  Future<void> logSteps(String uid, int steps) async {
    final current = state.todayStats;
    if (current != null) {
      state = state.copyWith(
        todayStats: current.copyWith(steps: steps),
      );
    }
    try {
      await _repo.logSteps(uid, steps);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

// ── Provider ───────────────────────────────────────────────────────────────────

final homeNotifierProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref.watch(homeRepositoryProvider));
});
