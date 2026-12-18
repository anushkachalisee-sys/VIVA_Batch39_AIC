import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/shared/domain/entities/user_entity.dart';

import '../domain/entities/listener_match_profile.dart';

/// Static mock listener and artist data for US09 Music Taste Matching frontend UI.
abstract class MockListenerData {
  MockListenerData._();

  static const CurrentUserTasteProfile defaultCurrentUser =
      CurrentUserTasteProfile(
    displayName: 'Anushka',
    username: 'anushka',
    bio: 'Music lover • Concert explorer',
    avatarAsset: AppAssets.arianaGrande,
    genres: ['Pop', 'Indie', 'R&B', 'Dream Pop'],
    favoriteArtists: ['Lana Del Rey', 'SZA', 'Daniel Caesar', 'The Weeknd'],
    favoriteMoods: ['Chill', 'Late Night', 'Happy', 'Romantic'],
    musicInterests: [
      'Late-night playlists',
      'Live indie gigs',
      'Lyrics deep-dives',
      'Vinyl collecting',
    ],
  );

  /// Safely resolves the authenticated user from [AuthProvider] if available
  /// in the widget tree, falling back to [defaultCurrentUser] without throwing.
  static CurrentUserTasteProfile resolveCurrentUser(BuildContext context) {
    UserEntity? authUser;
    try {
      authUser = Provider.of<AuthProvider>(context, listen: true).currentUser;
    } on ProviderNotFoundException {
      authUser = null;
    }

    if (authUser == null) {
      return defaultCurrentUser;
    }

    final resolvedName = authUser.displayName.trim().isNotEmpty
        ? authUser.displayName.trim()
        : defaultCurrentUser.displayName;
    final sanitizedHandle = resolvedName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final resolvedUsername = sanitizedHandle.isNotEmpty
        ? sanitizedHandle
        : defaultCurrentUser.username;
    final resolvedPhoto = authUser.photoUrl?.trim();

    return defaultCurrentUser.copyWith(
      displayName: resolvedName,
      username: resolvedUsername,
      photoUrl: (resolvedPhoto != null && resolvedPhoto.isNotEmpty)
          ? resolvedPhoto
          : null,
    );
  }

  /// Mapping of artist names to local VIVA assets for rich visual previews.
  static const Map<String, String> artistAssetMap = {
    'Lana Del Rey': AppAssets.lanaDelRey,
    'Ariana Grande': AppAssets.arianaGrande,
    'Justin Bieber': AppAssets.justinBieber,
    'Daniel Caesar': AppAssets.danielCaesar,
    'SZA': AppAssets.sza,
    'The Weeknd': AppAssets.theWeekend,
  };

  static const List<String> filterableGenres = [
    'Pop',
    'Indie',
    'K-Pop',
    'Rock',
    'Alternative',
    'R&B',
    'Chill',
    'Hip-Hop',
    'Electronic',
    'Dream Pop',
  ];

