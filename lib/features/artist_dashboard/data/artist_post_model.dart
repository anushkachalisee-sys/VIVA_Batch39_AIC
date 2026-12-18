import 'package:cloud_firestore/cloud_firestore.dart';

/// Data model representing an Artist Post / Announcement for US31.
/// Supports Cloud Firestore serialization, map conversion, and draft/published states.
class ArtistPostModel {
  final String postId;
  final String artistId;
  final String? artistName;
  final String? artistAvatarUrl;
  final String content;
  final String category;
  final List<String> mediaUrls;
  final String? attachedEventId;
  final bool isDraft;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;

  const ArtistPostModel({
    required this.postId,
    required this.artistId,
    this.artistName,
    this.artistAvatarUrl,
    required this.content,
    required this.category,
    this.mediaUrls = const [],
    this.attachedEventId,
    this.isDraft = false,
    required this.createdAt,
    required this.updatedAt,
    this.publishedAt,
  });

  /// Creates an [ArtistPostModel] from a Firestore document map.
  factory ArtistPostModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final id = (documentId != null && documentId.isNotEmpty)
        ? documentId
        : (map['postId'] as String? ?? '');

    return ArtistPostModel(
      postId: id,
      artistId: map['artistId'] as String? ?? '',
      artistName: map['artistName'] as String?,
      artistAvatarUrl: map['artistAvatarUrl'] as String?,
      content: map['content'] as String? ?? '',
      category: map['category'] as String? ?? 'Announcement',
      mediaUrls: (map['mediaUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      attachedEventId: map['attachedEventId'] as String?,
      isDraft: map['isDraft'] as bool? ?? false,
      createdAt: _parseDateTime(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDateTime(map['updatedAt']) ?? DateTime.now(),
      publishedAt: _parseDateTime(map['publishedAt']),
    );
  }

  /// Creates an [ArtistPostModel] from a Cloud Firestore [DocumentSnapshot].
  factory ArtistPostModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw FormatException(
        'Artist post document "${doc.id}" does not exist or has no data.',
      );
    }
    return ArtistPostModel.fromMap(data, documentId: doc.id);
  }

  /// Serializes this model into a Firestore-compatible Map payload.
  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'artistId': artistId,
      'artistName': artistName,
      'artistAvatarUrl': artistAvatarUrl,
      'content': content,
      'category': category,
      'mediaUrls': mediaUrls,
      'attachedEventId': attachedEventId,
      'isDraft': isDraft,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'publishedAt': publishedAt != null ? Timestamp.fromDate(publishedAt!) : null,
    };
  }

  /// Serializes this model into a Cloud Firestore document payload.
  Map<String, dynamic> toFirestore() => toMap();

  /// Creates a copy of this [ArtistPostModel] with optional updated fields.
  ArtistPostModel copyWith({
    String? postId,
    String? artistId,
    String? artistName,
    String? artistAvatarUrl,
    String? content,
    String? category,
    List<String>? mediaUrls,
    String? attachedEventId,
    bool? isDraft,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? publishedAt,
  }) {
    return ArtistPostModel(
      postId: postId ?? this.postId,
      artistId: artistId ?? this.artistId,
      artistName: artistName ?? this.artistName,
      artistAvatarUrl: artistAvatarUrl ?? this.artistAvatarUrl,
      content: content ?? this.content,
      category: category ?? this.category,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      attachedEventId: attachedEventId ?? this.attachedEventId,
      isDraft: isDraft ?? this.isDraft,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: publishedAt ?? this.publishedAt,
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
