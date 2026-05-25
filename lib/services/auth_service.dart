import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthService {
  AuthService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> ensureSignedIn() async {
    final current = _auth.currentUser;
    if (current != null) {
      await _syncUser(current);
      return;
    }
    final credential = await _auth.signInAnonymously();
    await _syncUser(credential.user);
  }

  Future<void> _syncUser(User? user) async {
    if (user == null) return;
    await _db.collection('users').doc(user.uid).set({
      'id': user.uid,
      'name': user.displayName?.trim().isNotEmpty == true
          ? user.displayName
          : 'Guest Reader',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
    }, SetOptions(merge: true));
  }

  Stream<AppUser?> watchCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);
    return _db.collection('users').doc(user.uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return AppUser.fromSnapshot(snapshot);
    });
  }
}
