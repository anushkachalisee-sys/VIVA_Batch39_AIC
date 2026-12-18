import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/community/data/models/song_attachment_model.dart';
import 'package:viva/features/community/presentation/pages/start_discussion_screen.dart';
import 'package:viva/features/sharing/data/models/shared_song_model.dart';
import 'package:viva/features/sharing/presentation/pages/shared_song_screen.dart';

/// Bottom sheet widget for sharing a song (Figma Screen 1).
class ShareSongBottomSheet extends StatelessWidget {
  final SharedSongModel song;

  ShareSongBottomSheet({
    super.key,
    SharedSongModel? song,
  }) : song = song ?? SharedSongModel.defaultSample();

  static Future<void> show(BuildContext context, {SharedSongModel? song}) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ShareSongBottomSheet(song: song),
    );
  }

  void _copyLink(BuildContext context) {
    final url = song.shareUrl.startsWith('http') ? song.shareUrl : 'https://${song.shareUrl}';
    Clipboard.setData(ClipboardData(text: url));
    AppNotifications.showSuccess('Link copied to clipboard!');
    Navigator.pop(context);
  }

  void _shareViaMessage(BuildContext context) {
    AppNotifications.showInfo('Link ready to share via Message');
    Navigator.pop(context);
  }

  void _shareToCommunity(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StartDiscussionScreen(),
        settings: RouteSettings(
          arguments: SongAttachmentModel(
            title: song.title,
            artist: song.artist,
            albumArt: song.albumArt,
            duration: song.duration,
          ),
        ),
      ),
    );
  }

  void _shareMore(BuildContext context) {
    final url = song.shareUrl.startsWith('http') ? song.shareUrl : 'https://${song.shareUrl}';
    Clipboard.setData(ClipboardData(text: url));
    AppNotifications.showSuccess('Link copied for sharing');
    Navigator.pop(context);
  }

  void _openSharedSongPage(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SharedSongScreen(song: song),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: mediaQuery.padding.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF141126),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: Color(0xFF2A244D), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF383256),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Sheet Title
          const Text(
            'Share this song',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Song Preview Tile Container
          GestureDetector(
            onTap: () => _openSharedSongPage(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1836),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF2A244D)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      song.albumArt,
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 46,
                        height: 46,
                        color: AppColors.primaryPurple,
                        child: const Icon(Icons.music_note, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${song.artist} · ${song.title}',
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
                  IconButton(
                    icon: const Icon(Icons.ios_share, color: Colors.white, size: 20),
                    onPressed: () => _openSharedSongPage(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 4 Action Option Icons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildOptionItem(
                context,
                icon: Icons.link_rounded,
                label: 'Copy Link',
                onTap: () => _copyLink(context),
              ),
              _buildOptionItem(
                context,
                icon: Icons.send_rounded,
                label: 'Message',
                onTap: () => _shareViaMessage(context),
              ),
              _buildOptionItem(
                context,
                icon: Icons.people_outline_rounded,
                label: 'Community',
                onTap: () => _shareToCommunity(context),
              ),
              _buildOptionItem(
                context,
                icon: Icons.ios_share_rounded,
                label: 'More',
                onTap: () => _shareMore(context),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Shareable Link Display Field
          GestureDetector(
            onTap: () => _copyLink(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF191430),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2E2750)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.link, color: AppColors.accentCyan, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      song.shareUrl,
                      style: const TextStyle(
                        color: AppColors.accentCyan,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Helper Subtext
          const Text(
            'Anyone with the link can open this song.',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF231D40),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF332B5C)),
            ),
            child: Icon(
              icon,
              color: AppColors.accentCyan,
              size: 24,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
