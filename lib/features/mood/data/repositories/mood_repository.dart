import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import '../datasources/mood_firestore_datasource.dart';
import '../models/mood_model.dart';

class MoodRepository {
  final MoodFirestoreDataSource _firestoreDataSource;

  MoodRepository({
    MoodFirestoreDataSource? firestoreDataSource,
  }) : _firestoreDataSource =
            firestoreDataSource ?? MoodFirestoreDataSourceImpl();

  /// Fetches moods asynchronously from Cloud Firestore via [MoodFirestoreDataSource].
  /// Propagates errors and returns empty list if Firestore returns empty.
  Future<List<Mood>> getMoodsFromFirestore() async {
    return await _firestoreDataSource.getAllMoods();
  }

  /// Seeds default moods into Cloud Firestore if they do not already exist,
  /// using [MoodRepository.getAllMoods()] mock data.
  Future<void> seedDefaultMoodsToFirestore() async {
    final defaultMoods = getAllMoods();
    await _firestoreDataSource.seedMoods(defaultMoods);
  }

  /// Preserved static synchronous method returning existing mock mood data
  /// for backward compatibility.
  static List<Mood> getAllMoods() {
    return [
      // 1. CHILL
      Mood(
        id: 'chill',
        name: 'Chill',
        emoji: '😌',
        icon: Icons.nightlight_round,
        color: AppColors.primaryPurple,
        description: 'Slow down & unwind.',
        soundtrackHeading: 'Your chill soundtrack',
        soundtrackSubtitle: 'Soft sounds. Good company. Just your vibe.',
        playlist: MoodPlaylist(
          title: 'Midnight Lo-Fi & Chill',
          coverImage: AppAssets.danielCaesar,
          songCount: '24 songs, 1 hr 20 min',
        ),
        songs: [
          Song(
            title: 'Coffee & Rain',
            artistName: 'Daniel Caesar',
            duration: '3:42',
            matchPercentage: '98% match',
            albumCover: AppAssets.danielCaesar,
            isFavourite: true,
          ),
          Song(
            title: 'Snooze',
            artistName: 'SZA',
            duration: '3:21',
            matchPercentage: '96% match',
            albumCover: AppAssets.sza,
          ),
          Song(
            title: 'Soft Whispers',
            artistName: 'Lana Del Rey',
            duration: '4:05',
            matchPercentage: '95% match',
            albumCover: AppAssets.lanaDelRey,
          ),
          Song(
            title: 'Acoustic Breeze',
            artistName: 'Justin Bieber',
            duration: '3:15',
            matchPercentage: '93% match',
            albumCover: AppAssets.justinBieber,
          ),
          Song(
            title: 'Late Night Drive',
            artistName: 'The Weeknd',
            duration: '3:50',
            matchPercentage: '91% match',
            albumCover: AppAssets.theWeekend,
          ),
        ],
        artists: [
          Artist(
            name: 'Daniel Caesar',
            genre: 'R&B / Soul',
            matchPercentage: '99% match',
            image: AppAssets.danielCaesar,
            description: 'Smooth vocal delivery and dreamy acoustic textures that quiet the mind.',
            isFollowing: true,
          ),
          Artist(
            name: 'SZA',
            genre: 'Neo-Soul / R&B',
            matchPercentage: '97% match',
            image: AppAssets.sza,
            description: 'Melodic storytelling and soothing late-night instrumentation.',
            isFollowing: false,
          ),
          Artist(
            name: 'Lana Del Rey',
            genre: 'Dream Pop',
            matchPercentage: '94% match',
            image: AppAssets.lanaDelRey,
            description: 'Cinematic melancholy with lush, atmospheric vocal harmonies.',
            isFollowing: false,
          ),
        ],
      ),

      // 2. HAPPY
      Mood(
        id: 'happy',
        name: 'Happy',
        emoji: '😊',
        icon: Icons.sentiment_satisfied_alt_outlined,
        color: AppColors.accentCyan,
        description: 'Keep the good vibes.',
        soundtrackHeading: 'Your feel-good anthem',
        soundtrackSubtitle: 'Upbeat energy. Pure sunshine. Let the joy take over.',
        playlist: MoodPlaylist(
          title: 'Sunshine Pop Party',
          coverImage: AppAssets.justinBieber,
          songCount: '30 songs, 1 hr 45 min',
        ),
        songs: [
          Song(
            title: 'Sunburst',
            artistName: 'Justin Bieber',
            duration: '3:12',
            matchPercentage: '99% match',
            albumCover: AppAssets.justinBieber,
            isFavourite: true,
          ),
          Song(
            title: 'Golden Days',
            artistName: 'Ariana Grande',
            duration: '3:35',
            matchPercentage: '97% match',
            albumCover: AppAssets.arianaGrande,
          ),
          Song(
            title: 'Electric Feel',
            artistName: 'Daniel Caesar',
            duration: '3:40',
            matchPercentage: '95% match',
            albumCover: AppAssets.danielCaesar,
          ),
          Song(
            title: 'Dance the Night',
            artistName: 'SZA',
            duration: '3:20',
            matchPercentage: '93% match',
            albumCover: AppAssets.sza,
          ),
          Song(
            title: 'Good Vibes Only',
            artistName: 'The Weeknd',
            duration: '3:55',
            matchPercentage: '92% match',
            albumCover: AppAssets.theWeekend,
          ),
        ],
        artists: [
          Artist(
            name: 'Ariana Grande',
            genre: 'Dance-Pop',
            matchPercentage: '98% match',
            image: AppAssets.arianaGrande,
            description: 'High-energy grooves and infectious pop anthems to brighten your day.',
            isFollowing: true,
          ),
          Artist(
            name: 'Justin Bieber',
            genre: 'Pop Rock',
            matchPercentage: '96% match',
            image: AppAssets.justinBieber,
            description: 'Sun-soaked melodies and feel-good rhythmic hooks.',
            isFollowing: false,
          ),
          Artist(
            name: 'The Weeknd',
            genre: 'Funk / Pop',
            matchPercentage: '95% match',
            image: AppAssets.theWeekend,
            description: 'Irresistible rhythm and joyful celebration sounds.',
            isFollowing: false,
          ),
        ],
      ),

      // 3. ENERGETIC
      Mood(
        id: 'energetic',
        name: 'Energetic',
        emoji: '⚡',
        icon: Icons.bolt,
        color: AppColors.primaryPink,
        description: 'Turn up the energy.',
        soundtrackHeading: 'High voltage pulse',
        soundtrackSubtitle: 'Heavy beats. Pure adrenaline. Power through your workout.',
        playlist: MoodPlaylist(
          title: 'Ultimate Workout EDM',
          coverImage: AppAssets.theWeekend,
          songCount: '35 songs, 2 hrs 10 min',
        ),
        songs: [
          Song(
            title: 'Adrenaline Rush',
            artistName: 'The Weeknd',
            duration: '3:05',
            matchPercentage: '99% match',
            albumCover: AppAssets.theWeekend,
            isFavourite: true,
          ),
          Song(
            title: 'Lightning Bolt',
            artistName: 'Justin_bieber',
            duration: '3:30',
            matchPercentage: '97% match',
            albumCover: AppAssets.justinBieber,
          ),
          Song(
            title: 'Power Surge',
            artistName: 'Ariana Grande',
            duration: '2:55',
            matchPercentage: '96% match',
            albumCover: AppAssets.arianaGrande,
          ),
          Song(
            title: 'Beast Mode',
            artistName: 'Daniel Caesar',
            duration: '3:18',
            matchPercentage: '94% match',
            albumCover: AppAssets.danielCaesar,
          ),
          Song(
            title: 'Unstoppable',
            artistName: 'SZA',
            duration: '3:25',
            matchPercentage: '92% match',
            albumCover: AppAssets.sza,
          ),
        ],
        artists: [
          Artist(
            name: 'The Weeknd',
            genre: 'EDM / Synth-Pop',
            matchPercentage: '99% match',
            image: AppAssets.theWeekend,
            description: 'Festival-ready bass drops and relentless electronic tempo.',
            isFollowing: true,
          ),
          Artist(
            name: 'Justin Bieber',
            genre: 'Progressive House',
            matchPercentage: '97% match',
            image: AppAssets.justinBieber,
            description: 'Explosive energy and euphoric synthesizer hooks.',
            isFollowing: false,
          ),
          Artist(
            name: 'Ariana Grande',
            genre: 'Dance / Electronic',
            matchPercentage: '95% match',
            image: AppAssets.arianaGrande,
            description: 'Chart-topping club beats designed to maximize stamina.',
            isFollowing: false,
          ),
        ],
      ),

      // 4. ROMANTIC
      Mood(
        id: 'romantic',
        name: 'Romantic',
        emoji: '💗',
        icon: Icons.favorite,
        color: AppColors.accentCoral,
        description: 'Feel a little closer.',
        soundtrackHeading: 'Songs for two',
        soundtrackSubtitle: 'Tender moments. Soft lights. Intimate melodies.',
        playlist: MoodPlaylist(
          title: 'Late Night Romance',
          coverImage: AppAssets.lanaDelRey,
          songCount: '22 songs, 1 hr 15 min',
        ),
        songs: [
          Song(
            title: 'Endless Love',
            artistName: 'Daniel Caesar',
            duration: '4:02',
            matchPercentage: '99% match',
            albumCover: AppAssets.danielCaesar,
            isFavourite: true,
          ),
          Song(
            title: 'Magnetic',
            artistName: 'SZA',
            duration: '3:30',
            matchPercentage: '97% match',
            albumCover: AppAssets.sza,
          ),
          Song(
            title: 'Close To You',
            artistName: 'Lana Del Rey',
            duration: '3:50',
            matchPercentage: '95% match',
            albumCover: AppAssets.lanaDelRey,
          ),
          Song(
            title: 'Adorn',
            artistName: 'Justin Bieber',
            duration: '3:14',
            matchPercentage: '93% match',
            albumCover: AppAssets.justinBieber,
          ),
          Song(
            title: 'Earned It',
            artistName: 'The Weeknd',
            duration: '4:10',
            matchPercentage: '91% match',
            albumCover: AppAssets.theWeekend,
          ),
        ],
        artists: [
          Artist(
            name: 'Daniel Caesar',
            genre: 'Soul / R&B',
            matchPercentage: '98% match',
            image: AppAssets.danielCaesar,
            description: 'Romantic piano ballads and heartfelt vocal warmth.',
            isFollowing: true,
          ),
          Artist(
            name: 'SZA',
            genre: 'Contemporary R&B',
            matchPercentage: '96% match',
            image: AppAssets.sza,
            description: 'Smooth, buttery vocals with gentle, intimate rhythms.',
            isFollowing: false,
          ),
          Artist(
            name: 'Lana Del Rey',
            genre: 'Alternative R&B',
            matchPercentage: '94% match',
            image: AppAssets.lanaDelRey,
            description: 'Dreamy, poetic reflections on love and devotion.',
            isFollowing: false,
          ),
        ],
      ),

      // 5. MELANCHOLY
      Mood(
        id: 'melancholy',
        name: 'Melancholy',
        emoji: '🌧️',
        icon: Icons.water_drop,
        color: AppColors.secondaryText,
        description: 'Let it all out.',
        soundtrackHeading: 'Rain & reflection',
        soundtrackSubtitle: 'Melodic sorrow. Raw emotion. Healing through song.',
        playlist: MoodPlaylist(
          title: 'Heartbreak & Rain',
          coverImage: AppAssets.sza,
          songCount: '25 songs, 1 hr 30 min',
        ),
        songs: [
          Song(
            title: 'Drivers License',
            artistName: 'SZA',
            duration: '4:02',
            matchPercentage: '99% match',
            albumCover: AppAssets.sza,
            isFavourite: true,
          ),
          Song(
            title: 'The Night We Met',
            artistName: 'Lana Del Rey',
            duration: '3:28',
            matchPercentage: '97% match',
            albumCover: AppAssets.lanaDelRey,
          ),
          Song(
            title: 'Jealousy',
            artistName: 'Ariana Grande',
            duration: '3:15',
            matchPercentage: '95% match',
            albumCover: AppAssets.arianaGrande,
          ),
          Song(
            title: 'Someone Like You',
            artistName: 'Daniel Caesar',
            duration: '4:45',
            matchPercentage: '94% match',
            albumCover: AppAssets.danielCaesar,
          ),
          Song(
            title: 'Ghost Town',
            artistName: 'The Weeknd',
            duration: '3:10',
            matchPercentage: '91% match',
            albumCover: AppAssets.theWeekend,
          ),
        ],
        artists: [
          Artist(
            name: 'SZA',
            genre: 'Alternative Pop',
            matchPercentage: '98% match',
            image: AppAssets.sza,
            description: 'Hauntingly intimate vocals over moody, atmospheric production.',
            isFollowing: true,
          ),
          Artist(
            name: 'Lana Del Rey',
            genre: 'Emotional Pop',
            matchPercentage: '96% match',
            image: AppAssets.lanaDelRey,
            description: 'Raw, unfiltered lyrical honesty about heartbreak and growth.',
            isFollowing: false,
          ),
          Artist(
            name: 'Daniel Caesar',
            genre: 'Indie Folk',
            matchPercentage: '93% match',
            image: AppAssets.danielCaesar,
            description: 'Nostalgic melodies that echo with quiet melancholy.',
            isFollowing: false,
          ),
        ],
      ),

      // 6. FOCUS
      Mood(
        id: 'focus',
        name: 'Focus',
        emoji: '🎯',
        icon: Icons.gps_fixed,
        color: AppColors.success,
        description: 'Get in the zone.',
        soundtrackHeading: 'Deep concentration',
        soundtrackSubtitle: 'Minimalist piano. Ambient soundscapes. Uninterrupted flow.',
        playlist: MoodPlaylist(
          title: 'Flow State Focus',
          coverImage: AppAssets.arianaGrande,
          songCount: '40 songs, 3 hrs 00 min',
        ),
        songs: [
          Song(
            title: 'River Flows in You',
            artistName: 'Ariana Grande',
            duration: '3:40',
            matchPercentage: '99% match',
            albumCover: AppAssets.arianaGrande,
            isFavourite: true,
          ),
          Song(
            title: 'Mind Palace',
            artistName: 'Justin Bieber',
            duration: '4:12',
            matchPercentage: '98% match',
            albumCover: AppAssets.justinBieber,
          ),
          Song(
            title: 'Ambient Drift',
            artistName: 'Daniel Caesar',
            duration: '5:00',
            matchPercentage: '96% match',
            albumCover: AppAssets.danielCaesar,
          ),
          Song(
            title: 'Cognitive Flow',
            artistName: 'SZA',
            duration: '3:55',
            matchPercentage: '95% match',
            albumCover: AppAssets.sza,
          ),
          Song(
            title: 'Alpha Waves',
            artistName: 'The Weeknd',
            duration: '3:20',
            matchPercentage: '93% match',
            albumCover: AppAssets.theWeekend,
          ),
        ],
        artists: [
          Artist(
            name: 'Ariana Grande',
            genre: 'Neo-Classical',
            matchPercentage: '99% match',
            image: AppAssets.arianaGrande,
            description: 'Meditative piano compositions that anchor attention.',
            isFollowing: true,
          ),
          Artist(
            name: 'Justin Bieber',
            genre: 'Contemporary Classical',
            matchPercentage: '97% match',
            image: AppAssets.justinBieber,
            description: 'Gentle, flowing melodies built for deep study and focus.',
            isFollowing: false,
          ),
          Artist(
            name: 'Daniel Caesar',
            genre: 'Ambient',
            matchPercentage: '95% match',
            image: AppAssets.danielCaesar,
            description: 'Immersive spatial soundscapes that eliminate mental distractions.',
            isFollowing: false,
          ),
        ],
      ),
    ];
  }
}
