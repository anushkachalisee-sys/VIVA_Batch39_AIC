import '../../enums/auth_role.dart';

/// Pure domain entity representing shared authenticated user information
/// across listener and artist flows.
class UserEntity {
  static const Object _unset = Object();

  final String uid;
  final String email;
  final AuthRole role;
  final String displayName;
  final String? username;
  final String? bio;
  final String? location;
  final String? photoUrl;
  final bool isProfileComplete;
  final bool isListenerProfileComplete;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.role,
    required this.displayName,
    this.username,
    this.bio,
    this.location,
    this.photoUrl,
    this.isProfileComplete = false,
    this.isListenerProfileComplete = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Alias for [photoUrl] representing the user's profile avatar URL.
  String? get avatarUrl => photoUrl;

  /// Whether the required listener profile fields (`displayName` and `username`)
  /// have been populated.
  bool get hasRequiredListenerProfileFields =>
      displayName.trim().isNotEmpty &&
      username != null &&
      username!.trim().isNotEmpty;

  /// Whether the listener profile itself is complete, kept distinct from the
  /// US05 music preferences completion flag ([isProfileComplete]).
  bool get hasCompletedListenerProfile =>
      isListenerProfileComplete || hasRequiredListenerProfileFields;

  /// Creates a copy of this [UserEntity] with optional updated fields.
  ///
  /// Passing `null` for nullable fields ([username], [bio], [location],
  /// [photoUrl]) explicitly clears them, whereas omitting them preserves
  /// the existing values.
  UserEntity copyWith({
    String? uid,
    String? email,
    AuthRole? role,
    String? displayName,
    Object? username = _unset,
    Object? bio = _unset,
    Object? location = _unset,
    Object? photoUrl = _unset,
    bool? isProfileComplete,
    bool? isListenerProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      displayName: displayName ?? this.displayName,
      username: identical(username, _unset)
          ? this.username
          : username as String?,
      bio: identical(bio, _unset) ? this.bio : bio as String?,
      location: identical(location, _unset)
          ? this.location
          : location as String?,
      photoUrl: identical(photoUrl, _unset)
          ? this.photoUrl
          : photoUrl as String?,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      isListenerProfileComplete:
          isListenerProfileComplete ?? this.isListenerProfileComplete,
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
        other.username == username &&
        other.bio == bio &&
        other.location == location &&
        other.photoUrl == photoUrl &&
        other.isProfileComplete == isProfileComplete &&
        other.isListenerProfileComplete == isListenerProfileComplete &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        uid,
        email,
        role,
        displayName,
        username,
        bio,
        location,
        photoUrl,
        isProfileComplete,
        isListenerProfileComplete,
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
        'username: $username, '
        'bio: $bio, '
        'location: $location, '
        'photoUrl: $photoUrl, '
        'isProfileComplete: $isProfileComplete, '
        'isListenerProfileComplete: $isListenerProfileComplete, '
        'createdAt: $createdAt, '
        'updatedAt: $updatedAt'
        ')';
  }
}
