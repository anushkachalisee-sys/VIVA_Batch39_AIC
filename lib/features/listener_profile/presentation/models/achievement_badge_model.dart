import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';

/// Data model representing an achievement badge in VIVA.
class AchievementBadgeModel {
  final String id;
  final String name;
  final String shortDescription;
  final String detailedDescription;
  final String unlockRequirement;
  final String category;
  final IconData iconData;
  final Color accentColor;
  final bool isUnlocked;
  final String? dateEarned;
  final int currentProgress;
  final int maxProgress;
  final String congratulatoryMessage;
  final String level;

  const AchievementBadgeModel({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.detailedDescription,
    required this.unlockRequirement,
    required this.category,
    required this.iconData,
    required this.accentColor,
    required this.isUnlocked,
    this.dateEarned,
    required this.currentProgress,
    required this.maxProgress,
    required this.congratulatoryMessage,
    this.level = 'Bronze',
  });

  /// Progress percentage clamped between 0.0 and 1.0.
  double get progressPercentage {
    if (maxProgress == 0) return 0.0;
    return (currentProgress / maxProgress).clamp(0.0, 1.0);
  }

  /// Integer progress percentage (0-100).
  int get progressPercentInt => (progressPercentage * 100).round();

  /// Default mock sample badges for VIVA US41.
  static List<AchievementBadgeModel> get sampleBadges => [
        const AchievementBadgeModel(
          id: 'music_explorer',
          name: 'Music Explorer',
          shortDescription: 'Discover new artists.',
          detailedDescription:
              'Explored and discovered at least 10 new independent and trending artists across different genres on VIVA.',
          unlockRequirement: 'Discover 10 new artists on VIVA',
          category: 'Exploration',
          iconData: Icons.explore_rounded,
          accentColor: AppColors.accentCyan,
          isUnlocked: true,
          dateEarned: 'Oct 12, 2024',
          currentProgress: 10,
          maxProgress: 10,
          congratulatoryMessage:
              '🎉 You are a true Music Explorer! Your curious ears are expanding the VIVA community.',
          level: 'Gold',
        ),
        const AchievementBadgeModel(
          id: 'music_lover',
          name: 'Music Lover',
          shortDescription: 'Listen to your favorite music regularly.',
          detailedDescription:
              'Listened to over 50 hours of curated playlists and track releases on VIVA.',
          unlockRequirement: 'Stream 50 hours of music on VIVA',
          category: 'Streaming',
          iconData: Icons.favorite_rounded,
          accentColor: AppColors.primaryPink,
          isUnlocked: true,
          dateEarned: 'Sep 28, 2024',
          currentProgress: 50,
          maxProgress: 50,
          congratulatoryMessage:
              '❤️ Music is your pulse! Thank you for staying continuously connected with VIVA.',
          level: 'Gold',
        ),
        const AchievementBadgeModel(
          id: 'concert_enthusiast',
          name: 'Concert Enthusiast',
          shortDescription: 'Attend music events.',
          detailedDescription:
              'Marked interest and attended at least 3 live concert events or music festivals in your city.',
          unlockRequirement: 'Attend or save 3 live music events',
          category: 'Events',
          iconData: Icons.event_available_rounded,
          accentColor: AppColors.primaryPurple,
          isUnlocked: true,
          dateEarned: 'Oct 05, 2024',
          currentProgress: 3,
          maxProgress: 3,
          congratulatoryMessage:
              '🎟️ Live energy! You are bringing stage vibes to life with fellow fans.',
          level: 'Silver',
        ),
        const AchievementBadgeModel(
          id: 'social_star',
          name: 'Social Star',
          shortDescription: 'Interact with the music community.',
          detailedDescription:
              'Active community member with over 25 discussion posts and comments in fan lounges.',
          unlockRequirement: 'Post 25 comments or discussions in fan communities',
          category: 'Social',
          iconData: Icons.stars_rounded,
          accentColor: AppColors.accentCoral,
          isUnlocked: true,
          dateEarned: 'Oct 18, 2024',
          currentProgress: 25,
          maxProgress: 25,
          congratulatoryMessage:
              '⭐ Community Champion! Your engagement inspires fellow music lovers every day.',
          level: 'Silver',
        ),
        const AchievementBadgeModel(
          id: 'artist_supporter',
          name: 'Artist Supporter',
          shortDescription: 'Follow your favorite artists.',
          detailedDescription:
              'Show love to indie artists by following at least 5 verified artist profiles on VIVA.',
          unlockRequirement: 'Follow at least 5 artist profiles',
          category: 'Social',
          iconData: Icons.person_add_alt_1_rounded,
          accentColor: AppColors.warning,
          isUnlocked: false,
          currentProgress: 3,
          maxProgress: 5,
          congratulatoryMessage:
              '🙌 You are an incredible patron of independent music talent!',
          level: 'Bronze',
        ),
        const AchievementBadgeModel(
          id: 'vibe_master',
          name: 'Vibe Master',
          shortDescription: 'Match with users who share your music taste.',
          detailedDescription:
              'Achieve an 80%+ taste match with 5 other listeners in Music Matching.',
          unlockRequirement: 'Match with 5 listeners who share your music taste',
          category: 'Matching',
          iconData: Icons.auto_awesome_rounded,
          accentColor: AppColors.info,
          isUnlocked: false,
          currentProgress: 4,
          maxProgress: 5,
          congratulatoryMessage:
              '✨ Seamless resonance! You find music soulmates wherever you go.',
          level: 'Gold',
        ),
        const AchievementBadgeModel(
          id: 'genre_hopper',
          name: 'Genre Hopper',
          shortDescription: 'Explore songs across 5 different genres.',
          detailedDescription:
              'Dived into songs spanning Pop, Indie, R&B, Rock, and Electronic genres.',
          unlockRequirement: 'Listen to tracks from 5 distinct genres',
          category: 'Exploration',
          iconData: Icons.queue_music_rounded,
          accentColor: AppColors.success,
          isUnlocked: true,
          dateEarned: 'Aug 15, 2024',
          currentProgress: 5,
          maxProgress: 5,
          congratulatoryMessage:
              '🎧 Versatile taste! Your playlist knows no boundaries.',
          level: 'Bronze',
        ),
        const AchievementBadgeModel(
          id: 'night_owl',
          name: 'Night Owl Listener',
          shortDescription: 'Listen to late night mood playlists.',
          detailedDescription:
              'Stream late night chill or ambient playlists after 11 PM on 5 separate nights.',
          unlockRequirement: 'Stream music after 11 PM on 5 nights',
          category: 'Streaming',
          iconData: Icons.nightlight_round,
          accentColor: Color(0xFF818CF8),
          isUnlocked: false,
          currentProgress: 2,
          maxProgress: 5,
          congratulatoryMessage:
              '🌙 Midnight Melodies! The night comes alive with your favorite tracks.',
          level: 'Bronze',
        ),
      ];
}
