import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hospital_ops_mobile/models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserProfile?> signInWithEmailAndPassword(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    final user = credential.user;
    if (user == null) return null;

    final existingProfile = await _loadUserProfile(user.uid);
    if (existingProfile != null) {
      return existingProfile;
    }

    final newProfile = UserProfile(
      uid: user.uid,
      name: user.displayName ?? user.email?.split('@').first ?? 'Hospital User',
      email: user.email ?? '',
      role: 'Hospital Staff',
      createdAt: DateTime.now(),
    );

    await createUserProfile(newProfile);
    return newProfile;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserProfile?> _loadUserProfile(String? uid) async {
    if (uid == null) return null;
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      return null;
    }
    return UserProfile.fromMap(doc.data() ?? {}, uid);
  }

  Future<UserProfile?> getCurrentUserProfile() async {
    return _loadUserProfile(currentUser?.uid);
  }

  Future<void> createUserProfile(UserProfile profile) async {
    await _firestore.collection('users').doc(profile.uid).set(profile.toMap());
  }
}
