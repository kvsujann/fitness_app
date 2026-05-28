import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../shared/models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final GoogleSignIn _googleSignIn;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ── Email / Password ──────────────────────────────────────────────────────

  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final firebaseUser = cred.user;
    if (firebaseUser == null) throw Exception('Sign up failed: no user returned');

    await firebaseUser.updateDisplayName(displayName);
    final user = UserModel(
      uid: firebaseUser.uid,
      email: email,
      displayName: displayName,
      createdAt: DateTime.now(),
    );
    await _saveUserToFirestore(user);
    return user;
  }

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final firebaseUser = cred.user;
    if (firebaseUser == null) throw Exception('Sign in failed: no user returned');
    return _getOrCreateUser(firebaseUser);
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────

  Future<UserModel> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google sign-in cancelled');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    final firebaseUser = cred.user;
    if (firebaseUser == null) throw Exception('Google sign-in failed: no user returned');
    return _getOrCreateUser(firebaseUser);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<UserModel> _getOrCreateUser(User firebaseUser) async {
    final doc =
        await _db.collection('users').doc(firebaseUser.uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc.data()!);
    }
    final user = UserModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName:
          firebaseUser.displayName ?? firebaseUser.email?.split('@').first ?? 'User',
      photoUrl: firebaseUser.photoURL,
      createdAt: DateTime.now(),
    );
    await _saveUserToFirestore(user);
    return user;
  }

  Future<void> _saveUserToFirestore(UserModel user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toFirestore(), SetOptions(merge: true));
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> deleteAccount() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;
    // Delete Firestore data first
    final batch = _db.batch();
    batch.delete(_db.collection('users').doc(currentUser.uid));
    await batch.commit();
    await currentUser.delete();
  }
}
