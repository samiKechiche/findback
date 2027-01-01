import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/auth_session.dart';
import '../models/user_profile.dart';
import 'auth_repository.dart';

/// Firebase implementation of [AuthRepository].
/// Firebase-specific types (User, DocumentSnapshot) never leak outside this class.
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<AuthSession?> watchAuthState() {
    return _auth.authStateChanges().map((User? user) {
      if (user == null) return null;
      return AuthSession(uid: user.uid, email: user.email ?? '');
    });
  }

  @override
  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    // Step 1: Create Firebase Auth user
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = userCredential.user;
    if (user == null) {
      throw Exception('Failed to create auth user');
    }

    // Step 2: Update the Auth user's display name (best effort)
    try {
      await user.updateDisplayName(displayName);
    } catch (_) {
      // Non-critical, continue
    }

    // Step 3: Create private Firestore profile document
    final profile = UserProfile(
      uid: user.uid,
      displayName: displayName,
      email: email,
      phone: null,
      createdAt: DateTime.now(),
    );

    // Use server timestamp for createdAt to satisfy Firestore rules (createdAt == request.time)
    final profileData = Map<String, dynamic>.from(profile.toMap());
    profileData['createdAt'] = FieldValue.serverTimestamp();

    try {
      await _firestore.collection('users').doc(user.uid).set(profileData);
    } catch (e) {
      // Step 4: If profile creation fails, attempt to clean up the Auth user
      try {
        await user.delete();
      } catch (_) {
        // Cleanup failed - the account remains orphaned
        // The app will detect this at next sign-in and route to Complete Profile
      }
      rethrow;
    }

    // Return the session for the newly created user
    return AuthSession(uid: user.uid, email: email);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    // Profile loading happens via auth state stream in AuthProvider
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<UserProfile?> loadProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = Map<String, dynamic>.from(doc.data()!);
    // Convert Firestore Timestamp to DateTime for the pure-Dart model
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      data['createdAt'] = createdAt.toDate();
    }
    return UserProfile.fromMap(uid, data);
  }

  @override
  Future<void> updateProfile({
    required String displayName,
    String? phone,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user');
    }

    // Update Auth display name
    await user.updateDisplayName(displayName);

    // Update Firestore profile
    final updates = <String, dynamic>{
      'displayName': displayName,
      'phone': phone ?? '',
    };

    await _firestore.collection('users').doc(user.uid).update(updates);
  }

  @override
  Future<AuthSession> createProfileForExistingUser({
    required String displayName,
    String? phone,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user');
    }

    final profile = UserProfile(
      uid: user.uid,
      displayName: displayName,
      email: user.email ?? '',
      phone: phone,
      createdAt: DateTime.now(),
    );

    // Use server timestamp for createdAt to satisfy Firestore rules (createdAt == request.time)
    final profileData = Map<String, dynamic>.from(profile.toMap());
    profileData['createdAt'] = FieldValue.serverTimestamp();

    await _firestore.collection('users').doc(user.uid).set(profileData);

    return AuthSession(uid: user.uid, email: user.email ?? '');
  }
}
