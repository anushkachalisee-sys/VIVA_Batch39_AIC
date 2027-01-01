/// Supported entity categories returned by unified search.
enum SearchResultCategory {
  artist('Artists'),
  community('Communities'),
  event('Events');

  final String label;
  const SearchResultCategory(this.label);
}

/// Pure domain entity representing a unified search result across
/// artists, communities, and events.
class SearchResultEntity {
  final String id;
  final String title;
  final String? subtitle;
  final SearchResultCategory category;
  final String? imageUrl;
  final List<String> tags;
  final int popularity;
  final DateTime? createdAt;
  final DateTime? eventDate;
  final bool isVerified;
  final String? genre;
  final String? location;

  const SearchResultEntity({
    required this.id,
    required this.title,
    this.subtitle,
    required this.category,
    this.imageUrl,
    this.tags = const <String>[],
    this.popularity = 0,
    this.createdAt,
    this.eventDate,
    this.isVerified = false,
    this.genre,
    this.location,
  });

  SearchResultEntity copyWith({
    String? id,
    String? title,
    String? subtitle,
    SearchResultCategory? category,
    String? imageUrl,
    List<String>? tags,
    int? popularity,
    DateTime? createdAt,
    DateTime? eventDate,
    bool? isVerified,
    String? genre,
    String? location,
  }) {
    return SearchResultEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      tags: tags ?? this.tags,
      popularity: popularity ?? this.popularity,
      createdAt: createdAt ?? this.createdAt,
      eventDate: eventDate ?? this.eventDate,
      isVerified: isVerified ?? this.isVerified,
      genre: genre ?? this.genre,
      location: location ?? this.location,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResultEntity &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.category == category &&
        other.imageUrl == imageUrl &&
        _listEquals(other.tags, tags) &&
        other.popularity == popularity &&
        other.createdAt == createdAt &&
        other.eventDate == eventDate &&
        other.isVerified == isVerified &&
        other.genre == genre &&
        other.location == location;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        subtitle,
        category,
        imageUrl,
        Object.hashAll(tags),
        popularity,
        createdAt,
        eventDate,
        isVerified,
        genre,
        location,
      );

  static bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
