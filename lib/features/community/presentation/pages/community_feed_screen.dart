import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';
import 'package:viva/features/listener_profile/presentation/pages/listener_profile_page.dart';
import 'package:viva/features/music_discovery/presentation/pages/discover_screen.dart';
import 'package:viva/features/community/presentation/providers/community_provider.dart';
import 'package:viva/features/community/presentation/widgets/discussion_card.dart';
import 'package:viva/features/community/presentation/pages/discussion_thread_screen.dart';
import 'package:viva/features/community/presentation/pages/start_discussion_screen.dart';
import 'package:viva/features/community/presentation/pages/artist_community_page.dart';
import 'package:viva/features/events/presentation/pages/events_discover_screen.dart';
import 'package:viva/features/community_notifications/presentation/providers/community_notification_provider.dart';
import 'package:viva/features/community_notifications/presentation/pages/community_notifications_page.dart';
import 'package:viva/features/community_notifications/presentation/pages/community_alert_detail_page.dart';
import 'package:viva/features/community_notifications/presentation/widgets/in_app_community_alert.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/shared/enums/auth_role.dart';

class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  int _currentNavIndex = 3; // Community index
  final TextEditingController _searchController = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CommunityProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isArtist = authProvider.currentUser?.role == AuthRole.artist;
    final filteredDiscussions = provider.filteredDiscussions;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.people, size: 20, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Community',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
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
                            // + New Discussion Button
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const StartDiscussionScreen()),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryPurple.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.add, color: Colors.white, size: 16),
                                    SizedBox(width: 4),
                                    Text(
                                      'New discussion',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isArtist) ...[
                              const SizedBox(width: 8),
                              // Artist View Switch
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const ArtistCommunityPage()),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.searchBackground,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.searchBorder),
                                  ),
                                  child: const Icon(Icons.star, color: AppColors.primaryPurple, size: 16),
                                ),
                              ),
                            ],
                            const SizedBox(width: 8),
                            // Notification Bell
                            Consumer<CommunityNotificationProvider>(
                              builder: (context, notificationProvider, child) {
                                final unread = notificationProvider.unreadCount;
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const CommunityNotificationsPage()),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: AppColors.searchBackground,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.searchBorder),
                                    ),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        const Icon(Icons.notifications_outlined, color: Colors.white, size: 18),
                                        if (unread > 0)
                                          Positioned(
                                            right: -2,
                                            top: -2,
                                            child: Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: AppColors.accentCyan,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // B. Tabs: For You, Discussions, Music Matches
                    Row(
                      children: [
                        _buildTab(context, provider, 'For You', 0),
                        const SizedBox(width: 10),
                        _buildTab(context, provider, 'Discussions', 1),
                        const SizedBox(width: 10),
                        _buildTab(context, provider, 'Music Matches', 2),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // In-App Community Alert Banner
                    Consumer<CommunityNotificationProvider>(
                      builder: (context, notificationProvider, child) {
                        final alert = notificationProvider.inAppAlertNotification;
                        if (alert == null) return const SizedBox.shrink();
                        return InAppCommunityAlert(
                          notification: alert,
                          onViewAlert: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CommunityAlertDetailPage(notification: alert),
                              ),
                            );
                          },
                          onDismiss: () {
                            notificationProvider.dismissInAppAlert();
                          },
                        );
                      },
                    ),

                    // C. Search Bar
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.searchBorder),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => provider.setSearchQuery(val),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search discussions',
                          hintStyle: const TextStyle(color: AppColors.searchHint),
                          prefixIcon: const Icon(Icons.search, color: AppColors.searchHint),
                          suffixIcon: provider.searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: AppColors.searchHint, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.setSearchQuery('');
                                  },
                                )
                              : const Icon(Icons.tune, color: AppColors.searchHint, size: 20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // D. Category Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _buildCategoryChip(provider, 'All'),
                          _buildCategoryChip(provider, 'Song recs'),
                          _buildCategoryChip(provider, 'Artists'),
                          _buildCategoryChip(provider, 'Live music'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // E. Trending Discussion Banner
                    if (provider.selectedTab != 2) ...[
                      GestureDetector(
                        onTap: () {
                          final trendingDisc = provider.discussions.firstWhere((d) => d.isTrending, orElse: () => provider.discussions.first);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DiscussionThreadScreen(discussion: trendingDisc),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF211D3A), Color(0xFF19182E)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primaryPink,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'TRENDING NOW',
                                          style: TextStyle(
                                            color: AppColors.primaryPink,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Songs that feel like midnight',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'A late-night listening club.',
                                      style: TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: const [
                                            Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.accentCyan),
                                            SizedBox(width: 4),
                                            Text(
                                              '1.2K participants',
                                              style: TextStyle(
                                                color: AppColors.accentCyan,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Text(
                                          'Open thread >',
                                          style: TextStyle(
                                            color: AppColors.primaryPurple,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  AppAssets.lanaDelRey,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // F. All Discussions Section & Sorting
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'All discussions',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        PopupMenuButton<String>(
                          initialValue: provider.sortBy,
                          color: AppColors.cardBackground,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          onSelected: (val) => provider.setSortBy(val),
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'Latest', child: Text('Latest', style: TextStyle(color: Colors.white))),
                            const PopupMenuItem(value: 'Top', child: Text('Top', style: TextStyle(color: Colors.white))),
                          ],
                          child: Row(
                            children: [
                              Text(
                                provider.sortBy,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down, color: AppColors.secondaryText, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Discussions List
                    if (filteredDiscussions.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'No discussions found.',
                            style: TextStyle(color: AppColors.secondaryText),
                          ),
                        ),
                      )
                    else
                      ...filteredDiscussions.map((disc) => DiscussionCard(
                            discussion: disc,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DiscussionThreadScreen(discussion: disc),
                                ),
                              );
                            },
                            onLikeTap: () => provider.toggleLikeDiscussion(disc.discussionId),
                          )),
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

  Widget _buildTab(BuildContext context, CommunityProvider provider, String title, int index) {
    final isSelected = provider.selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setSelectedTab(index),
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

  Widget _buildCategoryChip(CommunityProvider provider, String category) {
    final isSelected = provider.selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(category),
        selected: isSelected,
        onSelected: (_) => provider.setSelectedCategory(category),
        selectedColor: AppColors.primaryPurple,
        backgroundColor: AppColors.cardBackground,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.secondaryText,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
          ),
        ),
      ),
    );
  }
}
