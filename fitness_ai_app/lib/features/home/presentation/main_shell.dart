import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/presentation/home_screen.dart';
import '../../workout/presentation/workout_screen.dart';
import '../../ai_coach/presentation/ai_coach_screen.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../../profile/presentation/profile_screen.dart';

// ── Current tab index ─────────────────────────────────────────────────────────

final currentNavIndexProvider = StateProvider<int>((ref) => 0);

// ── Shell ─────────────────────────────────────────────────────────────────────

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    WorkoutScreen(),
    AiCoachScreen(),
    AnalyticsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentNavIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              child: child,
            ),
            child: KeyedSubtree(
              key: ValueKey(currentIndex),
              child: _screens[currentIndex],
            ),
          ),
          _PremiumNavBar(
            currentIndex: currentIndex,
            onTap: (i) => ref.read(currentNavIndexProvider.notifier).state = i,
          ),
        ],
      ),
    );
  }
}

// ── Premium floating nav bar ──────────────────────────────────────────────────

class _PremiumNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _PremiumNavBar({required this.currentIndex, required this.onTap});

  static const _items = [
    _NavItem(icon: Icons.home_rounded, inactiveIcon: Icons.home_outlined, label: 'Home'),
    _NavItem(icon: Icons.fitness_center_rounded, inactiveIcon: Icons.fitness_center_outlined, label: 'Train'),
    _NavItem(icon: Icons.auto_awesome_rounded, inactiveIcon: Icons.auto_awesome_outlined, label: 'AI'),
    _NavItem(icon: Icons.bar_chart_rounded, inactiveIcon: Icons.bar_chart_outlined, label: 'Stats'),
    _NavItem(icon: Icons.person_rounded, inactiveIcon: Icons.person_outline_rounded, label: 'Me'),
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20,
      left: 16,
      right: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.13),
                  blurRadius: 40,
                  spreadRadius: -6,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_items.length, (i) {
                  final item = _items[i];
                  final active = i == currentIndex;
                  final isAI = i == 2;

                  return GestureDetector(
                    onTap: () => onTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: isAI
                        ? _buildAiButton(active)
                        : _buildNavItem(item, active),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAiButton(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: active ? 52 : 46,
      height: active ? 52 : 46,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C6FE0), Color(0xFFB8B0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: active
            ? [
                BoxShadow(
                  color: const Color(0xFF7C6FE0).withValues(alpha: 0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: Center(
        child: Icon(
          _items[2].icon,
          color: Colors.white,
          size: active ? 24 : 22,
        ),
      ),
    );
  }

  Widget _buildNavItem(_NavItem item, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(
        horizontal: active ? 14 : 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        gradient: active
            ? const LinearGradient(
                colors: [Color(0xFFFF4520), Color(0xFFFF7050)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(24),
        boxShadow: active
            ? [
                BoxShadow(
                  color: const Color(0xFFFF4520).withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? item.icon : item.inactiveIcon,
            color: active ? Colors.white : AppColors.textLight,
            size: 22,
          ),
          if (active) ...[
            const SizedBox(width: 6),
            Text(
              item.label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData inactiveIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.inactiveIcon,
    required this.label,
  });
}
