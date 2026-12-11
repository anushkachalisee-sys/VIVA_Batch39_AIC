import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/music_preference_entity.dart';

/// Data model for [MusicPreference] supporting Cloud Firestore and map conversion.
class MusicPreferenceModel extends MusicPreference {
  static const Object _unset = Object();

  const MusicPreferenceModel({
    required super.userId,
    required super.genres,
    required super.languages,
    required super.artists,
    required super.moods,
    super.listeningPreferences = const <String>[],
    super.updatedAt,
  });

  /// Creates a [MusicPreferenceModel] from a Firestore-compatible [map].
  factory MusicPreferenceModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final resolvedUserId = _parseUserId(
      map['userId'],
      documentId: documentId,
    );

    return MusicPreferenceModel(
      userId: resolvedUserId,
      genres: _parseStringList(map['genres'], fieldName: 'genres'),
      languages: _parseStringList(map['languages'], fieldName: 'languages'),
      artists: _parseStringList(map['artists'], fieldName: 'artists'),
      moods: _parseStringList(map['moods'], fieldName: 'moods'),
      listeningPreferences: _parseStringList(
        map['listeningPreferences'],
        fieldName: 'listeningPreferences',
      ),
      updatedAt: _parseDateTime(map['updatedAt'], fieldName: 'updatedAt'),
    );
  }

  /// Creates a [MusicPreferenceModel] from a Cloud Firestore [DocumentSnapshot].
  factory MusicPreferenceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw FormatException(
        'Music preferences document "${doc.id}" does not exist or has no data.',
      );
    }
    return MusicPreferenceModel.fromMap(data, documentId: doc.id);
  }

  /// Creates a [MusicPreferenceModel] from a domain [MusicPreference] entity.
  factory MusicPreferenceModel.fromEntity(MusicPreference entity) {
    return MusicPreferenceModel(
      userId: entity.userId,
      genres: List<String>.from(entity.genres),
      languages: List<String>.from(entity.languages),
      artists: List<String>.from(entity.artists),
      moods: List<String>.from(entity.moods),
      listeningPreferences: List<String>.from(entity.listeningPreferences),
      updatedAt: entity.updatedAt,
    );
  }

  /// Serializes this model into a plain Firestore-compatible key-value map.
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'genres': List<String>.from(genres),
      'languages': List<String>.from(languages),
      'artists': List<String>.from(artists),
      'moods': List<String>.from(moods),
      'listeningPreferences': List<String>.from(listeningPreferences),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Serializes this model into a Cloud Firestore payload with a server timestamp.
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'genres': List<String>.from(genres),
      'languages': List<String>.from(languages),
      'artists': List<String>.from(artists),
      'moods': List<String>.from(moods),
      'listeningPreferences': List<String>.from(listeningPreferences),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Converts this data model to a pure domain [MusicPreference] entity.
  MusicPreference toEntity() {
    return MusicPreference(
      userId: userId,
      genres: List<String>.unmodifiable(genres),
      languages: List<String>.unmodifiable(languages),
      artists: List<String>.unmodifiable(artists),
      moods: List<String>.unmodifiable(moods),
      listeningPreferences: List<String>.unmodifiable(listeningPreferences),
      updatedAt: updatedAt,
    );
  }

  @override
  MusicPreferenceModel copyWith({
    String? userId,
    List<String>? genres,
    List<String>? languages,
    List<String>? artists,
    List<String>? moods,
    List<String>? listeningPreferences,
    Object? updatedAt = _unset,
  }) {
    return MusicPreferenceModel(
      userId: userId ?? this.userId,
      genres: genres ?? this.genres,
      languages: languages ?? this.languages,
      artists: artists ?? this.artists,
      moods: moods ?? this.moods,
      listeningPreferences: listeningPreferences ?? this.listeningPreferences,
      updatedAt: identical(updatedAt, _unset)
          ? this.updatedAt
          : updatedAt as DateTime?,
    );
  }

  static String _parseUserId(dynamic value, {String? documentId}) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    if (value != null && value is! String) {
      throw FormatException('Invalid userId value: $value. Expected a String.');
    }
    if (documentId != null && documentId.trim().isNotEmpty) {
      return documentId.trim();
    }
    throw const FormatException('Missing or empty userId.');
  }

  static List<String> _parseStringList(
    dynamic value, {
    required String fieldName,
  }) {
    if (value == null) {
      return const <String>[];
    }
    if (value is Iterable) {
      return value
          .where((item) => item != null)
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    throw FormatException(
      'Invalid $fieldName value: $value. Expected a List of Strings.',
    );
  }

  static DateTime? _parseDateTime(
    dynamic value, {
    required String fieldName,
  }) {
    if (value == null) {
      return null;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException(
      'Invalid $fieldName value: $value. Expected Timestamp, DateTime, or null.',
    );
  }
}
