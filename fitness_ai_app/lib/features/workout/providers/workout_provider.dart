import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/workout_model.dart';
import '../data/workout_repository.dart';

// ── Repository ─────────────────────────────────────────────────────────────────

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return WorkoutRepository();
});

// ── Workout history stream ─────────────────────────────────────────────────────

final workoutHistoryProvider =
    StreamProvider.family<List<WorkoutHistoryModel>, String>((ref, uid) {
  final repo = ref.watch(workoutRepositoryProvider);
  return repo.watchHistory(uid);
});

// ── ActiveWorkoutState ─────────────────────────────────────────────────────────

class ActiveWorkoutState {
  final WorkoutModel? selectedWorkout;
  final int currentExerciseIndex;
  final bool isTimerRunning;
  final int elapsedSeconds;
  final Set<int> completedExercises;

  const ActiveWorkoutState({
    this.selectedWorkout,
    this.currentExerciseIndex = 0,
    this.isTimerRunning = false,
    this.elapsedSeconds = 0,
    this.completedExercises = const {},
  });

  ActiveWorkoutState copyWith({
    WorkoutModel? selectedWorkout,
    int? currentExerciseIndex,
    bool? isTimerRunning,
    int? elapsedSeconds,
    Set<int>? completedExercises,
  }) =>
      ActiveWorkoutState(
        selectedWorkout: selectedWorkout ?? this.selectedWorkout,
        currentExerciseIndex:
            currentExerciseIndex ?? this.currentExerciseIndex,
        isTimerRunning: isTimerRunning ?? this.isTimerRunning,
        elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
        completedExercises: completedExercises ?? this.completedExercises,
      );

  bool get hasWorkout => selectedWorkout != null;
}

// ── ActiveWorkoutNotifier ──────────────────────────────────────────────────────

class ActiveWorkoutNotifier extends StateNotifier<ActiveWorkoutState> {
  ActiveWorkoutNotifier() : super(const ActiveWorkoutState());

  /// Selects a workout and resets all exercise / timer state.
  void selectWorkout(WorkoutModel w) {
    state = ActiveWorkoutState(selectedWorkout: w);
  }

  /// Starts the timer if stopped, stops it if running.
  void toggleTimer() {
    state = state.copyWith(isTimerRunning: !state.isTimerRunning);
  }

  /// Increments elapsed seconds by 1. Call this from a Timer.periodic in the widget.
  void tick() {
    if (state.isTimerRunning) {
      state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
    }
  }

  /// Marks exercise at [index] as completed.
  void completeExercise(int index) {
    final updated = Set<int>.from(state.completedExercises)..add(index);
    state = state.copyWith(completedExercises: updated);
    // Advance to next uncompleted exercise automatically.
    final workout = state.selectedWorkout;
    if (workout != null) {
      final total = workout.exercises.length;
      for (int i = index + 1; i < total; i++) {
        if (!updated.contains(i)) {
          state = state.copyWith(currentExerciseIndex: i);
          return;
        }
      }
    }
  }

  /// Saves the completed workout to Firestore and resets state.
  Future<void> finishWorkout(String uid, WidgetRef ref) async {
    final workout = state.selectedWorkout;
    if (workout == null) return;

    final now = DateTime.now();
    final historyId =
        '${workout.id}_${now.millisecondsSinceEpoch}';

    // Build the actual duration (use timer seconds if available, else estimate)
    final durationMinutes = state.elapsedSeconds > 0
        ? (state.elapsedSeconds / 60).ceil()
        : workout.durationMinutes;

    // Scale calories by proportion of exercises completed
    final completedCount = state.completedExercises.length;
    final totalCount =
        workout.exercises.isEmpty ? 1 : workout.exercises.length;
    final scaledCalories =
        workout.estimatedCalories * (completedCount / totalCount);

    final history = WorkoutHistoryModel(
      id: historyId,
      userId: uid,
      workoutName: workout.name,
      category: workout.category,
      durationMinutes: durationMinutes,
      caloriesBurned: scaledCalories,
      difficulty: workout.difficulty,
      completedAt: now,
      isAiGenerated: workout.isAiGenerated,
      exercises: workout.exercises,
    );

    final repo = ref.read(workoutRepositoryProvider);
    await repo.saveCompletedWorkout(uid, history);

    // Reset state after saving
    state = const ActiveWorkoutState();
  }

  /// Resets all state without saving.
  void reset() {
    state = const ActiveWorkoutState();
  }
}

// ── Provider ───────────────────────────────────────────────────────────────────

final activeWorkoutProvider =
    StateNotifierProvider<ActiveWorkoutNotifier, ActiveWorkoutState>((ref) {
  return ActiveWorkoutNotifier();
});
