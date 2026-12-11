import '../../enums/auth_role.dart';

/// Pure domain entity representing shared authenticated user information
/// across listener and artist flows.
class UserEntity {
  static const Object _unset = Object();

  final String uid;
  final String email;
  final AuthRole role;
  final String displayName;
  final String? photoUrl;
  final bool isProfileComplete;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.role,
    required this.displayName,
    this.photoUrl,
    this.isProfileComplete = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a copy of this [UserEntity] with optional updated fields.
  ///
  /// Passing `photoUrl: null` explicitly clears [photoUrl], whereas omitting
  /// [photoUrl] preserves the existing value.
  UserEntity copyWith({
    String? uid,
    String? email,
    AuthRole? role,
    String? displayName,
    Object? photoUrl = _unset,
    bool? isProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      displayName: displayName ?? this.displayName,
      photoUrl: identical(photoUrl, _unset)
          ? this.photoUrl
          : photoUrl as String?,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity &&
        other.uid == uid &&
        other.email == email &&
        other.role == role &&
        other.displayName == displayName &&
        other.photoUrl == photoUrl &&
        other.isProfileComplete == isProfileComplete &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        uid,
        email,
        role,
        displayName,
        photoUrl,
        isProfileComplete,
        createdAt,
        updatedAt,
      );

  @override
  String toString() {
    return 'UserEntity('
        'uid: $uid, '
        'email: $email, '
        'role: ${role.name}, '
        'displayName: $displayName, '
        'photoUrl: $photoUrl, '
        'isProfileComplete: $isProfileComplete, '
        'createdAt: $createdAt, '
        'updatedAt: $updatedAt'
        ')';
  }
}
