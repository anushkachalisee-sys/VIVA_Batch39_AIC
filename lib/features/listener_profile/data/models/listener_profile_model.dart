import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../shared/data/models/user_model.dart';
import '../../domain/entities/listener_profile_entity.dart';

/// Data model for [ListenerProfileEntity] supporting Cloud Firestore
/// (`listenerProfiles/{uid}`) conversion and backward-compatible merging
/// with legacy `users/{uid}` listener fields.
class ListenerProfileModel extends ListenerProfileEntity {
  static const Object _unset = Object();

  /// Deterministic fallback used when a Firestore timestamp field is `null`
  /// (for example, on a locally cached snapshot before a server timestamp
  /// resolves).
  static final DateTime missingTimestampFallback =
      UserModel.missingTimestampFallback;

  const ListenerProfileModel({
    required super.uid,
    super.username,
    super.bio,
    super.location,
    super.isListenerProfileComplete = false,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Creates a [ListenerProfileModel] from a Firestore-compatible [map].
  ///
  /// Throws a [FormatException] if `uid` (and [documentId]) is missing/empty
  /// or if any field has an unexpected type.
  factory ListenerProfileModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final resolvedUid = _parseUid(map['uid'], documentId: documentId);

    return ListenerProfileModel(
      uid: resolvedUid,
      username: _parseOptionalString(map['username'], fieldName: 'username'),
      bio: _parseOptionalString(map['bio'], fieldName: 'bio'),
      location: _parseOptionalString(map['location'], fieldName: 'location'),
      isListenerProfileComplete: _parseBool(
        map['isListenerProfileComplete'],
        fieldName: 'isListenerProfileComplete',
      ),
      createdAt: _parseDateTime(map['createdAt'], fieldName: 'createdAt'),
      updatedAt: _parseDateTime(map['updatedAt'], fieldName: 'updatedAt'),
    );
  }

  /// Creates a [ListenerProfileModel] from a Cloud Firestore [DocumentSnapshot].
  ///
  /// Throws a [FormatException] if the document does not exist or has no data.
  factory ListenerProfileModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw FormatException(
        'Listener profile document "${doc.id}" does not exist or has no data.',
      );
    }
    return ListenerProfileModel.fromMap(data, documentId: doc.id);
  }

  /// Creates a [ListenerProfileModel] from a domain [ListenerProfileEntity].
  factory ListenerProfileModel.fromEntity(ListenerProfileEntity entity) {
    return ListenerProfileModel(
      uid: entity.uid,
      username: entity.username,
      bio: entity.bio,
      location: entity.location,
      isListenerProfileComplete: entity.isListenerProfileComplete,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Extracts legacy listener profile fields from a [UserModel] (`users/{uid}`)
  /// when `listenerProfiles/{uid}` does not exist yet.
  factory ListenerProfileModel.fromUserModel(UserModel user) {
    return ListenerProfileModel(
      uid: user.uid,
      username: user.username,
      bio: user.bio,
      location: user.location,
      isListenerProfileComplete: user.isListenerProfileComplete,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }

  /// Serializes this model into a Firestore-compatible key-value map.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'bio': bio,
      'location': location,
      'isListenerProfileComplete': isListenerProfileComplete,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Serializes this model into a Cloud Firestore document payload.
  Map<String, dynamic> toFirestore() => toMap();

  /// Converts this data model into a pure domain [ListenerProfileEntity].
  ListenerProfileEntity toEntity() {
    return ListenerProfileEntity(
      uid: uid,
      username: username,
      bio: bio,
      location: location,
      isListenerProfileComplete: isListenerProfileComplete,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Merges this `listenerProfiles/{uid}` model onto a shared [UserModel]
  /// (`users/{uid}`), preferring non-null values from `listenerProfiles/{uid}`
  /// and falling back to legacy `users/{uid}` fields when absent.
  UserModel mergeWithUser(UserModel user) {
    final resolvedUsername = username ?? user.username;
    final resolvedBio = bio ?? user.bio;
    final resolvedLocation = location ?? user.location;
    final resolvedComplete =
        isListenerProfileComplete || user.isListenerProfileComplete;
    final resolvedUpdatedAt = updatedAt.isAfter(user.updatedAt)
        ? updatedAt
        : user.updatedAt;

    return user.copyWith(
      username: resolvedUsername,
      bio: resolvedBio,
      location: resolvedLocation,
      isListenerProfileComplete: resolvedComplete,
      updatedAt: resolvedUpdatedAt,
    );
  }

  @override
  ListenerProfileModel copyWith({
    String? uid,
    Object? username = _unset,
    Object? bio = _unset,
    Object? location = _unset,
    bool? isListenerProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ListenerProfileModel(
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
    throw const FormatException('Missing or empty listener profile uid.');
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
