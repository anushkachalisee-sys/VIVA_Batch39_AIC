import 'package:viva/core/constants/app_assets.dart';
import '../../domain/entities/discovered_artist_entity.dart';

class ArtistItem {
  final String id;
  String name;
  String genre;
  final String followerCount;
  String monthlyListeners;
  String location;
  String imagePath;
  String description;
  String biography;
  List<String> additionalGenres;
  bool isFollowing;
  bool isFavourite;
  bool isFeatured;
  final bool isFirestoreBacked;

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
    this.isFirestoreBacked = false,
  })  : biography = biography ?? description,
        additionalGenres = additionalGenres ?? [genre, 'Pop', 'Live Session'];

  /// Converts a Firestore-backed [DiscoveredArtistEntity] into an [ArtistItem]
  /// preserving its Firebase Auth UID in [id].
  factory ArtistItem.fromDiscoveredArtist(DiscoveredArtistEntity entity) {
    final bioText = (entity.bio != null && entity.bio!.trim().isNotEmpty)
        ? entity.bio!.trim()
        : (entity.artistType != null && entity.artistType!.trim().isNotEmpty
            ? entity.artistType!.trim()
            : 'VIVA Artist');
    return ArtistItem(
      id: entity.uid,
      name: entity.displayName,
      genre: entity.genre,
      followerCount: entity.followersLabel,
      imagePath: entity.photoUrl ?? '',
      description: bioText,
      biography: bioText,
      additionalGenres: [
        entity.genre,
        if (entity.artistType != null && entity.artistType!.trim().isNotEmpty)
          entity.artistType!.trim(),
      ],
      isFeatured: entity.isFeatured,
      isFirestoreBacked: true,
    );
  }
}

class ArtistRepository {
  ArtistRepository._();

  static final List<ArtistItem> artists = [
    ArtistItem(
      id: '1',
      name: 'The Weeknd',
      genre: 'Pop',
      followerCount: '54.2M followers',
      imagePath: AppAssets.theWeekend,
      description: 'Global pop icon known for dark, atmospheric synth-pop anthems.',
      biography: 'The Weeknd has emerged as one of the most compelling and enigmatic artists of the 21st century, blending R&B, synth-pop, and darkwave aesthetics into record-breaking global anthems.',
      isFollowing: true,
      isFavourite: true,
      isFeatured: true,
    ),
    ArtistItem(
      id: '2',
      name: 'Ariana Grande',
      genre: 'Alternative Pop',
      followerCount: '48.9M followers',
      imagePath: AppAssets.arianaGrande,
      description: 'Powerhouse vocals blending R&B, alternative pop, and catchy hooks.',
      biography: 'Grammy-winning superstar known for her four-octave vocal range, cinematic music videos, and chart-topping alternative pop masterpieces.',
      isFollowing: false,
      isFavourite: true,
      isFeatured: true,
    ),
    ArtistItem(
      id: '3',
      name: 'Daniel Caesar',
      genre: 'Indie Pop',
      followerCount: '12.4M followers',
      imagePath: AppAssets.danielCaesar,
      description: 'Soulful neo-soul and indie artist with mesmerising vocal delivery.',
      biography: 'Canadian R&B and soul singer-songwriter who gained widespread critical acclaim with his transcendental debut album Freudian.',
      isFollowing: false,
      isFavourite: false,
      isFeatured: false,
    ),
    ArtistItem(
      id: '4',
      name: 'Justin Bieber',
      genre: 'R&B',
      followerCount: '62.1M followers',
      imagePath: AppAssets.justinBieber,
      description: 'Superstar charting global hits across pop, R&B, and electronic dance.',
      biography: 'Global pop phenomenon with record-breaking streaming numbers, smooth R&B melodies, and timeless chart-topping anthems.',
      isFollowing: true,
      isFavourite: false,
      isFeatured: false,
    ),
    ArtistItem(
      id: '5',
      name: 'Lana Del Rey',
      genre: 'Electronic',
      followerCount: '28.3M followers',
      imagePath: AppAssets.lanaDelRey,
      description: 'Cinematic pop auteur crafting melancholic and ethereal soundscapes.',
      biography: 'Acclaimed singer-songwriter celebrated for her stylized tragic romance, melancholic Americana aesthetics, and lush cinematic production.',
      isFollowing: false,
      isFavourite: true,
      isFeatured: false,
    ),
    ArtistItem(
      id: '6',
      name: 'SZA',
      genre: 'Nepali Pop',
      followerCount: '31.5M followers',
      imagePath: AppAssets.sza,
      description: 'Genre-bending sensation fusing soulful melodies with contemporary rhythms.',
      biography: 'Acclaimed R&B innovator redefining modern popular music with raw, confessional lyricism and lush, captivating vocals.',
      isFollowing: false,
      isFavourite: false,
      isFeatured: false,
    ),
  ];
}
