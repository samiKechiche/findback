/// Pure-Dart snapshot of the Firebase Authentication state.
/// This replaces the Firebase [User] object at the repository boundary.
class AuthSession {
  final String uid;
  final String email;

  const AuthSession({required this.uid, required this.email});
}
