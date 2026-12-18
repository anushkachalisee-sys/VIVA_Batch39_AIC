import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';
import '../../enums/auth_role.dart';

/// Data model for [UserEntity] supporting Cloud Firestore and map conversion.
class UserModel extends UserEntity {
  static const Object _unset = Object();

  /// Deterministic fallback used when a Firestore timestamp field is `null`
  /// (for example, on a locally cached snapshot before a server timestamp
  /// resolves). Invalid non-null values throw a [FormatException] instead.
  static final DateTime missingTimestampFallback =
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

  const UserModel({
    required super.uid,
    required super.email,
    required super.role,
    required super.displayName,
    super.username,
    super.bio,
    super.location,
    super.photoUrl,
    super.isProfileComplete = false,
    super.isListenerProfileComplete = false,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Creates a [UserModel] from a Firestore-compatible [map].
  ///
  /// Throws a [FormatException] if `uid` (and [documentId]) is missing/empty,
  /// if `role` is missing or unknown, or if `createdAt` / `updatedAt`
  /// contains a non-null value that is neither a [Timestamp] nor a [DateTime].
  /// Missing (`null`) timestamp values fall back to [missingTimestampFallback].
  factory UserModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final resolvedUid = _parseUid(map['uid'], documentId: documentId);

    return UserModel(
      uid: resolvedUid,
      email: _parseString(map['email'], fieldName: 'email'),
      role: _parseAuthRole(map['role']),
      displayName: _parseString(map['displayName'], fieldName: 'displayName'),
      username: _parseOptionalString(map['username'], fieldName: 'username'),
      bio: _parseOptionalString(map['bio'], fieldName: 'bio'),
      location: _parseOptionalString(map['location'], fieldName: 'location'),
      photoUrl: _parseOptionalString(
        map['photoUrl'] ?? map['avatarUrl'],
        fieldName: 'photoUrl',
      ),
      isProfileComplete: _parseBool(
        map['isProfileComplete'],
        fieldName: 'isProfileComplete',
      ),
      isListenerProfileComplete: _parseBool(
        map['isListenerProfileComplete'],
        fieldName: 'isListenerProfileComplete',
      ),
      createdAt: _parseDateTime(map['createdAt'], fieldName: 'createdAt'),
      updatedAt: _parseDateTime(map['updatedAt'], fieldName: 'updatedAt'),
    );
  }

  /// Creates a [UserModel] from a Cloud Firestore [DocumentSnapshot].
  ///
  /// Throws a [FormatException] if the document does not exist or has no data.
  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw FormatException(
        'User document "${doc.id}" does not exist or has no data.',
      );
    }
    return UserModel.fromMap(data, documentId: doc.id);
  }

  /// Creates a [UserModel] from a domain [UserEntity].
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      email: entity.email,
      role: entity.role,
      displayName: entity.displayName,
      username: entity.username,
      bio: entity.bio,
      location: entity.location,
      photoUrl: entity.photoUrl,
      isProfileComplete: entity.isProfileComplete,
      isListenerProfileComplete: entity.isListenerProfileComplete,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Serializes this model into a Firestore-compatible key-value map.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role.name,
      'displayName': displayName,
      'username': username,
      'bio': bio,
      'location': location,
      'photoUrl': photoUrl,
      'isProfileComplete': isProfileComplete,
      'isListenerProfileComplete': isListenerProfileComplete,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Serializes this model into a Cloud Firestore document payload.
  Map<String, dynamic> toFirestore() => toMap();

  /// Converts this data model into a pure domain [UserEntity].
  UserEntity toEntity() {
    return UserEntity(
      uid: uid,
      email: email,
      role: role,
      displayName: displayName,
      username: username,
      bio: bio,
      location: location,
      photoUrl: photoUrl,
      isProfileComplete: isProfileComplete,
      isListenerProfileComplete: isListenerProfileComplete,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Creates a copy of this [UserModel] with optional updated fields.
  ///
  /// Passing `null` for nullable fields ([username], [bio], [location],
  /// [photoUrl]) explicitly clears them, whereas omitting them preserves
  /// the existing values.
  @override
  UserModel copyWith({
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
    return UserModel(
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

  static String _parseUid(dynamic value, {String? documentId}) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    if (value != null && value is! String) {
      throw FormatException('Invalid uid value: $value. Expected a String.');
    }
    if (documentId != null && documentId.trim().isNotEmpty) {
      return documentId.trim();
    }
    throw const FormatException('Missing or empty user uid.');
  }

  static String _parseString(dynamic value, {required String fieldName}) {
    if (value == null) {
      return '';
    }
    if (value is String) {
      return value;
    }
    throw FormatException(
      'Invalid $fieldName value: $value. Expected a String.',
    );
  }

  static String? _parseOptionalString(
    dynamic value, {
    required String fieldName,
  }) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException(
      'Invalid $fieldName value: $value. Expected a String or null.',
    );
  }

  static bool _parseBool(dynamic value, {required String fieldName}) {
    if (value == null) {
      return false;
    }
    if (value is bool) {
      return value;
    }
    throw FormatException(
      'Invalid $fieldName value: $value. Expected a bool.',
    );
  }

  static AuthRole _parseAuthRole(dynamic value) {
    if (value is AuthRole) {
      return value;
    }
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        'Missing or invalid user role: $value. '
        'Expected one of: ${AuthRole.values.map((r) => r.name).join(', ')}.',
      );
    }

    final normalized = value.trim();
    for (final role in AuthRole.values) {
      if (role.name == normalized) {
        return role;
      }
    }

    throw FormatException(
      'Unknown user role "$value". '
      'Expected one of: ${AuthRole.values.map((r) => r.name).join(', ')}.',
    );
  }

  static DateTime _parseDateTime(
    dynamic value, {
    required String fieldName,
  }) {
    if (value == null) {
      return missingTimestampFallback;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    throw FormatException(
      'Invalid $fieldName value: $value. Expected Timestamp or DateTime.',
    );
  }
}
