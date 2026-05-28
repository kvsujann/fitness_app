import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/daily_stats_model.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/analytics_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);
    return authAsync.when(
      loading: () => const _Loading(),
      error: (e, _) => Scaffold(
          backgroundColor: AppColors.background,
          body: Center(child: Text('Error: $e'))),
      data: (firebaseUser) {
        if (firebaseUser == null) {
          return const _Loading();
        }
        final uid = firebaseUser.uid;
        final userAsync = ref.watch(userStreamProvider(uid));
        return userAsync.when(
          loading: () => const _Loading(),
          error: (e, _) => Scaffold(
              backgroundColor: AppColors.background,
              body: Center(child: Text('Error: $e'))),
          data: (user) {
            if (user == null) return const _Loading();
            return _AnalyticsBody(uid: uid, user: user);
          },
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _AnalyticsBody extends ConsumerWidget {
  final String uid;
  final UserModel user;
  const _AnalyticsBody({required this.uid, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyAsync = ref.watch(weeklyStatsProvider(uid));
    final workoutsAsync = ref.watch(workoutsThisMonthProvider(uid));
    final activeDaysAsync = ref.watch(activeDaysThisMonthProvider(uid));
    final totalKcalAsync = ref.watch(totalCaloriesThisMonthProvider(uid));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(
            child: FadeInDown(
              child: _buildSummaryRow(workoutsAsync, totalKcalAsync, activeDaysAsync),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: weeklyAsync.when(
                loading: () => _skeleton('Calories Burned'),
                error: (e, _) => _errorCard('Calories Burned', e.toString()),
                data: (s) => _buildCaloriesChart(s),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: weeklyAsync.when(
                loading: () => _skeleton('Weekly Goals'),
                error: (e, _) => _errorCard('Weekly Goals', e.toString()),
                data: (s) => _buildWeeklyGoals(s, user),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: weeklyAsync.when(
                loading: () => _skeleton('Sleep Analysis'),
                error: (e, _) => _errorCard('Sleep Analysis', e.toString()),
                data: (s) => _buildSleepChart(s),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: _buildBodyStats(user),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Text(
            'Analytics',
            style: GoogleFonts.poppins(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          Text(
            'Track progress & insights',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Summary row ───────────────────────────────────────────────────────────────

  Widget _buildSummaryRow(
    AsyncValue<int> workoutsAsync,
    AsyncValue<double> kcalAsync,
    AsyncValue<int> activeDaysAsync,
  ) {
    String workoutsVal = workoutsAsync.when(
        loading: () => '—', error: (_, _) => '—', data: (v) => '$v');
    String kcalVal = kcalAsync.when(
        loading: () => '—',
        error: (_, _) => '—',
        data: (v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0));
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    String daysVal = activeDaysAsync.when(
        loading: () => '—',
        error: (_, _) => '—',
        data: (v) => '$v/$daysInMonth');

    final items = [
      {'label': 'Workouts', 'value': workoutsVal, 'emoji': '🏋️', 'grad': AppColors.orangeGradient},
      {'label': 'kcal Burned', 'value': kcalVal, 'emoji': '🔥', 'grad': AppColors.purpleGradient},
      {'label': 'Active Days', 'value': daysVal, 'emoji': '⚡', 'grad': AppColors.mintGradient},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: items.asMap().entries.map((e) {
          final item = e.value;
          final grad = item['grad'] as LinearGradient;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: e.key < items.length - 1 ? 10 : 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: grad,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: grad.colors.first.withValues(alpha: 0.35),
                    blurRadius: 20,
                    spreadRadius: -4,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['emoji'] as String, style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 8),
                  Text(
                    item['value'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    item['label'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Calories line chart ───────────────────────────────────────────────────────

  Widget _buildCaloriesChart(List<DailyStatsModel> stats) {
    final labels = _dayLabels(stats);
    final data = stats.map((s) => s.caloriesBurned).toList();
    final hasData = data.any((v) => v > 0);
    final avgKcal = hasData ? data.reduce((a, b) => a + b) / data.length : 0.0;
    final maxY = data.isEmpty
        ? 800.0
        : (data.reduce((a, b) => a > b ? a : b) * 1.3).clamp(200.0, double.infinity);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calories Burned',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      hasData
                          ? 'Avg ${avgKcal.toStringAsFixed(0)} kcal/day'
                          : 'No data yet',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: hasData ? AppColors.primary : AppColors.textLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppColors.orangeGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '7 days',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 150,
              child: !hasData
                  ? _emptyChart()
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: maxY / 4,
                          getDrawingHorizontalLine: (v) => FlLine(
                            color: AppColors.textLight.withValues(alpha: 0.2),
                            strokeWidth: 1,
                            dashArray: [4, 4],
                          ),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (val, _) {
                                final idx = val.toInt();
                                if (idx < 0 || idx >= labels.length) return const SizedBox.shrink();
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(labels[idx],
                                      style: GoogleFonts.poppins(
                                          fontSize: 11, color: AppColors.textLight)),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: data.asMap().entries
                                .map((e) => FlSpot(e.key.toDouble(), e.value))
                                .toList(),
                            isCurved: true,
                            gradient: AppColors.orangeGradient,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, p1, p2, p3) => FlDotCirclePainter(
                                radius: 4,
                                color: AppColors.primary,
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary.withValues(alpha: 0.18),
                                  AppColors.primary.withValues(alpha: 0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                        minY: 0,
                        maxY: maxY,
                      ),
                      duration: const Duration(milliseconds: 800),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Weekly goals ──────────────────────────────────────────────────────────────

  Widget _buildWeeklyGoals(List<DailyStatsModel> stats, UserModel user) {
    final hasData = stats.any(
        (s) => s.steps > 0 || s.caloriesBurned > 0 || s.waterIntake > 0 || s.sleepHours > 0);

    double avg(Iterable<double> vals) => vals.isEmpty ? 0.0 : vals.reduce((a, b) => a + b) / vals.length;

    final avgSteps = avg(stats.map((s) => s.steps.toDouble()));
    final avgCal = avg(stats.map((s) => s.caloriesBurned));
    final avgWater = avg(stats.map((s) => s.waterIntake));
    final sleepDays = stats.where((s) => s.sleepHours > 0);
    final avgSleep = avg(sleepDays.map((s) => s.sleepHours));

    double cp(double val, double goal) => goal > 0 ? (val / goal).clamp(0.0, 1.0) : 0.0;

    final goals = [
      {'label': 'Steps', 'pct': cp(avgSteps, user.dailyStepGoal.toDouble()), 'color': AppColors.primary},
      {'label': 'Calories', 'pct': cp(avgCal, user.dailyCalorieGoal), 'color': AppColors.secondary},
      {'label': 'Water', 'pct': cp(avgWater, user.dailyWaterGoal), 'color': AppColors.green},
      {'label': 'Sleep', 'pct': cp(avgSleep, user.dailySleepGoal), 'color': AppColors.gold},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: SoftCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weekly Goals',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.cardLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '7-day avg',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            !hasData
                ? Center(
                    child: Text(
                      'Log activity to see goal progress',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textLight),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: goals.map((g) {
                      final pct = g['pct'] as double;
                      final color = g['color'] as Color;
                      return Column(
                        children: [
                          CircularPercentIndicator(
                            radius: 38,
                            lineWidth: 7,
                            percent: pct,
                            center: Text(
                              '${(pct * 100).toStringAsFixed(0)}%',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                            progressColor: color,
                            backgroundColor: color.withValues(alpha: 0.1),
                            circularStrokeCap: CircularStrokeCap.round,
                            animation: true,
                            animationDuration: 1000,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            g['label'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  // ── Sleep bar chart ───────────────────────────────────────────────────────────

  Widget _buildSleepChart(List<DailyStatsModel> stats) {
    final days = _dayLabelsShort(stats);
    final sleepData = stats.map((s) => s.sleepHours).toList();
    final hasData = sleepData.any((v) => v > 0);
    final sleepDays = stats.where((s) => s.sleepHours > 0);
    final avgSleep = sleepDays.isEmpty
        ? 0.0
        : sleepDays.map((s) => s.sleepHours).reduce((a, b) => a + b) / sleepDays.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: SoftCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sleep Analysis',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: AppColors.purpleGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hasData ? 'Avg ${avgSleep.toStringAsFixed(1)}h' : 'No data',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 120,
              child: !hasData
                  ? _emptyChart()
                  : BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 10,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 24,
                              getTitlesWidget: (val, _) {
                                final idx = val.toInt();
                                if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(days[idx],
                                      style: GoogleFonts.poppins(
                                          fontSize: 11, color: AppColors.textLight)),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: sleepData.asMap().entries.map((e) {
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: e.value,
                                width: 14,
                                borderRadius: BorderRadius.circular(7),
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.secondary.withValues(alpha: 0.5),
                                    AppColors.secondary,
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                      swapAnimationDuration: const Duration(milliseconds: 600),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Body statistics ───────────────────────────────────────────────────────────

  Widget _buildBodyStats(UserModel user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: AppColors.darkGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.25),
              blurRadius: 28,
              spreadRadius: -4,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Body Statistics',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _darkStat('Weight', '${user.weight.toStringAsFixed(1)} kg'),
                _darkStat('BMI', user.bmi.toStringAsFixed(1), sub: user.bmiCategory),
                _darkStat('Height', '${user.height.toStringAsFixed(0)} cm'),
                _darkStat('Level', _cap(user.fitnessLevel)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _darkStat(String label, String value, {String? sub}) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
        if (sub != null && sub.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            sub,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.green,
            ),
          ),
        ],
      ],
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────────

  Widget _skeleton(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: SoftCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 20),
            const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorCard(String title, String error) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: SoftCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Text('Could not load: $error',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _emptyChart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📊', style: TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text('No data yet — start logging!',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textLight)),
        ],
      ),
    );
  }

  List<String> _dayLabels(List<DailyStatsModel> stats) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return stats.map((s) => names[s.date.weekday - 1]).toList();
  }

  List<String> _dayLabelsShort(List<DailyStatsModel> stats) {
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return stats.map((s) => names[s.date.weekday - 1]).toList();
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
