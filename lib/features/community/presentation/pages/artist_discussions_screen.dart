import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/app/routes/app_routes.dart';
import '../widgets/fan_post_card.dart';
import '../widgets/create_discussion_bottom_sheet.dart';

class ArtistDiscussionsScreen extends StatefulWidget {
  const ArtistDiscussionsScreen({super.key});

  @override
  State<ArtistDiscussionsScreen> createState() => _ArtistDiscussionsScreenState();
}

class _ArtistDiscussionsScreenState extends State<ArtistDiscussionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final bool _isLoading = false;

  final List<String> _categories = ['All', 'Questions', 'Music', 'Events', 'General'];

  final List<FanPostModel> _discussions = [
    FanPostModel(
      id: 'd1',
      username: 'Luna Rae',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '2h ago',
      genreBadge: 'Artist • Verified',
      content: 'Hey Moonies! 🌙 Working on the acoustic version of Eclipse. Which track do you want me to play first in our upcoming live session?',
      category: 'Questions',
      likesCount: 1420,
      commentsCount: 312,
      isLiked: true,
    ),
    FanPostModel(
      id: 'd2',
      username: 'Luna Rae',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '1d ago',
      genreBadge: 'Artist • Verified',
      content: 'Just dropped the synth stem for "Midnight Rain". Listen to the 808 sub-bass mix—what headphones are you using to test it?',
      category: 'Music',
      likesCount: 890,
      commentsCount: 145,
      isLiked: false,
    ),
    FanPostModel(
      id: 'd3',
      username: 'Luna Rae',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '2d ago',
      genreBadge: 'Artist • Verified',
      content: 'Who is coming to the London O2 Arena show next month? We have a special surprise guest opening the night!',
      category: 'Events',
      likesCount: 2150,
      commentsCount: 520,
      isLiked: false,
    ),
    FanPostModel(
      id: 'd4',
      username: 'Luna Rae',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '3d ago',
      genreBadge: 'Artist • Verified',
      content: 'Thank you for 10 million streams on Spotify this week! You all are the absolute best community an artist could ever ask for.',
      category: 'General',
      likesCount: 3400,
      commentsCount: 410,
      isLiked: true,
    ),
    FanPostModel(
      id: 'd5',
      username: 'Luna Rae',
      handle: '@lunarae',
      avatarUrl: AppAssets.lanaDelRey,
      timeAgo: '4d ago',
      genreBadge: 'Artist • Verified',
      content: 'If you could pick any 3 songs from the debut album for an orchestral medley, which ones make your cut?',
      category: 'Questions',
      likesCount: 720,
      commentsCount: 189,
      isLiked: false,
    ),
  ];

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
            _discussions.insert(
              0,
              FanPostModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                username: 'Luna Rae',
                handle: '@lunarae',
                avatarUrl: AppAssets.lanaDelRey,
                timeAgo: 'Just now',
                genreBadge: 'Artist • Verified',
                content: '$title\n\n$content',
                category: _selectedCategory == 'All' ? 'General' : _selectedCategory,
                likesCount: 1,
                commentsCount: 0,
                isLiked: true,
              ),
            );
          });
          _showSnackBar('Public discussion published successfully!');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter discussions by category and search query
    final filteredDiscussions = _discussions.where((d) {
      final matchesCategory = _selectedCategory == 'All' || d.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          d.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d.username.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // A. Screen Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Discussions',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Public conversations with your followers',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Artist Verification Badge Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.verified, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'ARTIST',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Create Post button for Artist Announcement workflow
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.createPost);
                  },
                  icon: const Icon(Icons.post_add, color: Colors.white),
                  label: const Text('Create Community Announcement Post'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cardBackground,
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.accentCyan),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.artistContentManagement);
                  },
                  icon: const Icon(Icons.dashboard_outlined, color: AppColors.primaryPink),
                  label: const Text('Manage Published Content', style: TextStyle(color: AppColors.primaryText)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryPink),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Search Bar & Create Discussion Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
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
                          hintText: 'Search discussions, topics...',
                          hintStyle: TextStyle(color: AppColors.searchHint),
                          prefixIcon: Icon(Icons.search, color: AppColors.searchHint),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Start Discussion Button
                  GestureDetector(
                    onTap: _openCreateDiscussionDialog,
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryPurple.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.add_comment_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 6),
                          Text(
                            'New',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // C. Discussion Categories Horizontal Filter
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryPurple : AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryPurple : AppColors.cardBorder,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.secondaryText,
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Feed Count Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedCategory == 'All' ? 'All Public Discussions' : '$_selectedCategory Discussions',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${filteredDiscussions.length} active',
                    style: const TextStyle(
                      color: AppColors.accentCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // D. Discussion Feed & UI States (Loading, Empty, Populated)
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryPurple),
                    )
                  : filteredDiscussions.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.chat_bubble_outline_rounded, size: 48, color: AppColors.secondaryText),
                                const SizedBox(height: 16),
                                const Text(
                                  'No discussions found',
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _searchQuery.isNotEmpty
                                      ? 'No discussions matching "$_searchQuery".'
                                      : 'No discussions in "$_selectedCategory" category yet.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
                                ),
                                const SizedBox(height: 20),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _searchQuery = '';
                                      _selectedCategory = 'All';
                                      _searchController.clear();
                                    });
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.accentCyan,
                                  ),
                                  child: const Text('Reset Filters'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () async {
                            await Future.delayed(const Duration(milliseconds: 800));
                            setState(() {});
                          },
                          color: AppColors.primaryPurple,
                          backgroundColor: AppColors.cardBackground,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                            itemCount: filteredDiscussions.length,
                            itemBuilder: (context, index) {
                              final post = filteredDiscussions[index];
                              return GestureDetector(
                                onTap: () async {
                                  final updatedPost = await Navigator.pushNamed(
                                    context,
                                    AppRoutes.discussionDetails,
                                    arguments: post,
                                  );
                                  if (updatedPost is FanPostModel) {
                                    setState(() {
                                      final idx = _discussions.indexWhere((d) => d.id == updatedPost.id);
                                      if (idx != -1) {
                                        _discussions[idx] = updatedPost;
                                      }
                                    });
                                  }
                                },
                                child: FanPostCard(
                                  post: post,
                                  onCommentTap: () async {
                                    final updatedPost = await Navigator.pushNamed(
                                      context,
                                      AppRoutes.discussionDetails,
                                      arguments: post,
                                    );
                                    if (updatedPost is FanPostModel) {
                                      setState(() {
                                        final idx = _discussions.indexWhere((d) => d.id == updatedPost.id);
                                        if (idx != -1) {
                                          _discussions[idx] = updatedPost;
                                        }
                                      });
                                    }
                                  },
                                  onShareTap: () => _showSnackBar('Discussion link copied to clipboard'),
                                  onMoreTap: () => _showSnackBar('Options: Pin, Edit, or Delete discussion'),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
