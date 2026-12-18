import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/sharing/data/models/shared_playlist_model.dart';
import 'package:viva/features/sharing/data/models/shared_song_model.dart';
import 'package:viva/features/sharing/presentation/widgets/share_playlist_bottom_sheet.dart';

/// Destination screen displaying details and tracklist of a shared playlist (Figma Screen 4).
class SharedPlaylistScreen extends StatefulWidget {
  final SharedPlaylistModel playlist;

  SharedPlaylistScreen({
    super.key,
    SharedPlaylistModel? playlist,
  }) : playlist = playlist ?? SharedPlaylistModel.defaultSample();

  @override
  State<SharedPlaylistScreen> createState() => _SharedPlaylistScreenState();
}

class _SharedPlaylistScreenState extends State<SharedPlaylistScreen> {
  late SharedPlaylistModel _playlist;

  @override
  void initState() {
    super.initState();
    _playlist = widget.playlist;
  }

  void _toggleSavePlaylist() {
    setState(() {
      _playlist.isSaved = !_playlist.isSaved;
    });
    AppNotifications.showSuccess(
      _playlist.isSaved ? 'Playlist saved to your library' : 'Playlist removed from library',
    );
  }

  void _playFullPlaylist() {
    AppNotifications.showInfo('Now playing playlist "${_playlist.title}"');
  }

  void _playTrack(SharedSongModel track) {
    AppNotifications.showInfo('Playing "${track.title}" by ${track.artist}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Shared playlist',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Shared by Banner Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16122C),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF28214A)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundImage: AssetImage(_playlist.sharedByAvatar),
                                  backgroundColor: AppColors.avatarPlaceholder,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Shared by ${_playlist.sharedBy}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.ios_share, color: Colors.white, size: 18),
                            onPressed: () => SharePlaylistBottomSheet.show(context, playlist: _playlist),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // B. Large Playlist Cover Artwork Container
                    Center(
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryPurple.withValues(alpha: 0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            _playlist.coverArt,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: AppColors.cardBackground,
                              child: const Icon(Icons.queue_music, color: AppColors.accentCyan, size: 60),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // C. Category Badge
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          _playlist.categoryBadge.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.accentCyan,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // D. Playlist Title & Meta
                    Center(
                      child: Text(
                        _playlist.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        'Curated by ${_playlist.curator} · ${_playlist.songCount} songs · ${_playlist.totalDuration}',
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // E. Tracklist Section
                    const Text(
                      'Tracklist',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Tracklist Rows
                    ...List.generate(_playlist.tracks.length, (index) {
                      final track = _playlist.tracks[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16122C),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF28214A)),
                        ),
                        child: Row(
                          children: [
                            // Track Number
                            SizedBox(
                              width: 22,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Song Artwork
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                track.albumArt,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 44,
                                  height: 44,
                                  color: AppColors.cardBackground,
                                  child: const Icon(Icons.music_note, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Track Title & Artist Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    track.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${track.artist} · ${track.duration}',
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),

                            // Play Button
                            IconButton(
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                color: AppColors.accentCyan,
                                size: 22,
                              ),
                              onPressed: () => _playTrack(track),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Bottom Sticky Action Buttons Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFF141126),
                border: Border(top: BorderSide(color: Color(0xFF28214A))),
              ),
              child: Row(
                children: [
                  // Save Playlist Button
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: const BorderSide(color: Color(0xFF332B59)),
                        backgroundColor: const Color(0xFF1E1938),
                      ),
                      onPressed: _toggleSavePlaylist,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _playlist.isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _playlist.isSaved ? 'Saved' : 'Save Playlist',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Play Playlist Button
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryPurple.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _playFullPlaylist,
                        child: const Text(
                          'Play Playlist',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
