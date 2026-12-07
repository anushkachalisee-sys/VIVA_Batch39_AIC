import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/features/profile/presentation/listener/widgets/profile_bottom_navigation.dart';
import 'package:viva/features/profile/presentation/listener/pages/listener_profile_page.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import '../widgets/trending_discussion_card.dart';
import '../widgets/fan_post_card.dart';
import 'artist_community_page.dart';

class UserCommunityPage extends StatefulWidget {
  const UserCommunityPage({super.key});

  @override
  State<UserCommunityPage> createState() => _UserCommunityPageState();
}

class _UserCommunityPageState extends State<UserCommunityPage> {
  int _selectedTab = 0; // 0: For You, 1: Discussions, 2: Music Matches
  int _currentNavIndex = 3; // Community is index 3
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Sample Trending Discussions
  final List<TrendingDiscussionModel> _trendingDiscussions = [
    TrendingDiscussionModel(
      title: 'Songs that feel like midnight',
      subtitle: '1.4k listening',
      icon: Icons.nightlight_round,
      gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF06B6D4)]),
    ),
    TrendingDiscussionModel(
      title: 'Your forever favourite artist?',
      subtitle: '3.2k discussing',
      icon: Icons.star_rounded,
      gradient: const LinearGradient(colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)]),
    ),
    TrendingDiscussionModel(
      title: 'What song is on your repeat?',
      subtitle: '856 active',
      icon: Icons.repeat_rounded,
      gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF10B981)]),
    ),
  ];

  // Sample Fan Posts
  final List<FanPostModel> _fanPosts = [
    FanPostModel(
      id: '1',
      username: 'Chloe Vance',
      handle: '@synth_dreamer',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '2h ago',
      genreBadge: 'Indie Pop',
      content: 'Just discovered this hidden track and honestly it completely shifted my evening vibe. Anyone else obsessed with dream pop lately?',
      songTitle: 'Midnight Dreams',
      songArtist: 'Lana Del Rey',
      songAlbumArt: AppAssets.lanaDelRey,
      likesCount: 248,
      commentsCount: 34,
      isLiked: true,
    ),
    FanPostModel(
      id: '2',
      username: 'Marcus Brody',
      handle: '@bass_head',
      avatarUrl: AppAssets.sza,
      timeAgo: '4h ago',
      genreBadge: 'R&B Lover',
      content: 'The vocal run on the bridge of SZA’s latest album gives me goosebumps every single time. Masterpiece production!',
      songTitle: 'Snooze',
      songArtist: 'SZA',
      songAlbumArt: AppAssets.sza,
      likesCount: 512,
      commentsCount: 89,
      isLiked: false,
    ),
    FanPostModel(
      id: '3',
      username: 'Elena Rostova',
      handle: '@melody_queen',
      avatarUrl: AppAssets.arianaGrande,
      timeAgo: '6h ago',
      genreBadge: 'Pop Royalty',
      content: 'Looking for recommendations similar to the Eternal Sunshine record. Drop your favorite atmospheric pop albums below!',
      likesCount: 176,
      commentsCount: 42,
      isLiked: false,
    ),
  ];

  void _onBottomNavSelected(int index) {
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
      _showSnackBar('Events screen tapped');
    } else if (index == 3) {
      // Already on Community
    } else if (index == 4) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ListenerProfilePage()),
      );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        content: Text(message, style: const TextStyle(color: Colors.white)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPosts = _searchQuery.isEmpty
        ? _fanPosts
        : _fanPosts.where((post) =>
            post.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            post.username.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (post.songTitle != null && post.songTitle!.toLowerCase().contains(_searchQuery.toLowerCase()))).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header & Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Top Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.people, size: 18, color: Colors.white),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Community',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Your music. Your people.',
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            // Artist Community Quick Switch Button
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ArtistCommunityPage()),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Text(
                                  'Artist View',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.searchBackground,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.searchBorder),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 18),
                                onPressed: () => _showSnackBar('No new notifications'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // B. Search Bar
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _searchQuery = value),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Find discussions, fans, artists...',
                          hintStyle: const TextStyle(color: AppColors.searchHint),
                          prefixIcon: const Icon(Icons.search, color: AppColors.searchHint),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.tune, color: AppColors.searchHint, size: 20),
                            onPressed: () => _showSnackBar('Filter options opened'),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // C. Tabs: For You, Discussions, Music Matches
                    Row(
                      children: [
                        _buildTab('For You', 0),
                        const SizedBox(width: 10),
                        _buildTab('Discussions', 1),
                        const SizedBox(width: 10),
                        _buildTab('Music Matches', 2),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // D. Tab 0 / General Content: Trending Music Discussions
                    if (_selectedTab == 0 || _selectedTab == 1) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Trending Music Discussions',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showSnackBar('Viewing all trending discussions'),
                            child: const Text('See all', style: TextStyle(color: AppColors.primaryPurple)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 156,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _trendingDiscussions.length,
                          itemBuilder: (context, index) {
                            return TrendingDiscussionCard(
                              discussion: _trendingDiscussions[index],
                              onTap: () => _showSnackBar('Joined discussion: ${_trendingDiscussions[index].title}'),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // E. From Your Music People / Posts Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedTab == 2 ? 'Music Matches' : 'From Your Music People',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${filteredPosts.length} posts',
                          style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (filteredPosts.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'No discussions found for "$_searchQuery"',
                            style: const TextStyle(color: AppColors.secondaryText),
                          ),
                        ),
                      )
                    else
                      ...filteredPosts.map((post) => FanPostCard(
                            post: post,
                            onCommentTap: () => _showSnackBar('Opening comments for ${post.username}'),
                            onShareTap: () => _showSnackBar('Post shared!'),
                            onMoreTap: () => _showSnackBar('More options'),
                          )),
                  ],
                ),
              ),
            ),

            // Bottom Navigation
            ProfileBottomNavigation(
              selectedIndex: _currentNavIndex,
              onTabSelected: _onBottomNavSelected,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryPurple : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.secondaryText,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
