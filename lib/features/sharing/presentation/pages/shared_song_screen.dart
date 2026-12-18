import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/sharing/data/models/shared_song_model.dart';
import 'package:viva/features/sharing/presentation/widgets/share_song_bottom_sheet.dart';

/// Destination screen displaying details of a shared song (Figma Screen 2).
class SharedSongScreen extends StatefulWidget {
  final SharedSongModel song;

  SharedSongScreen({
    super.key,
    SharedSongModel? song,
  }) : song = song ?? SharedSongModel.defaultSample();

  @override
  State<SharedSongScreen> createState() => _SharedSongScreenState();
}

class _SharedSongScreenState extends State<SharedSongScreen> {
  late SharedSongModel _song;
  bool _isPlayingPreview = false;
  int _currentSecond = 0;
  static const int _previewDurationSeconds = 30;
  Timer? _previewTimer;
  final List<double> _waveformHeights = [
    0.4, 0.7, 0.3, 0.9, 0.6, 0.8, 0.4, 1.0, 0.6, 0.7, 0.5, 0.9, 0.3, 0.8, 0.6, 0.4, 0.9, 0.7, 0.5
  ];

  @override
  void initState() {
    super.initState();
    _song = widget.song;
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    super.dispose();
  }

  void _togglePlayPreview() {
    setState(() {
      _isPlayingPreview = !_isPlayingPreview;
    });

    if (_isPlayingPreview) {
      _previewTimer?.cancel();
      _previewTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        setState(() {
          if (_currentSecond < _previewDurationSeconds) {
            _currentSecond++;
          } else {
            _currentSecond = 0;
            _isPlayingPreview = false;
            timer.cancel();
          }
        });
      });
    } else {
      _previewTimer?.cancel();
    }
  }

  void _toggleSaveSong() {
    setState(() {
      _song.isSaved = !_song.isSaved;
    });
    AppNotifications.showSuccess(
      _song.isSaved ? 'Song saved to your library' : 'Song removed from library',
    );
  }

  void _playFullSong() {
    AppNotifications.showInfo('Now playing "${_song.title}" by ${_song.artist}');
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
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
          'Shared song',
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
                                  backgroundImage: AssetImage(_song.sharedByAvatar),
                                  backgroundColor: AppColors.avatarPlaceholder,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Shared by ${_song.sharedBy}',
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
                            onPressed: () => ShareSongBottomSheet.show(context, song: _song),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // B. Large Song Artwork Container
                    Container(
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
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              _song.albumArt,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: AppColors.cardBackground,
                                child: const Icon(Icons.music_note, color: AppColors.accentCyan, size: 60),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // C. Category Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        _song.categoryBadge.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.accentCyan,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // D. Song Title & Artist Meta
                    Text(
                      _song.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_song.artist} · ${_song.releaseInfo}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // E. Interactive Soundwave Audio Preview Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16122C),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF28214A)),
                      ),
                      child: Row(
                        children: [
                          // Play / Pause Circle Button
                          GestureDetector(
                            onTap: _togglePlayPreview,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: AppColors.accentCyan,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _isPlayingPreview ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: const Color(0xFF0D0D1C),
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Soundwave & Progress Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Waveform bars
                                SizedBox(
                                  height: 26,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: List.generate(_waveformHeights.length, (index) {
                                      final progressFraction = _currentSecond / _previewDurationSeconds;
                                      final isPlayed = (index / _waveformHeights.length) <= progressFraction;
                                      final h = _waveformHeights[index];
                                      final animatedH = _isPlayingPreview
                                          ? (h * (0.6 + 0.4 * sin(_currentSecond + index))).clamp(0.2, 1.0)
                                          : h;

                                      return Container(
                                        width: 3,
                                        height: 26 * animatedH,
                                        decoration: BoxDecoration(
                                          color: isPlayed ? AppColors.accentCyan : const Color(0xFF3B335E),
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${_formatTime(_currentSecond)} / 0:30 preview',
                                  style: const TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // F. About This Song Info Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16122C),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF28214A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'About this song',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _song.description,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                  // Save Song Button
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: const BorderSide(color: Color(0xFF332B59)),
                        backgroundColor: const Color(0xFF1E1938),
                      ),
                      onPressed: _toggleSaveSong,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _song.isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _song.isSaved ? 'Saved' : 'Save Song',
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

                  // Play Song Button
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
                        onPressed: _playFullSong,
                        child: const Text(
                          'Play Song',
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
