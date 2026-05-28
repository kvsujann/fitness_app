import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/user_model.dart';

/// Manages all Firestore read/write operations for the user profile.
/// Collection path: users/{uid}
class ProfileRepository {
  final FirebaseFirestore _db;

  ProfileRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  // ── Internal helpers ──────────────────────────────────────────────────────

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  // ── Public API ────────────────────────────────────────────────────────────

  /// Returns a real-time stream of the user document.
  /// Emits a new [UserModel] every time Firestore data changes.
  Stream<UserModel> watchUser(String uid) {
    return _userDoc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        throw Exception('User document $uid not found');
      }
      return UserModel.fromFirestore(snap.data()!);
    });
  }

  /// Overwrites the entire user document with [user]'s Firestore map.
  /// Uses merge: true so Firestore-only fields aren't accidentally cleared.
  Future<void> updateUser(UserModel user) async {
    await _userDoc(user.uid).set(user.toFirestore(), SetOptions(merge: true));
  }

  /// Performs a partial field update without reading the document first.
  Future<void> updateField(String uid, Map<String, dynamic> fields) async {
    await _userDoc(uid).update(fields);
  }

  /// Reads the user document once and returns a [UserModel], or null if
  /// the document does not exist.
  Future<UserModel?> getUser(String uid) async {
    final snap = await _userDoc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return UserModel.fromFirestore(snap.data()!);
  }
}
