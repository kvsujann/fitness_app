import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/user_model.dart';
import '../data/profile_repository.dart';

// Re-export for convenience so screens only need to import this file.
export '../../../features/auth/providers/auth_provider.dart'
    show authStateProvider, authNotifierProvider;

// ── Repository ────────────────────────────────────────────────────────────────

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

// ── Real-time stream (per uid) ────────────────────────────────────────────────

/// Watches a user document in real-time.
/// Returns [AsyncValue<UserModel?>]; null when the document doesn't exist yet.
final userStreamProvider =
    StreamProvider.family<UserModel?, String>((ref, uid) {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.watchUser(uid).handleError((_) => null);
});

// ── Cached UserNotifier ───────────────────────────────────────────────────────

class UserNotifier extends StateNotifier<UserModel?> {
  final ProfileRepository _repo;

  UserNotifier(this._repo) : super(null);

  // ── Read ────────────────────────────────────────────────────────────────

  /// Loads user from Firestore once and caches in state.
  Future<void> load(String uid) async {
    final user = await _repo.getUser(uid);
    state = user;
  }

  // ── Write ───────────────────────────────────────────────────────────────

  /// Replaces the entire document and updates the in-memory cache.
  Future<void> update(UserModel user) async {
    await _repo.updateUser(user);
    state = user;
  }

  /// Performs a partial Firestore update and merges the fields into state.
  Future<void> updateField(String uid, Map<String, dynamic> fields) async {
    await _repo.updateField(uid, fields);
    final current = state;
    if (current != null) {
      // Reflect numeric / bool / String changes in cached state without
      // fetching the full document again.
      state = _applyFields(current, fields);
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  UserModel _applyFields(UserModel base, Map<String, dynamic> fields) {
    return base.copyWith(
      displayName: fields['displayName'] as String?,
      photoUrl: fields['photoUrl'] as String?,
      weight: (fields['weight'] as num?)?.toDouble(),
      height: (fields['height'] as num?)?.toDouble(),
      age: (fields['age'] as num?)?.toInt(),
      gender: fields['gender'] as String?,
      fitnessLevel: fields['fitnessLevel'] as String?,
      goals: fields['goals'] != null
          ? List<String>.from(fields['goals'] as List)
          : null,
      dailyCalorieGoal: (fields['dailyCalorieGoal'] as num?)?.toDouble(),
      dailyWaterGoal: (fields['dailyWaterGoal'] as num?)?.toDouble(),
      dailyStepGoal: (fields['dailyStepGoal'] as num?)?.toInt(),
      dailySleepGoal: (fields['dailySleepGoal'] as num?)?.toDouble(),
      notificationsEnabled: fields['notificationsEnabled'] as bool?,
      units: fields['units'] as String?,
      isDarkMode: fields['isDarkMode'] as bool?,
    );
  }
}

final currentUserProvider =
    StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  return UserNotifier(ref.watch(profileRepositoryProvider));
});
