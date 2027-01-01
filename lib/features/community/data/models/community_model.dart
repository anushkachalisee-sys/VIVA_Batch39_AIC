import 'package:cloud_firestore/cloud_firestore.dart';

/// Data model representing an artist fan community or public hub in US13.
class CommunityModel {
  final String communityId;
  final String artistId;
  final String name;
  final String description;
  final String coverUrl;
  final int fansCount;
  final DateTime createdAt;

  const CommunityModel({
    required this.communityId,
    required this.artistId,
    required this.name,
    required this.description,
    required this.coverUrl,
    this.fansCount = 0,
    required this.createdAt,
  });

  /// Serializes this model into a Firestore map payload.
  Map<String, dynamic> toMap() => {
        'communityId': communityId,
        'artistId': artistId,
        'name': name,
        'description': description,
        'coverUrl': coverUrl,
        'fansCount': fansCount,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  Map<String, dynamic> toJson() => toMap();
  Map<String, dynamic> toFirestore() => toMap();

  /// Creates a [CommunityModel] from a Firestore map.
  factory CommunityModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return CommunityModel(
      communityId: documentId ?? map['communityId'] ?? '',
      artistId: map['artistId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      coverUrl: map['coverUrl'] ?? '',
      fansCount: map['fansCount'] ?? 0,
      createdAt: _parseDateTime(map['createdAt']) ?? DateTime.now(),
    );
  }

  factory CommunityModel.fromJson(Map<String, dynamic> json) =>
      CommunityModel.fromMap(json);

  /// Creates a [CommunityModel] from a Cloud Firestore [DocumentSnapshot].
  factory CommunityModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw FormatException(
        'Community document "${doc.id}" does not exist or has no data.',
      );
    }
    return CommunityModel.fromMap(data, documentId: doc.id);
  }

  /// Creates a copy of this [CommunityModel] with optional updated fields.
  CommunityModel copyWith({
    String? communityId,
    String? artistId,
    String? name,
    String? description,
    String? coverUrl,
    int? fansCount,
    DateTime? createdAt,
  }) {
    return CommunityModel(
      communityId: communityId ?? this.communityId,
      artistId: artistId ?? this.artistId,
      name: name ?? this.name,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      fansCount: fansCount ?? this.fansCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
