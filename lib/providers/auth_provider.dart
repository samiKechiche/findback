import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/auth_session.dart';
import '../models/user_profile.dart' show UserProfile;
import '../repositories/auth_repository.dart';

/// Authentication state phases.
enum AuthPhase {
  loading,
  authenticated,
  unauthenticated,
  profileRequired, // Authenticated but no profile document (orphaned account)
}

/// Error type for profile loading failures.
class ProfileLoadException implements Exception {
  final String message;
  const ProfileLoadException(this.message);
  @override
  String toString() => 'ProfileLoadException: $message';
}

/// Manages authentication state and user profile.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthPhase _phase = AuthPhase.loading;
  UserProfile? _profile;
  String? _error;
  ProfileLoadException? _profileLoadError;
  int _generation = 0; // Monotonically increasing request generation for race condition prevention
  late final Stream<AuthSession?> _authStream;
  StreamSubscription<AuthSession?>? _authSubscription;
  bool _registrationInProgress = false;
  AuthSession? _lastAuthSession; // Cache last known auth session for retries

  AuthProvider(this._repository) {
    _init();
  }

  AuthPhase get phase => _phase;
  UserProfile? get profile => _profile;
  String? get error => _error;
  ProfileLoadException? get profileLoadError => _profileLoadError;
  bool get isAuthenticated => _phase == AuthPhase.authenticated;
  bool get isProfileRequired => _phase == AuthPhase.profileRequired;
  bool get hasProfileLoadError => _profileLoadError != null;

  Future<void> _init() async {
    _authStream = _repository.watchAuthState();
    _authSubscription = _authStream.listen(_onAuthStateChanged);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _onAuthStateChanged(AuthSession? session) {
    // Cache the last known auth session for retries
    if (session != null) {
      _lastAuthSession = session;
    }

    // Ignore auth state changes during registration - registration handles its own flow
    if (_registrationInProgress) {
      return;
    }

    // Increment generation to invalidate any in-flight profile loads
    _generation++;
    final currentGeneration = _generation;

    if (session == null) {
      _phase = AuthPhase.unauthenticated;
      _profile = null;
      _profileLoadError = null;
      _lastAuthSession = null;
      notifyListeners();
      return;
    }

    // User is authenticated; load their profile
    _loadProfile(session.uid, currentGeneration);
  }

  Future<void> _loadProfile(String uid, int generation) async {
    try {
      _phase = AuthPhase.loading;
      _profileLoadError = null;
      notifyListeners();

      final profile = await _repository.loadProfile(uid);

      // Check if this request is still current (not superseded by a newer auth event)
      if (generation != _generation) {
        return; // Stale request, discard result
      }

      if (profile == null) {
        // Orphaned account: authenticated but no profile document
        _profile = null;
        _phase = AuthPhase.profileRequired;
      } else {
        _profile = profile;
        _phase = AuthPhase.authenticated;
      }
    } catch (e) {
      if (generation == _generation) {
        _profileLoadError = ProfileLoadException('Failed to load profile: $e');
        _phase = AuthPhase.profileRequired; // Keep authenticated but show error
        _profile = null;
      }
    }
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    _error = null;
    _profileLoadError = null;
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

  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    _error = null;
    _profileLoadError = null;
    _registrationInProgress = true;
    notifyListeners();
    try {
      // Repository creates auth user AND writes profile atomically
      final session = await _repository.register(
        displayName: displayName,
        email: email,
        password: password,
      );

      // Registration succeeded - profile already exists in Firestore
      // Invalidate any stale auth stream events and explicitly load the profile
      _registrationInProgress = false;
      _generation++;
      final currentGeneration = _generation;

      final profile = await _repository.loadProfile(session.uid);

      if (currentGeneration != _generation) {
        return session; // Another auth event superseded, but registration succeeded
      }

      if (profile == null) {
        // Should not happen since repository just created it, but handle gracefully
        _profile = null;
        _phase = AuthPhase.profileRequired;
        _profileLoadError = ProfileLoadException(
          'Profile was created but could not be loaded. Please complete your profile.',
        );
      } else {
        _profile = profile;
        _phase = AuthPhase.authenticated;
      }
      notifyListeners();
      return session;
    } catch (e) {
      _registrationInProgress = false;
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      // Ensure flag is reset even if an unexpected error occurs after the explicit reset
      _registrationInProgress = false;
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
      _profileLoadError = null;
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
    _profileLoadError = null;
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
    _profileLoadError = null;
    notifyListeners();
    try {
      final session = await _repository.createProfileForExistingUser(
        displayName: displayName,
        phone: phone,
      );

      // Profile created successfully - explicitly load it and transition to authenticated
      // Do NOT rely on auth state stream (no new event fires after Firestore write)
      _generation++;
      final currentGeneration = _generation;

      UserProfile? profile;
      try {
        profile = await _repository.loadProfile(session.uid);
      } on Exception catch (e) {
        if (currentGeneration != _generation) {
          return; // Superseded by newer auth event
        }
        // Profile created but failed to load - distinct error, user remains authenticated
        _profile = null;
        _phase = AuthPhase.profileRequired;
        _profileLoadError = ProfileLoadException(
          'Profile was created but could not be loaded: $e. Please retry.',
        );
        notifyListeners();
        return;
      }

      if (currentGeneration != _generation) {
        return; // Superseded by newer auth event
      }

      if (profile == null) {
        _profile = null;
        _phase = AuthPhase.profileRequired;
        _profileLoadError = ProfileLoadException(
          'Profile was created but could not be loaded. Please retry.',
        );
      } else {
        _profile = profile;
        _phase = AuthPhase.authenticated;
      }
      notifyListeners();
    } catch (e) {
      // Profile creation failed
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _error = null;
    _profileLoadError = null;
    notifyListeners();
  }

  /// Retry loading the profile after a profile loading error.
  /// Used when completeProfile succeeded but profile load failed.
  Future<void> retryProfileLoad() async {
    if (_phase != AuthPhase.profileRequired || _profileLoadError == null) {
      return; // No profile load error to retry
    }

    final session = _lastAuthSession;
    if (session == null) {
      _profileLoadError = ProfileLoadException(
        'No active session to retry. Please sign in again.',
      );
      notifyListeners();
      return;
    }

    _profileLoadError = null;
    _phase = AuthPhase.loading;
    notifyListeners();

    _generation++;
    final currentGeneration = _generation;

    try {
      final profile = await _repository.loadProfile(session.uid);

      if (currentGeneration != _generation) {
        return; // Superseded by newer auth event
      }

      if (profile == null) {
        _profile = null;
        _phase = AuthPhase.profileRequired;
        _profileLoadError = ProfileLoadException(
          'Profile still not found. Please complete your profile.',
        );
      } else {
        _profile = profile;
        _phase = AuthPhase.authenticated;
        _profileLoadError = null;
      }
      notifyListeners();
    } on Exception catch (e) {
      if (currentGeneration == _generation) {
        _profileLoadError = ProfileLoadException('Retry failed: $e');
        _phase = AuthPhase.profileRequired;
        notifyListeners();
      }
    }
  }
}
