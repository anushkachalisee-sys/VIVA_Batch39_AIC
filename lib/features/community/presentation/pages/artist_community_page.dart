import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/shared/enums/auth_role.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';
import 'package:viva/features/listener_profile/presentation/pages/listener_profile_page.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';
import '../widgets/artist_profile_card.dart';
import '../widgets/community_stats_card.dart';
import '../widgets/fan_post_card.dart';
import '../widgets/create_discussion_bottom_sheet.dart';

class ArtistCommunityPage extends StatefulWidget {
  const ArtistCommunityPage({super.key});

  @override
  State<ArtistCommunityPage> createState() => _ArtistCommunityPageState();
}

class _ArtistCommunityPageState extends State<ArtistCommunityPage> {
  int _selectedTab = 0; // 0: Discussions, 1: Top Fans, 2: Activity
  int _currentNavIndex = 3; // Community is index 3
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Sample Discussions in Artist Community ("In the Moonroom")
  final List<FanPostModel> _artistDiscussions = [
    FanPostModel(
      id: 'a1',
      username: 'Luna Rae (Artist)',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '1d ago',
      genreBadge: 'Artist',
      content: 'Hey Moonies! 🌙 Working on the acoustic version of Eclipse. Which track do you want me to play first in our next live stream session?',
      likesCount: 1420,
      commentsCount: 312,
      isLiked: true,
    ),
    FanPostModel(
      id: 'a2',
      username: 'Liam Vance',
      handle: '@liam_beats',
      avatarUrl: AppAssets.danielCaesar,
      timeAgo: '2d ago',
      genreBadge: 'Top Fan',
      content: 'We need the full vinyl release of the Moonroom sessions! The sound engineering on track 4 is out of this world.',
      likesCount: 342,
      commentsCount: 56,
      isLiked: false,
    ),
    FanPostModel(
      id: 'a3',
      username: 'Sophie Martin',
      handle: '@soph_music',
      avatarUrl: AppAssets.sza,
      timeAgo: '3d ago',
      genreBadge: 'Super Fan',
      content: 'Luna! Your concert in Chicago changed my life. Can’t wait for the upcoming European tour dates.',
      likesCount: 521,
      commentsCount: 78,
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
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const EventsDiscoverScreen()),
      );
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

