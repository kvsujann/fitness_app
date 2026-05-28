import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../profile/providers/profile_provider.dart';

// ── Keys ──────────────────────────────────────────────────────────────────────

const _kDarkMode = 'settings_dark_mode';
const _kApiKey = 'settings_ai_api_key';
const _kUnits = 'settings_units';

// ── State ─────────────────────────────────────────────────────────────────────

class SettingsState {
  final bool isDarkMode;
  final String? aiApiKey;
  final String units; // 'metric' | 'imperial'

  const SettingsState({
    this.isDarkMode = false,
    this.aiApiKey,
    this.units = 'metric',
  });

  SettingsState copyWith({
    bool? isDarkMode,
    String? aiApiKey,
    bool clearApiKey = false,
    String? units,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      aiApiKey: clearApiKey ? null : (aiApiKey ?? this.aiApiKey),
      units: units ?? this.units,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<SettingsState> {
  final Ref _ref;

  SettingsNotifier(this._ref) : super(const SettingsState()) {
    loadSettings();
  }

  // ── Persistence helpers ───────────────────────────────────────────────────

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ── Public methods ────────────────────────────────────────────────────────

  /// Reads all stored settings from SharedPreferences and populates state.
  Future<void> loadSettings() async {
    final prefs = await _prefs;
    state = SettingsState(
      isDarkMode: prefs.getBool(_kDarkMode) ?? false,
      aiApiKey: prefs.getString(_kApiKey),
      units: prefs.getString(_kUnits) ?? 'metric',
    );
  }

  /// Persists the dark-mode flag locally and syncs to Firestore.
  Future<void> setDarkMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_kDarkMode, value);
    state = state.copyWith(isDarkMode: value);
    _syncToFirestore({'isDarkMode': value});
  }

  /// Saves the Anthropic API key to SharedPreferences (never sent to Firestore).
  Future<void> setApiKey(String? key) async {
    final prefs = await _prefs;
    if (key == null || key.isEmpty) {
      await prefs.remove(_kApiKey);
      state = state.copyWith(clearApiKey: true);
    } else {
      await prefs.setString(_kApiKey, key);
      state = state.copyWith(aiApiKey: key);
    }
  }

  /// Persists units preference locally and syncs to Firestore.
  Future<void> setUnits(String units) async {
    final prefs = await _prefs;
    await prefs.setString(_kUnits, units);
    state = state.copyWith(units: units);
    _syncToFirestore({'units': units});
  }

  // ── Firestore sync ────────────────────────────────────────────────────────

  void _syncToFirestore(Map<String, dynamic> fields) {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;
    _ref
        .read(currentUserProvider.notifier)
        .updateField(user.uid, fields)
        .ignore();
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref);
});
