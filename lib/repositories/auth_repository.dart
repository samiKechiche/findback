import '../models/auth_session.dart';
import '../models/user_profile.dart';

/// Abstract contract for authentication operations.
/// Implementations must not leak Firebase types (e.g., [User]) to the application layer.
abstract class AuthRepository {
  /// Stream of authentication state changes, mapped to pure-Dart [AuthSession].
  Stream<AuthSession?> watchAuthState();

  /// Register a new user with email and password, and create their profile document.
  /// Returns the [AuthSession] of the newly created user (uid, email).
  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
  });

  /// Sign in with email and password.
  Future<void> signIn({required String email, required String password});

  /// Send a password reset email.
  Future<void> sendPasswordReset(String email);

  /// Sign out the current user.
  Future<void> signOut();

  /// Load the current user's profile from Firestore.
  /// Returns null if the profile document does not exist (orphaned account).
  Future<UserProfile?> loadProfile(String uid);

  /// Update the current user's display name and optional phone number.
  Future<void> updateProfile({required String displayName, String? phone});

  /// Create a missing profile document for an already-authenticated user.
  /// Used for registration recovery when the profile write failed after Auth user creation.
  /// The repository should determine the current user's UID and email internally.
  /// Returns the [AuthSession] of the current user after profile creation.
  Future<AuthSession> createProfileForExistingUser({
    required String displayName,
    String? phone,
  });
}
