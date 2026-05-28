import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/ai_service.dart';
import '../../../shared/models/chat_message_model.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/models/workout_plan_model.dart';
import '../data/ai_coach_repository.dart';

// ── Repository provider ────────────────────────────────────────────────────────

final aiCoachRepositoryProvider = Provider<AiCoachRepository>((ref) {
  return AiCoachRepository();
});

// ── Real-time chat history stream ──────────────────────────────────────────────

/// Emits the last 50 messages for [uid] ordered oldest→newest.
final chatHistoryProvider =
    StreamProvider.family<List<ChatMessageModel>, String>((ref, uid) {
  final repo = ref.watch(aiCoachRepositoryProvider);
  return repo.watchMessages(uid);
});

// ── Chat state ─────────────────────────────────────────────────────────────────

class AiChatState {
  final bool isLoading;
  final String? error;

  const AiChatState({this.isLoading = false, this.error});

  AiChatState copyWith({bool? isLoading, String? error}) => AiChatState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  AiChatState clearError() => AiChatState(isLoading: isLoading);
}

// ── Notifier ───────────────────────────────────────────────────────────────────

class AiChatNotifier extends StateNotifier<AiChatState> {
  final AiCoachRepository _repo;
  static const _uuid = Uuid();

  AiChatNotifier(this._repo) : super(const AiChatState());

  /// Sends [text] to the AI coach and saves both the user message and AI reply.
  Future<void> sendMessage({
    required String uid,
    required String text,
    required UserModel user,
    required String? apiKey,
  }) async {
    if (text.trim().isEmpty) return;

    // 1. Persist user message immediately.
    final userMsg = ChatMessageModel(
      id: _uuid.v4(),
      userId: uid,
      text: text.trim(),
      isAI: false,
      timestamp: DateTime.now(),
    );
    await _repo.saveMessage(userMsg);

    // 2. Set loading.
    state = state.copyWith(isLoading: true, error: null);

    try {
      // 3. Fetch the last 10 persisted messages for conversation context.
      final history = await _buildConversationHistory(uid);

      // 4. Call the AI.
      final service = AiService(apiKey: apiKey ?? '');
      final aiText = await service.sendMessage(
        user: user,
        conversationHistory: history,
        userMessage: text.trim(),
      );

      // 5. Try to extract a structured workout plan from the AI response.
      final plan = _extractWorkoutPlan(aiText);
      final displayText = plan != null
          ? _extractDisplayText(aiText, plan)
          : aiText;

      // 6. Save AI reply (with plan data when present).
      final aiMsg = ChatMessageModel(
        id: _uuid.v4(),
        userId: uid,
        text: displayText,
        isAI: true,
        timestamp: DateTime.now(),
        workoutPlanData: plan?.toMap(),
      );
      await _repo.saveMessage(aiMsg);
    } catch (e) {
      state = state.copyWith(error: 'Failed to get AI response: $e');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Persists an AI-generated workout plan to the user's Firestore collection.
  Future<void> saveWorkoutPlan({
    required String uid,
    required WorkoutPlanModel plan,
  }) async {
    await _repo.saveWorkoutPlan(uid, plan);
  }

  /// Deletes all messages from Firestore and resets the notifier state.
  Future<void> clearHistory(String uid) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.clearHistory(uid);
    } catch (e) {
      state = state.copyWith(error: 'Failed to clear history: $e');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void clearError() => state = state.clearError();

  // ── Private helpers ─────────────────────────────────────────────────────────

  Future<List<Map<String, String>>> _buildConversationHistory(
      String uid) async {
    final stream = _repo.watchMessages(uid);
    final messages = await stream.first;

    final prior = messages.length > 1
        ? messages.sublist(0, messages.length - 1)
        : <ChatMessageModel>[];
    final context =
        prior.length > 9 ? prior.sublist(prior.length - 9) : prior;

    return context
        .map((m) => {
              'role': m.isAI ? 'assistant' : 'user',
              // Use only the text part (not plan JSON) for conversation context.
              'content': m.text,
            })
        .toList();
  }

  /// Looks for a <WORKOUT_JSON>…</WORKOUT_JSON> block in [aiText].
  /// Returns a parsed [WorkoutPlanModel] or null if none found.
  WorkoutPlanModel? _extractWorkoutPlan(String aiText) {
    final regex =
        RegExp(r'<WORKOUT_JSON>\s*([\s\S]*?)\s*</WORKOUT_JSON>');
    final match = regex.firstMatch(aiText);
    if (match == null) return null;

    final jsonStr = match.group(1)!.trim();
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      if (!map.containsKey('weekly_schedule')) return null;
      return WorkoutPlanModel.fromMap(map);
    } catch (_) {
      return null;
    }
  }

  /// Returns the text before the <WORKOUT_JSON> tag, falling back to
  /// the plan's own [introText] or a default message.
  String _extractDisplayText(String aiText, WorkoutPlanModel plan) {
    final idx = aiText.indexOf('<WORKOUT_JSON>');
    if (idx > 0) {
      final before = aiText.substring(0, idx).trim();
      if (before.isNotEmpty) return before;
    }
    if (plan.introText.isNotEmpty) return plan.introText;
    return 'Here is your personalized workout plan! 💪';
  }
}

// ── Provider ───────────────────────────────────────────────────────────────────

final aiChatNotifierProvider =
    StateNotifierProvider<AiChatNotifier, AiChatState>((ref) {
  return AiChatNotifier(ref.watch(aiCoachRepositoryProvider));
});
