import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/features/music_matching/domain/entities/music_match_user.dart';
import 'package:viva/features/music_matching/presentation/match_details_screen.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/community/presentation/pages/user_community_page.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';

class MusicCompatibilityScreen extends StatefulWidget {
  final MusicMatchUser? initialMatchUser;

  const MusicCompatibilityScreen({
    super.key,
    this.initialMatchUser,
  });

  @override
  State<MusicCompatibilityScreen> createState() => _MusicCompatibilityScreenState();
}

class _MusicCompatibilityScreenState extends State<MusicCompatibilityScreen> {
  int _currentNavIndex = 1; // Discover / Match tab
  late MusicMatchUser selectedUser;

  @override
  void initState() {
    super.initState();
    selectedUser = widget.initialMatchUser ?? MusicMatchUser.sampleUsers.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A. Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            Navigator.pushReplacementNamed(context, AppRoutes.discover);
                          }
                        },
                        icon: const Icon(Icons.arrow_back_ios, color: AppColors.primaryText, size: 20),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.cardBackground,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Music Compatibility',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'LIVE VIBE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // B. Main Compatibility Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.cardBackground,
                      AppColors.cardBackground.withValues(alpha: 0.95),
                      AppColors.primaryPurple.withValues(alpha: 0.15),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPurple.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Profile Pictures overlap
                    SizedBox(
                      height: 80,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            left: 80,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.primaryGradient,
                              ),
                              child: CircleAvatar(
                                radius: 32,
                                backgroundImage: AssetImage(selectedUser.avatarUrl),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 80,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [AppColors.accentCyan, AppColors.primaryPurple],
                                ),
                              ),
                              child: const CircleAvatar(
                                radius: 32,
                                backgroundImage: AssetImage(AppAssets.avatarPlaceholder),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.accentCyan, width: 2),
                            ),
                            child: const Icon(Icons.favorite, color: AppColors.accentCyan, size: 20),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Names
                    Text(
                      'You & ${selectedUser.name}',
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Large Compatibility Percentage
                    ShaderMask(
                      shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                      child: Text(
                        '${selectedUser.compatibilityPercentage}% Music Match',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      selectedUser.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // C. Compatibility Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.insights, color: AppColors.accentCyan, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        selectedUser.summary,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // D. Shared Music Taste Section
              const Text(
                'Shared Music Taste',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Shared Artists
              const Text(
                'Shared Artists',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: selectedUser.sharedArtists.length,
                  itemBuilder: (context, index) {
                    final artist = selectedUser.sharedArtists[index];
                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundImage: AssetImage(artist.imageUrl),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            artist.name,
                            style: const TextStyle(color: AppColors.primaryText, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Shared Genres
              const Text(
                'Shared Genres',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedUser.sharedGenres.map((genre) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.unselectedChip,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.unselectedChipBorder),
                    ),
                    child: Text(
                      genre,
                      style: const TextStyle(color: AppColors.accentCyan, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Shared Languages
              const Text(
                'Shared Languages',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedUser.sharedLanguages.map((lang) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      lang,
                      style: const TextStyle(color: AppColors.primaryText, fontSize: 12),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // E. Music Mood Compatibility
              const Text(
                'Music Mood Compatibility',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: selectedUser.sharedMoods.map((mood) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          Text(mood.icon, style: const TextStyle(fontSize: 20)),
                          const SizedBox(height: 4),
                          Text(
                            mood.name,
                            style: const TextStyle(color: AppColors.primaryText, fontSize: 11, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // F. Compatibility Breakdown
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Compatibility Breakdown',
                          style: TextStyle(color: AppColors.primaryText, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '(Sample values)',
                          style: TextStyle(color: AppColors.mutedText, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...selectedUser.compatibilityBreakdown.entries.map((entry) {
                      final title = entry.key;
                      final percentage = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(title, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                                Text('$percentage%', style: const TextStyle(color: AppColors.accentCyan, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: percentage / 100.0,
                                backgroundColor: AppColors.unselectedChip,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // G. Discover Similar Listeners
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Discover Similar Listeners',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('View All', style: TextStyle(color: AppColors.accentCyan, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...MusicMatchUser.sampleUsers.map((user) {
                final isSelected = user.id == selectedUser.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryPurple.withValues(alpha: 0.1) : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundImage: AssetImage(user.avatarUrl),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  user.name,
                                  style: const TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentCyan.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${user.compatibilityPercentage}% Match',
                                    style: const TextStyle(color: AppColors.accentCyan, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.sharedGenres.take(3).join(', '),
                              style: const TextStyle(color: AppColors.secondaryText, fontSize: 11),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedUser = user;
                                    });
                                  },
                                  child: const Text(
                                    'Select View',
                                    style: TextStyle(color: AppColors.primaryPurple, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const Spacer(),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MatchDetailsScreen(matchUser: user),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryPurple,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    minimumSize: Size.zero,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text('Match Details', style: TextStyle(fontSize: 11)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ProfileBottomNavigation(
        selectedIndex: _currentNavIndex,
        onTabSelected: (index) {
          setState(() {
            _currentNavIndex = index;
          });
          if (index == 0) {
            Navigator.pushReplacementNamed(context, AppRoutes.moodSelection);
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DiscoverScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const EventsDiscoverScreen()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const UserCommunityPage()),
            );
          } else if (index == 4) {
            // Profile route or back to listener profile
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          }
        },
      ),
    );
  }
}
