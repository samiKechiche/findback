/// Private user profile stored in Firestore at `users/{uid}`.
/// Never publicly readable; only the owner can access their own document.
class UserProfile {
  final String uid;
  final String displayName;
  final String email;
  final String? phone;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.phone,
    required this.createdAt,
  });

  bool get hasPhone => phone != null && phone!.isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'phone': phone ?? '',
      'createdAt': createdAt,
    };
  }

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    return UserProfile(
      uid: uid,
      displayName: map['displayName'] as String,
      email: map['email'] as String,
      phone: (map['phone'] as String?)?.isNotEmpty == true
          ? map['phone'] as String
          : null,
      createdAt: map['createdAt'] as DateTime,
    );
  }
}
