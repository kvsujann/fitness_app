import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/workout_model.dart';
import '../../../../shared/models/workout_plan_model.dart';
import '../../../workout/presentation/workout_detail_screen.dart';
import '../../../workout/providers/workout_provider.dart';
import '../../providers/ai_coach_provider.dart';

class WorkoutPlanCard extends ConsumerStatefulWidget {
  final WorkoutPlanModel plan;
  final String uid;

  const WorkoutPlanCard({
    super.key,
    required this.plan,
    required this.uid,
  });

  @override
  ConsumerState<WorkoutPlanCard> createState() => _WorkoutPlanCardState();
}

class _WorkoutPlanCardState extends ConsumerState<WorkoutPlanCard> {
  int? _expandedIndex;
  bool _isSaved = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final firstWorkout =
        widget.plan.weeklySchedule.indexWhere((d) => !d.isRestDay);
    _expandedIndex = firstWorkout >= 0 ? firstWorkout : null;
  }

  Future<void> _savePlan() async {
    if (_isSaved || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(aiChatNotifierProvider.notifier).saveWorkoutPlan(
            uid: widget.uid,
            plan: widget.plan,
          );
      if (mounted) {
        setState(() {
          _isSaved = true;
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Workout plan saved!',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
            ),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _startDayWorkout(DayPlanModel day) {
    final workout = _dayToWorkoutModel(day, widget.plan.workoutTitle);
    ref.read(activeWorkoutProvider.notifier).selectWorkout(workout);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WorkoutDetailScreen(workout: workout)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.cardShadow,
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(plan),
          _buildStats(plan),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0EEF8)),
          _buildDayList(plan),
          if (plan.progressionRecommendations.isNotEmpty)
            _buildProgressionTip(plan.progressionRecommendations),
          _buildSaveButton(),
        ],
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────

  Widget _buildHeader(WorkoutPlanModel plan) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF2D1A4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('✦',
                    style: TextStyle(fontSize: 11, color: Colors.white)),
                const SizedBox(width: 5),
                Text(
                  'AI GENERATED PLAN',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            plan.workoutTitle,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            plan.goal,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats row ─────────────────────────────────────────────────────────────────

  Widget _buildStats(WorkoutPlanModel plan) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          _statChip('${plan.workoutDayCount}', 'days/wk',
              Icons.calendar_today_rounded),
          const SizedBox(width: 8),
          _statChip(
              '${plan.totalWeeklyMinutes}', 'min/wk', Icons.timer_rounded),
          const SizedBox(width: 8),
          _statChip('${plan.totalWeeklyCalories}', 'kcal/wk',
              Icons.local_fire_department_rounded),
        ],
      ),
    );
  }

  Widget _statChip(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 15, color: AppColors.secondary),
            const SizedBox(height: 3),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Day list ──────────────────────────────────────────────────────────────────

  Widget _buildDayList(WorkoutPlanModel plan) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: plan.weeklySchedule.length,
      itemBuilder: (_, i) => _buildDayItem(plan.weeklySchedule[i], i,
          isLast: i == plan.weeklySchedule.length - 1),
    );
  }

  Widget _buildDayItem(DayPlanModel day, int index, {required bool isLast}) {
    final isExpanded = _expandedIndex == index;
    final isRest = day.isRestDay;

    return Column(
      children: [
        InkWell(
          onTap: isRest
              ? null
              : () => setState(() {
                    _expandedIndex = isExpanded ? null : index;
                  }),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              children: [
                // Day badge
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: isRest
                        ? const LinearGradient(
                            colors: [Color(0xFFEEEEEE), Color(0xFFE0E0E0)])
                        : AppColors.purpleGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      day.day.length >= 3
                          ? day.day.substring(0, 3).toUpperCase()
                          : day.day.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isRest
                            ? AppColors.textSecondary
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRest ? 'Rest Day' : day.workoutName,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isRest
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isRest
                            ? 'Recovery & Rest'
                            : '${day.focus}  ·  ${day.durationMinutes} min  ·  ${day.exercises.length} exercises',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isRest)
                  const Text('💤', style: TextStyle(fontSize: 16))
                else
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.secondary, size: 22),
                  ),
              ],
            ),
          ),
        ),
        // Expandable exercise block
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: _buildExerciseBlock(day),
          crossFadeState: isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 220),
        ),
        if (!isLast)
          const Divider(
              height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0EEF8)),
      ],
    );
  }

  // ── Exercise block (expanded) ─────────────────────────────────────────────────

  Widget _buildExerciseBlock(DayPlanModel day) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6FF),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppColors.secondary.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          ...day.exercises.map(_buildExerciseRow),
          const SizedBox(height: 10),
          // Start workout button
          GestureDetector(
            onTap: () => _startDayWorkout(day),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.purpleGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Start ${day.workoutName}',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseRow(PlannedExerciseModel ex) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ex.name,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (ex.instructions.isNotEmpty)
                  Text(
                    ex.instructions,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Sets × Reps badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${ex.sets}×${ex.reps}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Row(
            children: [
              Icon(Icons.timer_outlined,
                  size: 11, color: AppColors.textLight),
              const SizedBox(width: 2),
              Text(
                '${ex.restSeconds}s',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Progression tip ───────────────────────────────────────────────────────────

  Widget _buildProgressionTip(String tip) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Save button ───────────────────────────────────────────────────────────────

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: _isSaved || _isSaving ? null : _savePlan,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            gradient: _isSaved ? AppColors.greenGradient : AppColors.orangeGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (_isSaved ? AppColors.green : AppColors.primary)
                    .withValues(alpha: 0.3),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isSaving)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              else
                Icon(
                  _isSaved ? Icons.check_rounded : Icons.save_alt_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              const SizedBox(width: 8),
              Text(
                _isSaved ? 'Plan Saved!' : 'Save Workout Plan',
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
    );
  }
}

// ── Conversion helper ─────────────────────────────────────────────────────────

WorkoutModel _dayToWorkoutModel(DayPlanModel day, String planTitle) {
  final rawId =
      '${planTitle}_${day.day}'.toLowerCase().replaceAll(' ', '_');
  final id = rawId.replaceAll(RegExp(r'[^a-z0-9_]'), '');

  String category = 'strength';
  final f = day.focus.toLowerCase();
  if (f.contains('yoga') || f.contains('flex') || f.contains('stretch')) {
    category = 'yoga';
  } else if (f.contains('cardio') || f.contains('run') || f.contains('endur')) {
    category = 'cardio';
  } else if (f.contains('hiit') || f.contains('interval') || f.contains('circuit')) {
    category = 'hiit';
  }

  return WorkoutModel(
    id: id,
    name: day.workoutName,
    category: category,
    durationMinutes: day.durationMinutes,
    estimatedCalories: day.estimatedCalories.toDouble(),
    difficulty: 'medium',
    isAiGenerated: true,
    emoji: '🤖',
    exercises: day.exercises
        .map((e) => ExerciseModel(
              name: e.name,
              sets: e.sets.toString(),
              reps: e.reps,
              emoji: '💪',
              estimatedCalories: e.sets * 15,
            ))
        .toList(),
  );
}