  static const List<ListenerMatchProfile> recommendedListeners = [
    ListenerMatchProfile(
      id: 'listener_1',
      username: 'sophia_23',
      displayName: 'Sophia Chen',
      bio: 'Music is my therapy ♡',
      avatarAsset: AppAssets.lanaDelRey,
      isVerified: true,
      isOnline: true,
      isNearby: true,
      distanceLabel: '1.2 km away',
      matchPercentage: 94,
      genres: ['Pop', 'Indie', 'K-Pop', 'Dream Pop'],
      favoriteArtists: ['Lana Del Rey', 'Ariana Grande', 'SZA', 'NewJeans'],
      favoriteMoods: ['Chill', 'Late Night', 'Romantic'],
      commonInterests: [
        'Late-night playlists',
        'Live indie gigs',
        'Acoustic sessions',
      ],
      currentVibeTrack: 'Midnight Dreams · Lana Del Rey',
      mutualCommunitiesCount: 3,
    ),
    ListenerMatchProfile(
      id: 'listener_2',
      username: 'musicdreamer',
      displayName: 'Liam Park',
      bio: 'Just here for good music ♪',
      avatarAsset: AppAssets.danielCaesar,
      isVerified: true,
      isOnline: true,
      isNearby: false,
      matchPercentage: 91,
      genres: ['Indie', 'Rock', 'Alternative'],
      favoriteArtists: ['Daniel Caesar', 'The Weeknd', 'Arctic Monkeys'],
      favoriteMoods: ['Chill', 'Study', 'Rainy Day'],
      commonInterests: [
        'Vinyl collecting',
        'Lyrics deep-dives',
        'Indie discoveries',
      ],
      currentVibeTrack: 'Always · Daniel Caesar',
      mutualCommunitiesCount: 2,
    ),
    ListenerMatchProfile(
      id: 'listener_3',
      username: 'melody_moon',
      displayName: 'Maya Lin',
      bio: 'Lost in music ✨',
      avatarAsset: AppAssets.sza,
      isVerified: true,
      isOnline: true,
      isNearby: true,
      distanceLabel: '2.8 km away',
      matchPercentage: 87,
      genres: ['Pop', 'R&B', 'Chill'],
      favoriteArtists: ['SZA', 'Ariana Grande', 'Daniel Caesar'],
      favoriteMoods: ['Late Night', 'Romantic', 'Chill'],
      commonInterests: [
        'Late-night playlists',
        'R&B vocal runs',
        'Headphones / Hi-Res',
      ],
      currentVibeTrack: 'Snooze · SZA',
      mutualCommunitiesCount: 4,
    ),
    ListenerMatchProfile(
      id: 'listener_4',
      username: 'kabi_music',
      displayName: 'Kabir Nair',
      bio: 'Good vibes only ♪',
      avatarAsset: AppAssets.theWeekend,
      isVerified: true,
      isOnline: true,
      isNearby: true,
      distanceLabel: '0.9 km away',
      matchPercentage: 85,
      genres: ['Hip-Hop', 'Indie', 'Electronic'],
      favoriteArtists: ['The Weeknd', 'Justin Bieber', 'SZA'],
      favoriteMoods: ['Energetic', 'Late Night', 'Party'],
      commonInterests: [
        'Live festivals',
        'Bass-boosted mixes',
        'Genre blending',
      ],
      currentVibeTrack: 'After Hours · The Weeknd',
      mutualCommunitiesCount: 2,
    ),
    ListenerMatchProfile(
      id: 'listener_5',
      username: 'rhea_echoes',
      displayName: 'Rhea Das',
      bio: 'Chasing sunsets & synth waves 🌙',
      avatarAsset: AppAssets.arianaGrande,
      isVerified: false,
      isOnline: false,
      isNearby: true,
      distanceLabel: '4.1 km away',
      matchPercentage: 79,
      genres: ['Dream Pop', 'Indie', 'Electronic'],
      favoriteArtists: ['Lana Del Rey', 'The Weeknd', 'M83'],
      favoriteMoods: ['Chill', 'Rainy Day', 'Study'],
      commonInterests: [
        'Atmospheric synths',
        'Road trip playlists',
      ],
      currentVibeTrack: 'Eternal Sunshine · Ariana Grande',
      mutualCommunitiesCount: 1,
    ),
    ListenerMatchProfile(
      id: 'listener_6',
      username: 'arjun_vibes',
      displayName: 'Arjun Mehta',
      bio: 'Acoustic nights & soulful rhythms 🎸',
      avatarAsset: AppAssets.justinBieber,
      isVerified: false,
      isOnline: false,
      isNearby: false,
      matchPercentage: 74,
      genres: ['R&B', 'Indie', 'Pop'],
      favoriteArtists: ['Daniel Caesar', 'Justin Bieber', 'Prateek Kuhad'],
      favoriteMoods: ['Happy', 'Chill', 'Romantic'],
      commonInterests: [
        'Unplugged sessions',
        'Lyrics deep-dives',
      ],
      currentVibeTrack: 'Peaches · Justin Bieber',
      mutualCommunitiesCount: 1,
    ),
  ];
}
