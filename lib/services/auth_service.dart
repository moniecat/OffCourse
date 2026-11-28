import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';
import 'result_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore = FirestoreService();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User?> signUp(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  Future<User?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not signed in');
    await user.updatePassword(newPassword);
  }

  /// Deletes Firestore data first, then the Auth account
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not signed in');

    // 1. Delete the user's scores (RA 10173 right to erasure, SDD gap G3)
    await ResultService.deleteAllForUser(user.uid);

    // 2. Delete Firestore document so they disappear from Leaderboards
    await _firestore.deleteUserRecord(user.uid);

    // 3. Delete the actual Auth account
    await user.delete();
  }
}