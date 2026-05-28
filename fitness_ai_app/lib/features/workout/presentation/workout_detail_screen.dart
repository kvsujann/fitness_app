import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/workout_model.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/workout_provider.dart';

class WorkoutDetailScreen extends ConsumerStatefulWidget {
  final WorkoutModel workout;
  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  ConsumerState<WorkoutDetailScreen> createState() =>
      _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends ConsumerState<WorkoutDetailScreen> {
  // Local checkbox state — independent of the Notifier until START is tapped.
  late List<bool> _checked;

  @override
  void initState() {
    super.initState();
    _checked = List.filled(widget.workout.exercises.length, false);
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Color _difficultyColor(String d) {
    switch (d) {
      case 'easy':
        return AppColors.green;
      case 'hard':
        return AppColors.primary;
      default:
        return AppColors.secondary;
    }
  }

  LinearGradient _categoryGradient(String cat) {
    switch (cat) {
      case 'hiit':
        return AppColors.orangeGradient;
      case 'yoga':
        return AppColors.greenGradient;
      case 'cardio':
        return AppColors.blueGradient;
      default:
        return AppColors.orangeGradient;
    }
  }

  void _startWorkout() {
    ref.read(activeWorkoutProvider.notifier).selectWorkout(widget.workout);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _WorkoutTimerScreen(workout: widget.workout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workout = widget.workout;
    final gradient = _categoryGradient(workout.category);
    final diffColor = _difficultyColor(workout.difficulty);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Header + Stats combined (seamless overlap) ────────────────────
          SliverToBoxAdapter(
            child: _buildHeaderWithStats(workout, gradient, diffColor),
          ),

          // ── Exercise list ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildExerciseList(workout),
          ),

          // ── Bottom padding for FAB ─────────────────────────────────────────
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),

      // ── START WORKOUT button ───────────────────────────────────────────────
      bottomNavigationBar: _buildStartButton(),
    );
  }

