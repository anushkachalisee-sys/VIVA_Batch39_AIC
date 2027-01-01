import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/di/dependency_injection.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/artist_dashboard/data/artist_post_model.dart';
import 'package:viva/features/artist_dashboard/presentation/artist_post_provider.dart';

/// Screen implementing US33: Artist Content Management.
/// Allows artists to view, filter, edit, and delete published posts and announcements.
class ArtistContentManagementScreen extends StatefulWidget {
  const ArtistContentManagementScreen({super.key});

  @override
  State<ArtistContentManagementScreen> createState() =>
      _ArtistContentManagementScreenState();
}

class _ArtistContentManagementScreenState
    extends State<ArtistContentManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ArtistPostProvider _provider;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _provider = DependencyInjection.artistPostProvider;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.fetchArtistPosts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndDelete(ArtistPostModel post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Content',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this ${post.category.toLowerCase()}? This action cannot be undone.',
          style: const TextStyle(color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _provider.deletePost(post.postId);
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Content deleted successfully.'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _provider.errorMessage ?? 'Failed to delete content.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.primaryText),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Content Management',
            style: TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primaryPink,
            labelColor: AppColors.primaryPink,
            unselectedLabelColor: AppColors.secondaryText,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Posts'),
              Tab(text: 'Announcements'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline,
                color: AppColors.primaryPink,
              ),
              onPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.createPost);
                _provider.fetchArtistPosts();
              },
            ),
          ],
        ),
        body: Consumer<ArtistPostProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading && provider.artistPosts.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryPink,
                ),
              );
            }

            final posts = provider.artistPosts;
            if (posts.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.article_outlined,
                        size: 64,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No Published Content',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Create your first post or announcement to manage it here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                      const SizedBox(height: 24),
                      GradientButton(
                        text: 'Create New Post',
                        onPressed: () async {
                          await Navigator.pushNamed(
                            context,
                            AppRoutes.createPost,
                          );
                          provider.fetchArtistPosts();
                        },
                      ),
                    ],
                  ),
                ),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _buildContentList(posts),
                _buildContentList(
                  posts.where((p) => p.category != 'Announcement').toList(),
                ),
                _buildContentList(
                  posts.where((p) => p.category == 'Announcement').toList(),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primaryPink,
          child: const Icon(Icons.add, color: Colors.white),
          onPressed: () async {
            await Navigator.pushNamed(context, AppRoutes.createPost);
            _provider.fetchArtistPosts();
          },
        ),
      ),
    );
  }

  Widget _buildContentList(List<ArtistPostModel> items) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'No items found in this category.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primaryPink,
      onRefresh: () => _provider.fetchArtistPosts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final post = items[index];
          return Card(
            color: AppColors.cardBackground,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPink.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          post.category,
                          style: const TextStyle(
                            color: AppColors.primaryPink,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        _formatDate(post.createdAt),
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    post.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 15,
                    ),
                  ),
                  if (post.mediaUrls.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        color: AppColors.cardBorder,
                        child: const Center(
                          child: Icon(
                            Icons.image,
                            color: AppColors.secondaryText,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.cardBorder),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.primaryPink,
                        ),
                        label: const Text(
                          'Edit',
                          style: TextStyle(color: AppColors.primaryPink),
                        ),
                        onPressed: () async {
                          if (post.category == 'Announcement') {
                            await Navigator.pushNamed(
                              context,
                              AppRoutes.editAnnouncement,
                              arguments: post,
                            );
                          } else {
                            await Navigator.pushNamed(
                              context,
                              AppRoutes.editPost,
                              arguments: post,
                            );
                          }
                          _provider.fetchArtistPosts();
                        },
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: AppColors.error,
                        ),
                        label: const Text(
                          'Delete',
                          style: TextStyle(color: AppColors.error),
                        ),
                        onPressed: () => _confirmAndDelete(post),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