  void _openCreateDiscussionDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => CreateDiscussionBottomSheet(
        onSubmit: (title, content) {
          setState(() {
            _artistDiscussions.insert(
              0,
              FanPostModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                username: 'Luna Rae (Artist)',
                handle: '@lunarae',
                avatarUrl: AppAssets.lanaDelRey,
                timeAgo: 'Just now',
                genreBadge: 'Artist',
                content: '$title\n\n$content',
                likesCount: 1,
                commentsCount: 0,
                isLiked: true,
              ),
            );
          });
          _showSnackBar('Discussion published successfully!');
        },
      ),
    );
  }

  Future<void> _openPublishingScreen(String routeName) async {
    final result = await Navigator.pushNamed(context, routeName);
    if (!mounted) return;

    if (result is NewReleaseEntry) {
      setState(() {
        _artistDiscussions.insert(
          0,
          FanPostModel(
            id: result.id,
            username: 'Luna Rae (Artist)',
            handle: '@lunarae',
            avatarUrl: AppAssets.lanaDelRey,
            timeAgo: 'Just now',
            genreBadge: 'Artist • ${result.releaseType.label}',
            content: '${result.title}\n\n${result.announcement}',
            likesCount: 1,
            commentsCount: 0,
            isLiked: true,
          ),
        );
      });
    } else if (result is ProjectUpdateEntry) {
      setState(() {
        _artistDiscussions.insert(
          0,
          FanPostModel(
            id: result.id,
            username: 'Luna Rae (Artist)',
            handle: '@lunarae',
            avatarUrl: AppAssets.lanaDelRey,
            timeAgo: 'Just now',
            genreBadge: 'Artist • ${result.milestone.label}',
            content: '${result.projectName}\n\n${result.updateText}',
            likesCount: 1,
            commentsCount: 0,
            isLiked: true,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isArtist = authProvider.currentUser?.role == AuthRole.artist;

    if (!isArtist) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Access Restricted',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.lock_outline, color: AppColors.primaryPink, size: 64),
                SizedBox(height: 16),
                Text(
                  'Artist Community Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'This page is reserved for verified artist accounts to manage their communities.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final filteredDiscussions = _searchQuery.isEmpty
        ? _artistDiscussions
        : _artistDiscussions.where((d) =>
            d.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            d.username.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Header with Back button, Title, Artist badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Your Community',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'ARTIST',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // B. Artist Profile Card
                    const ArtistProfileCard(
                      artistName: 'LUNA RAE',
                      genre: 'Alternative Pop',
                      followersCount: '128K followers',
                      imageUrl: AppAssets.lanaDelRey,
                    ),
                    const SizedBox(height: 16),

                    // C. Community Statistics
                    const CommunityStatsCard(
                      totalFollowers: '128K',
                      newFollowers: '+8.4K',
                      engagementRate: '12.6%',
                    ),
                    const SizedBox(height: 16),

                    // D. Search Bar
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Search fans and discussions...',
                          hintStyle: TextStyle(color: AppColors.searchHint),
                          prefixIcon: Icon(Icons.search, color: AppColors.searchHint),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // E. Start a Discussion Gradient Button
                    GestureDetector(
                      onTap: _openCreateDiscussionDialog,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryPurple.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.edit_note, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Start a Discussion',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ArtistPublishEntryButton(
                            icon: Icons.album_outlined,
                            label: 'New Release',
                            onTap: () => _openPublishingScreen(AppRoutes.newRelease),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ArtistPublishEntryButton(
                            icon: Icons.graphic_eq_rounded,
                            label: 'Project Update',
                            onTap: () => _openPublishingScreen(AppRoutes.projectUpdate),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // F. Community Tabs: Discussions, Top Fans, Activity
                    Row(
                      children: [
                        _buildTab('Discussions', 0),
                        const SizedBox(width: 10),
                        _buildTab('Top Fans', 1),
                        const SizedBox(width: 10),
                        _buildTab('Activity', 2),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // G. Discussions Section header ("In the Moonroom")
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'In the Moonroom',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Public discussions',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${filteredDiscussions.length} active',
                          style: const TextStyle(color: AppColors.accentCyan, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // H. Discussion Cards List
                    if (_selectedTab == 0) ...[
                      if (filteredDiscussions.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 30),
                            child: Text(
                              'No matching discussions found',
                              style: TextStyle(color: AppColors.secondaryText),
                            ),
                          ),
                        )
                      else
                        ...filteredDiscussions.map((post) => FanPostCard(
                              post: post,
                              onCommentTap: () => _showSnackBar('Opening comments'),
                              onShareTap: () => _showSnackBar('Discussion shared'),
                              onMoreTap: () => _showSnackBar('More options'),
                            )),
                    ] else if (_selectedTab == 1) ...[
                      // Top Fans Tab content
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: const [
                            Icon(Icons.workspace_premium, color: AppColors.accentCyan, size: 36),
                            SizedBox(height: 12),
                            Text(
                              'Top Community Supporters',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Liam Vance, Sophie Martin, and 1.2K others are leading engagement this month.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Activity Tab content
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Recent Community Activity',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 12),
                            Text('• +840 new followers joined today', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                            SizedBox(height: 6),
                            Text('• 312 comments on "Eclipse" acoustic teaser', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                            SizedBox(height: 6),
                            Text('• 94% positive sentiment analysis', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      bottomNavigationBar: ProfileBottomNavigation(
        selectedIndex: _currentNavIndex,
        onTabSelected: _onBottomNavSelected,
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

class _ArtistPublishEntryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ArtistPublishEntryButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primaryPurple.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.accentCyan, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
