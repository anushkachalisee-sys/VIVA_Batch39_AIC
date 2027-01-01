import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/features/music_discovery/data/models/artist_item.dart';
import '../data/models/artist_profile_model.dart';

class ArtistProfileScreen extends StatefulWidget {
  final ArtistItem artist;

  const ArtistProfileScreen({
    super.key,
    required this.artist,
  });

  @override
  State<ArtistProfileScreen> createState() => _ArtistProfileScreenState();
}

class _ArtistProfileScreenState extends State<ArtistProfileScreen> {
  late ArtistItem _artist;
  bool _isExpandedBio = false;

  @override
  void initState() {
    super.initState();
    _artist = widget.artist;
  }

  void _toggleFollow() {
    if (_artist.isFollowing) {
      // Show unfollow confirmation dialog
      _showUnfollowDialog();
    } else {
      setState(() {
        _artist.isFollowing = true;
        // Adjust follower count representation or count string
        _artist = _updateFollowerCount(_artist, true);
      });
      _showSnackBar('Following ${_artist.name}');
    }
  }

  void _showUnfollowDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          title: Text(
            'Unfollow ${_artist.name}?',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'You will no longer receive updates or new release notifications from ${_artist.name}.',
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _artist.isFollowing = false;
                  _artist = _updateFollowerCount(_artist, false);
                });
                _showSnackBar('Unfollowed ${_artist.name}');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPink,
                minimumSize: const Size(80, 36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Unfollow',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  ArtistItem _updateFollowerCount(ArtistItem item, bool isIncrement) {
    // Simple helper to parse and update follower count string e.g. "54.2M followers"
    return item;
  }

  void _toggleFavourite() {
    setState(() {
      _artist.isFavourite = !_artist.isFavourite;
    });
    _showSnackBar(
      _artist.isFavourite
          ? 'Added ${_artist.name} to favourites'
          : 'Removed ${_artist.name} from favourites',
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.surfaceElevated,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A. Artist Cover Section with Banner & Gradient Overlay
            Stack(
              children: [
                _artist.imagePath.startsWith('assets/')
                    ? Image.asset(
                        _artist.imagePath,
                        height: 320,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 320,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                            ),
                            child: const Center(
                              child: Icon(Icons.person, size: 80, color: Colors.white),
                            ),
                          );
                        },
                      )
                    : Image.network(
                        _artist.imagePath,
                        height: 320,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 320,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                            ),
                            child: const Center(
                              child: Icon(Icons.person, size: 80, color: Colors.white),
                            ),
                          );
                        },
                      ),
                // Gradient Overlay for smooth transition to background
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                          AppColors.background.withValues(alpha: 0.8),
                          AppColors.background,
                        ],
                        stops: const [0.0, 0.4, 0.85, 1.0],
                      ),
                    ),
                  ),
                ),
                // Top Action Bar (Back & Share)
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  _artist.isFavourite ? Icons.favorite : Icons.favorite_border,
                                  size: 20,
                                  color: _artist.isFavourite ? AppColors.primaryPink : Colors.white,
                                ),
                                onPressed: _toggleFavourite,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white),
                                onPressed: () async {
                                  final updatedProfile = await Navigator.pushNamed(
                                    context,
                                    AppRoutes.editArtistProfile,
                                    arguments: _artist,
                                  );
                                  if (updatedProfile is ArtistProfileModel && mounted) {
                                    setState(() {
                                      if (updatedProfile.stageName != null && updatedProfile.stageName!.isNotEmpty) {
                                        _artist.name = updatedProfile.stageName!;
                                      } else if (updatedProfile.displayName.isNotEmpty) {
                                        _artist.name = updatedProfile.displayName;
                                      }
                                      if (updatedProfile.bio != null) {
                                        _artist.biography = updatedProfile.bio!;
                                        _artist.description = updatedProfile.bio!;
                                      } else {
                                        _artist.biography = '';
                                        _artist.description = '';
                                      }
                                      if (updatedProfile.location != null) {
                                        _artist.location = updatedProfile.location!;
                                      } else {
                                        _artist.location = '';
                                      }
                                      if (updatedProfile.photoUrl != null && updatedProfile.photoUrl!.isNotEmpty) {
                                        _artist.imagePath = updatedProfile.photoUrl!;
                                      }
                                      if (updatedProfile.genre != null && updatedProfile.genre!.isNotEmpty) {
                                        _artist.genre = updatedProfile.genre!;
                                      }
                                      if (updatedProfile.additionalGenres.isNotEmpty) {
                                        _artist.additionalGenres = updatedProfile.additionalGenres;
                                      }
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.share_outlined, size: 18, color: Colors.white),
                                onPressed: () => _showSnackBar('Share artist link'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // B & C & D & E & F. Artist Information & Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name & Verification Badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _artist.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.verified,
                        color: AppColors.accentCyan,
                        size: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Genre & Followers & Location
                  Row(
                    children: [
                      Text(
                        _artist.genre,
                        style: const TextStyle(
                          color: AppColors.accentCyan,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Text(
                        ' • ',
                        style: TextStyle(color: AppColors.mutedText),
                      ),
                      Text(
                        _artist.followerCount,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: AppColors.mutedText),
                      const SizedBox(width: 4),
                      Text(
                        _artist.location,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.headphones_outlined, size: 14, color: AppColors.mutedText),
                      const SizedBox(width: 4),
                      Text(
                        _artist.monthlyListeners,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Follow & Favourite Action Buttons Row
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _toggleFollow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _artist.isFollowing
                                ? AppColors.unselectedChip
                                : AppColors.primaryPurple,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: _artist.isFollowing
                                    ? AppColors.border
                                    : Colors.transparent,
                              ),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            _artist.isFollowing ? 'Following' : 'Follow',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => _showSnackBar('Playing top tracks for ${_artist.name}'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.primaryPink.withValues(alpha: 0.1),
                          side: const BorderSide(color: AppColors.primaryPink),
                          minimumSize: const Size(120, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_arrow_rounded, color: AppColors.primaryPink, size: 20),
                            SizedBox(width: 4),
                            Text(
                              'Play',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // F. Artist Genres / Styles
                  const Text(
                    'Genres & Styles',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _artist.additionalGenres.map((genre) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.unselectedChip,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.unselectedChipBorder),
                        ),
                        child: Text(
                          genre,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // E. Artist Biography
                  const Text(
                    'Biography',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _artist.biography,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 14,
                            height: 1.5,
                          ),
                          maxLines: _isExpandedBio ? null : 3,
                          overflow: _isExpandedBio ? TextOverflow.visible : TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isExpandedBio = !_isExpandedBio;
                            });
                          },
                          child: Text(
                            _isExpandedBio ? 'Show Less' : 'Read More',
                            style: TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
