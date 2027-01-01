import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:viva/core/constants/colors.dart';

class Song {
  final String title;
  final String artistName;
  final String duration;
  final String matchPercentage;
  final String albumCover;
  bool isFavourite;

  Song({
    required this.title,
    required this.artistName,
    required this.duration,
    required this.matchPercentage,
    required this.albumCover,
    this.isFavourite = false,
  });

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      title: map['title']?.toString() ?? '',
      artistName: map['artistName']?.toString() ?? '',
      duration: map['duration']?.toString() ?? '3:30',
      matchPercentage: map['matchPercentage']?.toString() ?? '95% match',
      albumCover: map['albumCover']?.toString() ?? '',
      isFavourite: map['isFavourite'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artistName': artistName,
      'duration': duration,
      'matchPercentage': matchPercentage,
      'albumCover': albumCover,
    };
  }
}

class Artist {
  final String name;
  final String genre;
  final String matchPercentage;
  final String image;
  final String description;
  bool isFollowing;

  Artist({
    required this.name,
    required this.genre,
    required this.matchPercentage,
    required this.image,
    required this.description,
    this.isFollowing = false,
  });

  factory Artist.fromMap(Map<String, dynamic> map) {
    return Artist(
      name: map['name']?.toString() ?? '',
      genre: map['genre']?.toString() ?? 'Pop',
      matchPercentage: map['matchPercentage']?.toString() ?? '95% match',
      image: map['image']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      isFollowing: map['isFollowing'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'genre': genre,
      'matchPercentage': matchPercentage,
      'image': image,
      'description': description,
    };
  }
}

class MoodPlaylist {
  final String title;
  final String coverImage;
  final String songCount;
  final String label;

  MoodPlaylist({
    required this.title,
    required this.coverImage,
    required this.songCount,
    this.label = 'MADE FOR YOUR MOOD',
  });

  factory MoodPlaylist.fromMap(Map<String, dynamic> map) {
    return MoodPlaylist(
      title: map['title']?.toString() ?? '',
      coverImage: map['coverImage']?.toString() ?? '',
      songCount: map['songCount']?.toString() ?? '20 songs, 1 hr',
      label: map['label']?.toString() ?? 'MADE FOR YOUR MOOD',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'coverImage': coverImage,
      'songCount': songCount,
      'label': label,
    };
  }
}

class Mood {
  final String id;
  final String name;
  final String emoji;
  final IconData icon;
  final Color color;
  final String description;
  final String soundtrackHeading;
  final String soundtrackSubtitle;
  final MoodPlaylist playlist;
  final List<Song> songs;
  final List<Artist> artists;

  Mood({
    required this.id,
    required this.name,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.description,
    required this.soundtrackHeading,
    required this.soundtrackSubtitle,
    required this.playlist,
    required this.songs,
    required this.artists,
  });

  factory Mood.fromMap(
    Map<String, dynamic> map, {
    List<Song>? songs,
    List<Artist>? artists,
    MoodPlaylist? playlist,
  }) {
    return Mood(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      emoji: map['emoji']?.toString() ?? '😊',
      icon: _parseIcon(map['iconName']),
      color: _parseColor(map['colorHex']),
      description: map['description']?.toString() ?? '',
      soundtrackHeading: map['soundtrackHeading']?.toString() ?? '',
      soundtrackSubtitle: map['soundtrackSubtitle']?.toString() ?? '',
      playlist: playlist ??
          (map['playlist'] is Map<String, dynamic>
              ? MoodPlaylist.fromMap(map['playlist'] as Map<String, dynamic>)
              : MoodPlaylist(title: 'Playlist', coverImage: '', songCount: '0 songs')),
      songs: songs ??
          (map['songs'] is List
              ? (map['songs'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map((e) => Song.fromMap(e))
                  .toList()
              : const []),
      artists: artists ??
          (map['artists'] is List
              ? (map['artists'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map((e) => Artist.fromMap(e))
                  .toList()
              : const []),
    );
  }

  factory Mood.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    List<Song>? songs,
    List<Artist>? artists,
    MoodPlaylist? playlist,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return Mood.fromMap(
      {'id': doc.id, ...data},
      songs: songs,
      artists: artists,
      playlist: playlist,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'iconName': _iconToString(icon),
      'colorHex': _colorToHex(color),
      'description': description,
      'soundtrackHeading': soundtrackHeading,
      'soundtrackSubtitle': soundtrackSubtitle,
      'playlist': playlist.toMap(),
      'songs': songs.map((s) => s.toMap()).toList(),
      'artists': artists.map((a) => a.toMap()).toList(),
    };
  }

  static IconData _parseIcon(dynamic iconName) {
    switch (iconName?.toString()) {
      case 'nightlight_round':
        return Icons.nightlight_round;
      case 'sentiment_satisfied_alt_outlined':
        return Icons.sentiment_satisfied_alt_outlined;
      case 'bolt':
        return Icons.bolt;
      case 'favorite':
        return Icons.favorite;
      case 'water_drop':
        return Icons.water_drop;
      case 'gps_fixed':
        return Icons.gps_fixed;
      default:
        return Icons.music_note;
    }
  }

  static String _iconToString(IconData icon) {
    if (icon == Icons.nightlight_round) return 'nightlight_round';
    if (icon == Icons.sentiment_satisfied_alt_outlined) return 'sentiment_satisfied_alt_outlined';
    if (icon == Icons.bolt) return 'bolt';
    if (icon == Icons.favorite) return 'favorite';
    if (icon == Icons.water_drop) return 'water_drop';
    if (icon == Icons.gps_fixed) return 'gps_fixed';
    return 'music_note';
  }

  static Color _parseColor(dynamic colorHex) {
    if (colorHex is int) {
      return Color(colorHex);
    }
    if (colorHex is String && colorHex.isNotEmpty) {
      try {
        final cleaned = colorHex.replaceFirst('#', '').trim();
        final buffer = StringBuffer();
        if (cleaned.length == 6) {
          buffer.write('ff');
        }
        buffer.write(cleaned);
        return Color(int.parse(buffer.toString(), radix: 16));
      } catch (_) {}
    }
    return AppColors.primaryPurple;
  }

  static String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0')}';
  }
}

