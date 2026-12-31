import 'package:flutter/foundation.dart';

import '../models/auth_session.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';

/// Authentication state phases.
enum AuthPhase {
  loading,
  authenticated,
  unauthenticated,
  profileRequired, // Authenticated but no profile document (orphaned account)
}

/// Manages authentication state and user profile.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthPhase _phase = AuthPhase.loading;
  UserProfile? _profile;
  String? _error;

  AuthProvider(this._repository) {
    _init();
  }

  AuthPhase get phase => _phase;
  UserProfile? get profile => _profile;
  String? get error => _error;
  bool get isAuthenticated => _phase == AuthPhase.authenticated;
  bool get isProfileRequired => _phase == AuthPhase.profileRequired;

  Future<void> _init() async {
    _repository.watchAuthState().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(AuthSession? session) {
    if (session == null) {
      _phase = AuthPhase.unauthenticated;
      _profile = null;
      notifyListeners();
      return;
    }

    // User is authenticated; load their profile
    _loadProfile(session.uid);
  }

  Future<void> _loadProfile(String uid) async {
    try {
      _phase = AuthPhase.loading;
      notifyListeners();

      final profile = await _repository.loadProfile(uid);
      if (profile == null) {
        // Orphaned account: authenticated but no profile document
        _phase = AuthPhase.profileRequired;
      } else {
        _profile = profile;
        _phase = AuthPhase.authenticated;
      }
    } catch (e) {
      _error = 'Failed to load profile: $e';
      _phase = AuthPhase.unauthenticated;
    }
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    _error = null;
    notifyListeners();
    try {
      await _repository.signIn(email: email, password: password);
      // Profile will be loaded via auth state stream
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    _error = null;
    notifyListeners();
    try {
      await _repository.register(
        displayName: displayName,
        email: email,
        password: password,
      );
      // Profile will be loaded via auth state stream
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    _error = null;
    notifyListeners();
    try {
      await _repository.sendPasswordReset(email);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      _phase = AuthPhase.unauthenticated;
      _profile = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String displayName,
    String? phone,
  }) async {
    _error = null;
    notifyListeners();
    try {
      await _repository.updateProfile(displayName: displayName, phone: phone);
      if (_profile != null) {
        _profile = UserProfile(
          uid: _profile!.uid,
          displayName: displayName,
          email: _profile!.email,
          phone: phone,
          createdAt: _profile!.createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Complete profile for an orphaned account (authenticated but no profile doc).
  Future<void> completeProfile({
    required String displayName,
    String? phone,
  }) async {
    _error = null;
    notifyListeners();
    try {
      // Get current auth session UID and email
      // Note: In a real implementation, we'd get this from the auth state
      // For now, this method will be called after we know the UID
      // This is a placeholder for Day 1; Day 3 will implement fully
      throw UnimplementedError(
        'Complete profile recovery to be implemented in Day 3',
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
