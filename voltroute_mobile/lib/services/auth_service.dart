import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseDatabase.instance;

  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  static Future<UserCredential> signUp(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _db.ref('users/${cred.user!.uid}').set({
      'uid': cred.user!.uid,
      'name': name,
      'email': email,
      'photoURL': '',
      'role': 'user',
      'preferredState': 'Kerala',
      'defaultVehicleId': null,
      'createdAt': DateTime.now().toIso8601String(),
    });
    return cred;
  }

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  static Future<void> signOut() => _auth.signOut();

  static Future<Map<String, dynamic>?> getProfile(String uid) async {
    final snap = await _db.ref('users/$uid').get();
    if (!snap.exists) return null;
    return Map<String, dynamic>.from(snap.value as Map);
  }

  static Future<void> updateProfile(String uid, Map<String, dynamic> updates) async {
    await _db.ref('users/$uid').update({
      ...updates,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
