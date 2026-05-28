import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/chat_message_model.dart';
import '../../../shared/models/workout_plan_model.dart';

/// Manages the persisted chat history in Firestore.
///
/// Collection path: users/{uid}/chat_messages/{messageId}
/// Documents are ordered by timestamp ascending so the newest message
/// is always at the bottom of the UI list.
class AiCoachRepository {
  final FirebaseFirestore _db;

  AiCoachRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  // ── Internal helpers ────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _chatCol(String uid) =>
      _db.collection('users').doc(uid).collection('chat_messages');

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Real-time stream of the last 50 messages ordered oldest → newest.
  /// The UI should display them in this order (newest at the bottom).
  Stream<List<ChatMessageModel>> watchMessages(String uid) {
    return _chatCol(uid)
        .orderBy('timestamp', descending: false)
        .limitToLast(50)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ChatMessageModel.fromFirestore(doc.data()))
              .toList(),
        );
  }

  /// Persists a single [ChatMessageModel] to Firestore.
  /// Uses the message's own [id] as the document ID so that duplicate saves
  /// are idempotent.
  Future<void> saveMessage(ChatMessageModel message) async {
    await _chatCol(message.userId)
        .doc(message.id)
        .set(message.toFirestore());
  }

  // ── Workout plans ───────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _plansCol(String uid) =>
      _db.collection('users').doc(uid).collection('workout_plans');

  /// Saves an AI-generated [WorkoutPlanModel] to Firestore.
  Future<void> saveWorkoutPlan(String uid, WorkoutPlanModel plan) async {
    await _plansCol(uid).doc(plan.id).set(plan.toMap());
  }

  /// Deletes every message document in the user's chat subcollection.
  /// Firestore does not support collection-level deletes, so this batches
  /// individual document deletions in groups of 500 (Firestore batch limit).
  Future<void> clearHistory(String uid) async {
    const batchSize = 500;
    QuerySnapshot<Map<String, dynamic>> snap;

    do {
      snap = await _chatCol(uid).limit(batchSize).get();
      if (snap.docs.isEmpty) break;

      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } while (snap.docs.length == batchSize);
  }
}
