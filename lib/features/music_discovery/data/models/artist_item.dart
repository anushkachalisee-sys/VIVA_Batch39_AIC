class ArtistItem {
  final String id;
  final String name;
  final String genre;
  final String followerCount;
  final String monthlyListeners;
  final String location;
  final String imagePath;
  final String description;
  final String biography;
  final List<String> additionalGenres;
  bool isFollowing;
  bool isFavourite;
  bool isFeatured;

  ArtistItem({
    required this.id,
    required this.name,
    required this.genre,
    required this.followerCount,
    this.monthlyListeners = '12.4M monthly listeners',
    this.location = 'Los Angeles, CA',
    required this.imagePath,
    required this.description,
    String? biography,
    List<String>? additionalGenres,
    this.isFollowing = false,
    this.isFavourite = false,
    this.isFeatured = false,
  })  : biography = biography ?? description,
        additionalGenres = additionalGenres ?? [genre, 'Pop', 'Live Session'];
}