  /// Header + stats card cleanly stacked — no overlap, rounded header bottom.
  Widget _buildHeaderWithStats(
      WorkoutModel workout, LinearGradient gradient, Color diffColor) {
    return Column(
      children: [
        // ── Gradient header with rounded bottom ──────────────────────────────
        Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(36),
              bottomRight: Radius.circular(36),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(workout.emoji,
                      style: const TextStyle(fontSize: 56)),
                  const SizedBox(height: 12),
                  Text(
                    workout.name,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _capitalize(workout.category),
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Stats card just below ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: SoftCard(
            borderRadius: 24,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              children: [
                _StatCell(
                  icon: Icons.timer_rounded,
                  iconColor: AppColors.secondary,
                  value: '${workout.durationMinutes} min',
                  label: 'Duration',
                ),
                _divider(),
                _StatCell(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColors.primary,
                  value: '${workout.estimatedCalories.toInt()} kcal',
                  label: 'Calories',
                ),
                _divider(),
                _StatCell(
                  icon: Icons.bar_chart_rounded,
                  iconColor: diffColor,
                  value: _capitalize(workout.difficulty),
                  label: 'Difficulty',
                  valueColor: diffColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 48,
        color: AppColors.textLight.withValues(alpha: 0.25),
      );

  Widget _buildExerciseList(WorkoutModel workout) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exercises (${workout.exercises.length})',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...workout.exercises.asMap().entries.map((entry) {
            final i = entry.key;
            final ex = entry.value;
            final detail = [
              if (ex.sets != null && ex.reps != null)
                '${ex.sets} × ${ex.reps}',
              if (ex.duration != null) ex.duration ?? '',
            ].join(' • ');

            return GestureDetector(
              onTap: () => setState(() => _checked[i] = !_checked[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _checked[i]
                      ? AppColors.green.withValues(alpha: 0.08)
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _checked[i]
                        ? AppColors.green.withValues(alpha: 0.4)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Emoji icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(ex.emoji,
                            style: const TextStyle(fontSize: 24)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Name + detail
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex.name,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _checked[i]
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              decoration: _checked[i]
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (detail.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              detail,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // kcal
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '~${ex.estimatedCalories} kcal',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Checkbox
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            gradient: _checked[i]
                                ? AppColors.greenGradient
                                : null,
                            color: _checked[i] ? null : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _checked[i]
                                  ? Colors.transparent
                                  : AppColors.textLight.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: _checked[i]
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 16)
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: _startWorkout,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: AppColors.orangeGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 26),
              const SizedBox(width: 8),
              Text(
                'START WORKOUT',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat cell helper ───────────────────────────────────────────────────────────

class _StatCell extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final Color? valueColor;

  const _StatCell({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Workout Timer Screen ───────────────────────────────────────────────────────

class _WorkoutTimerScreen extends ConsumerStatefulWidget {
  final WorkoutModel workout;
  const _WorkoutTimerScreen({required this.workout});

  @override
  ConsumerState<_WorkoutTimerScreen> createState() =>
      _WorkoutTimerScreenState();
}

class _WorkoutTimerScreenState extends ConsumerState<_WorkoutTimerScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Auto-start timer
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(activeWorkoutProvider.notifier).toggleTimer();
      _startTicker();
    });
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(activeWorkoutProvider.notifier).tick();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _finish() async {
    _ticker?.cancel();
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    await ref
        .read(activeWorkoutProvider.notifier)
        .finishWorkout(user.uid, ref);

    if (mounted) {
      // Pop back to workout list (detail + timer)
      Navigator.of(context)
        ..pop()
        ..pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          content: Text(
            'Workout saved! Great job 💪',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final workoutState = ref.watch(activeWorkoutProvider);
    final exercises = widget.workout.exercises;
    final currentIdx = workoutState.currentExerciseIndex;
    final currentEx =
        exercises.isNotEmpty ? exercises[currentIdx] : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // ── Top bar ────────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      _ticker?.cancel();
                      ref.read(activeWorkoutProvider.notifier).reset();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.textPrimary, size: 20),
                    ),
                  ),
                  Text(
                    widget.workout.name,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 32),

              // ── Timer ──────────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: AppColors.orangeGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Text(
                  _formatTime(workoutState.elapsedSeconds),
                  style: GoogleFonts.poppins(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  ref.read(activeWorkoutProvider.notifier).toggleTimer();
                  if (workoutState.isTimerRunning) {
                    _ticker?.cancel();
                  } else {
                    _startTicker();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        workoutState.isTimerRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        workoutState.isTimerRunning ? 'Pause' : 'Resume',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── Current exercise ───────────────────────────────────────────
              if (currentEx != null) ...[
                Text(
                  'Current Exercise',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(currentEx.emoji,
                          style: const TextStyle(fontSize: 36)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentEx.name,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (currentEx.sets != null &&
                                currentEx.reps != null)
                              Text(
                                '${currentEx.sets} sets × ${currentEx.reps} reps',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            if (currentEx.duration != null)
                              Text(
                                currentEx.duration ?? '',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Mark done
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          ref
                              .read(activeWorkoutProvider.notifier)
                              .completeExercise(currentIdx);
                        },
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: AppColors.greenGradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 6),
                              Text(
                                'Done',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Skip
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (currentIdx < exercises.length - 1) {
                            ref
                                .read(activeWorkoutProvider.notifier)
                                .completeExercise(currentIdx);
                          }
                        },
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.skip_next_rounded,
                                  color: AppColors.textSecondary, size: 20),
                              const SizedBox(width: 6),
                              Text(
                                'Skip',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // ── Progress chips ─────────────────────────────────────────────
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: exercises.asMap().entries.map((e) {
                  final done =
                      workoutState.completedExercises.contains(e.key);
                  final isCurrent = e.key == currentIdx;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isCurrent ? 20 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: done
                          ? AppColors.green
                          : isCurrent
                              ? AppColors.primary
                              : AppColors.textLight.withValues(alpha: 0.3),
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),

              // ── Finish workout ─────────────────────────────────────────────
              GestureDetector(
                onTap: _finish,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    gradient: AppColors.orangeGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.flag_rounded,
                          color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'FINISH WORKOUT',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
