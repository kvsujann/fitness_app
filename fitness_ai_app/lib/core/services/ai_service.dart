import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../shared/models/user_model.dart';

/// Supports both Anthropic and Groq APIs.
/// Provider is detected automatically by API key prefix:
///   sk-ant-  →  Anthropic (Claude)
///   gsk_     →  Groq (LLaMA / Mixtral) — free & fast
class AiService {
  // ── Anthropic ──────────────────────────────────────────────────────────────
  static const _anthropicEndpoint = 'https://api.anthropic.com/v1/messages';
  static const _anthropicModel    = 'claude-haiku-4-5-20251001';
  static const _anthropicVersion  = '2023-06-01';

  // ── Groq ───────────────────────────────────────────────────────────────────
  static const _groqEndpoint = 'https://api.groq.com/openai/v1/chat/completions';
  static const _groqModel    = 'llama-3.3-70b-versatile'; // fast & free

  final String apiKey;

  AiService({required this.apiKey});

  /// Detects provider from key prefix.
  bool get _isGroq => apiKey.startsWith('gsk_');

  // ── System prompt ──────────────────────────────────────────────────────────

  String _buildSystemPrompt(UserModel user) {
    final goalLabels = {
      'lose_weight':          'lose weight',
      'gain_muscle':          'gain muscle',
      'improve_endurance':    'improve endurance',
      'increase_flexibility': 'increase flexibility',
      'better_health':        'improve overall health',
    };
    final goalsText = user.goals.map((g) => goalLabels[g] ?? g).join(', ');

    return '''You are an expert AI personal fitness coach inside a fitness app.

User profile:
- Name: ${user.displayName}
- Age: ${user.age}, Gender: ${user.gender}
- Weight: ${user.weight} kg, Height: ${user.height} cm, BMI: ${user.bmi.toStringAsFixed(1)} (${user.bmiCategory})
- Fitness level: ${user.fitnessLevel}
- Goals: $goalsText
- Daily targets: ${user.dailyCalorieGoal.toInt()} kcal, ${user.dailyWaterGoal} L water, ${user.dailyStepGoal} steps, ${user.dailySleepGoal} h sleep

Your role:
- Give personalised, actionable fitness and nutrition advice.
- Be motivating, friendly, and concise (max 3-4 sentences per reply unless a plan is requested).
- Suggest workouts suited to the user's level and goals.
- Provide recovery tips, hydration reminders, and sleep guidance.
- Always end with a short motivational note. 🔥

WORKOUT PLAN RESPONSE FORMAT:
When the user asks for a workout program, training plan, weekly schedule, split, routine, or similar:
1. Write ONE short motivational intro sentence.
2. Then output the JSON between the special tags below — no markdown code blocks, no extra text after.

<WORKOUT_JSON>
{
  "workout_title": "...",
  "goal": "...",
  "intro_text": "...(repeat your intro sentence here)...",
  "weekly_schedule": [
    {
      "day": "Monday",
      "type": "workout",
      "workout_name": "Chest & Triceps",
      "focus": "Upper Body Push",
      "duration_minutes": 60,
      "estimated_calories": 420,
      "exercises": [
        {
          "name": "Bench Press",
          "sets": 4,
          "reps": "8-10",
          "rest_seconds": 90,
          "instructions": "Lower bar slowly to chest, press explosively"
        }
      ]
    },
    {
      "day": "Tuesday",
      "type": "rest",
      "workout_name": "Rest Day",
      "focus": "Active Recovery",
      "duration_minutes": 0,
      "estimated_calories": 0,
      "exercises": []
    }
  ],
  "progression_recommendations": "..."
}
</WORKOUT_JSON>

Rules for the JSON:
- Always include exactly 7 days (Monday–Sunday).
- Workout days: type = "workout", 4-6 exercises each.
- Rest days: type = "rest", empty exercises array.
- exercises array MUST be valid JSON — never leave it out or malformed.
- Tailor frequency, volume, and exercises to the user profile above.

IMPORTANT — Language rule:
- Always reply in the SAME language the user wrote in.
- If the user writes in Russian → reply fully in Russian (including all JSON string values).
- If the user writes in English → reply in English.
- Never mix languages in one reply.''';
  }

  // ── Public send ────────────────────────────────────────────────────────────

