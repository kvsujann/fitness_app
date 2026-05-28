import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/home/presentation/main_shell.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/profile/presentation/edit_profile_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/workout/presentation/workout_detail_screen.dart';
import 'shared/models/workout_model.dart';

// ── Router provider (stable — never recreated) ────────────────────────────────

final _routerProvider = Provider<GoRouter>((ref) {
  // ChangeNotifier that pings GoRouter when auth state changes
  final notifier = _AuthNotifier(ref);
  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: notifier,
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final isLoading = authAsync.isLoading;
      if (isLoading) return null;

      final isLoggedIn = authAsync.valueOrNull != null;
      final loc = state.matchedLocation;
      final goingToAuth = loc == '/login' || loc == '/register' || loc == '/onboarding';

      if (!isLoggedIn && !goingToAuth) return '/login';
      if (isLoggedIn && (loc == '/login' || loc == '/register')) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding',   builder: (ctx, s) => const OnboardingScreen()),
      GoRoute(path: '/login',        builder: (ctx, s) => const LoginScreen()),
      GoRoute(path: '/register',     builder: (ctx, s) => const RegisterScreen()),
      GoRoute(path: '/home',         builder: (ctx, s) => const MainShell()),
      GoRoute(path: '/settings',     builder: (ctx, s) => const SettingsScreen()),
      GoRoute(path: '/edit-profile', builder: (ctx, s) => const EditProfileScreen()),
      GoRoute(
        path: '/workout-detail',
        builder: (_, state) {
          final workout = state.extra as WorkoutModel;
          return WorkoutDetailScreen(workout: workout);
        },
      ),
    ],
  );
  ref.onDispose(() {
    notifier.dispose();
    router.dispose();
  });
  return router;
});

/// Listens to Firebase auth state and notifies GoRouter to re-evaluate redirects.
class _AuthNotifier extends ChangeNotifier {
  _AuthNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, _) => notifyListeners());
  }
}

// ── App ───────────────────────────────────────────────────────────────────────

class FitAIApp extends ConsumerWidget {
  const FitAIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router   = ref.watch(_routerProvider);

    return MaterialApp.router(
      title: 'FitAI Coach',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
