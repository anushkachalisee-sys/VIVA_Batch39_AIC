/// Pure domain entity representing listener-specific profile data stored in
/// `listenerProfiles/{uid}`, separated from shared account identity in
/// `users/{uid}`.
class ListenerProfileEntity {
  static const Object _unset = Object();

  final String uid;
  final String? username;
  final String? bio;
  final String? location;
  final bool isListenerProfileComplete;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ListenerProfileEntity({
    required this.uid,
    this.username,
    this.bio,
    this.location,
    this.isListenerProfileComplete = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Whether a non-empty username has been set on this listener profile.
  bool get hasUsername => username != null && username!.trim().isNotEmpty;

  /// Creates a copy of this [ListenerProfileEntity] with optional updates.
  ///
  /// Passing `null` for nullable fields ([username], [bio], [location])
  /// explicitly clears them, whereas omitting them preserves existing values.
  ListenerProfileEntity copyWith({
    String? uid,
    Object? username = _unset,
    Object? bio = _unset,
    Object? location = _unset,
    bool? isListenerProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ListenerProfileEntity(
      uid: uid ?? this.uid,
      username: identical(username, _unset)
          ? this.username
          : username as String?,
      bio: identical(bio, _unset) ? this.bio : bio as String?,
      location: identical(location, _unset)
          ? this.location
          : location as String?,
      isListenerProfileComplete:
          isListenerProfileComplete ?? this.isListenerProfileComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ListenerProfileEntity &&
        other.uid == uid &&
        other.username == username &&
        other.bio == bio &&
        other.location == location &&
        other.isListenerProfileComplete == isListenerProfileComplete &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        uid,
        username,
        bio,
        location,
        isListenerProfileComplete,
        createdAt,
        updatedAt,
      );

  @override
  String toString() {
    return 'ListenerProfileEntity('
        'uid: $uid, '
        'username: $username, '
        'bio: $bio, '
        'location: $location, '
        'isListenerProfileComplete: $isListenerProfileComplete, '
        'createdAt: $createdAt, '
        'updatedAt: $updatedAt'
        ')';
  }
}