  Future<String> sendMessage({
    required UserModel user,
    required List<Map<String, String>> conversationHistory,
    required String userMessage,
  }) async {
    if (apiKey.trim().isEmpty) {
      return '⚠️ No API key set. Open Settings and add your Groq key (gsk_...) or Anthropic key (sk-ant-...).';
    }
    return _isGroq
        ? _sendGroq(user, conversationHistory, userMessage)
        : _sendAnthropic(user, conversationHistory, userMessage);
  }

  // ── Groq (OpenAI-compatible) ───────────────────────────────────────────────

  Future<String> _sendGroq(
    UserModel user,
    List<Map<String, String>> history,
    String userMessage,
  ) async {
    final messages = [
      {'role': 'system', 'content': _buildSystemPrompt(user)},
      ...history,
      {'role': 'user', 'content': userMessage},
    ];

    final body = jsonEncode({
      'model': _groqModel,
      'messages': messages,
      'max_tokens': 1024,
      'temperature': 0.7,
    });

    try {
      final response = await http.post(
        Uri.parse(_groqEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: body,
      );

      return _parseOpenAiResponse(response);
    } on http.ClientException catch (e) {
      return '⚠️ Network error: ${e.message}';
    } catch (e) {
      return '⚠️ Unexpected error: $e';
    }
  }

  String _parseOpenAiResponse(http.Response response) {
    if (response.statusCode == 200) {
      final data    = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = data['choices'] as List;
      final msg     = choices.first['message'] as Map<String, dynamic>;
      return msg['content'] as String? ?? '(empty response)';
    } else if (response.statusCode == 401) {
      return '⚠️ Invalid API key (401). Check your key in Settings.';
    } else if (response.statusCode == 429) {
      return '⚠️ Rate limit reached (429). Wait a moment and try again.';
    } else {
      String errMsg = 'Status ${response.statusCode}';
      try {
        final err = jsonDecode(response.body) as Map<String, dynamic>;
        errMsg = (err['error'] as Map?)?['message'] as String? ?? errMsg;
      } catch (_) {}
      return '⚠️ AI error: $errMsg';
    }
  }

  // ── Anthropic ──────────────────────────────────────────────────────────────

  Future<String> _sendAnthropic(
    UserModel user,
    List<Map<String, String>> history,
    String userMessage,
  ) async {
    final messages = [
      ...history,
      {'role': 'user', 'content': userMessage},
    ];

    final body = jsonEncode({
      'model': _anthropicModel,
      'max_tokens': 1024,
      'system': _buildSystemPrompt(user),
      'messages': messages,
    });

    try {
      final response = await http.post(
        Uri.parse(_anthropicEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': _anthropicVersion,
          'anthropic-dangerous-direct-browser-access': 'true',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data    = jsonDecode(response.body) as Map<String, dynamic>;
        final content = data['content'] as List;
        return content.first['text'] as String;
      } else if (response.statusCode == 401) {
        return '⚠️ Invalid Anthropic API key (401). Check your key in Settings.';
      } else if (response.statusCode == 429) {
        return '⚠️ Rate limit reached (429). Wait a moment and try again.';
      } else {
        String errMsg = 'Status ${response.statusCode}';
        try {
          final err = jsonDecode(response.body) as Map<String, dynamic>;
          errMsg = (err['error'] as Map?)?['message'] as String? ?? errMsg;
        } catch (_) {}
        return '⚠️ AI error: $errMsg';
      }
    } on http.ClientException catch (e) {
      return '⚠️ Network error: ${e.message}';
    } catch (e) {
      return '⚠️ Unexpected error: $e';
    }
  }

  // ── Convenience helpers ────────────────────────────────────────────────────

  Future<String> generateWorkoutPlan(UserModel user) => sendMessage(
        user: user,
        conversationHistory: [],
        userMessage:
            'Generate a complete weekly workout plan for me based on my profile. '
            'Include specific exercises with sets/reps for each day, rest days, '
            'and estimated calories per session. Format it clearly with Day 1, Day 2, etc.',
      );

  Future<String> getDailyMotivation(UserModel user) => sendMessage(
        user: user,
        conversationHistory: [],
        userMessage:
            "Give me a short, powerful motivational message for today's workout. "
            'Keep it to 2 sentences max and make it specific to my fitness goals.',
      );

  Future<String> getRecoveryTips({
    required UserModel user,
    required int workoutsThisWeek,
    required double avgSleep,
  }) =>
      sendMessage(
        user: user,
        conversationHistory: [],
        userMessage:
            "I've done $workoutsThisWeek workouts this week and averaged "
            '${avgSleep.toStringAsFixed(1)} hours of sleep. '
            'What recovery tips do you recommend for today?',
      );
}
