import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/posts/presentation/providers/post_creation_provider.dart';
import 'package:viva/features/posts/presentation/screens/photo_upload_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_post_display_screen.dart';

class VideoUploadScreen extends StatefulWidget {
  const VideoUploadScreen({super.key});

  @override
  State<VideoUploadScreen> createState() => _VideoUploadScreenState();
}

class _VideoUploadScreenState extends State<VideoUploadScreen> {
  late final TextEditingController _captionController;
  VideoPlayerController? _videoPlayerController;
  bool _isPlaying = false;
  bool _isVideoInitialized = false;
  final int _maxChars = 2000;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PostCreationProvider>();
    _captionController = TextEditingController(text: provider.videoCaption);
    _captionController.addListener(() {
      provider.setVideoCaption(_captionController.text);
    });
    _initVideoPlayer();
  }

  void _initVideoPlayer() {
    // Initialize sample video controller for preview
    _videoPlayerController = VideoPlayerController.asset('assets/audio/sample_video.mp4')
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _isVideoInitialized = true;
          });
        }
      }).catchError((e) {
        debugPrint('Video player init error: $e');
      });
  }

  @override
  void dispose() {
    _captionController.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_videoPlayerController == null || !_isVideoInitialized) return;
    setState(() {
      if (_videoPlayerController!.value.isPlaying) {
        _videoPlayerController!.pause();
        _isPlaying = false;
      } else {
        _videoPlayerController!.play();
        _isPlaying = true;
      }
    });
  }

  void _showCoverFrameModal() {
    final provider = context.read<PostCreationProvider>();
    final frames = ['0:02', '0:04', '0:12', '0:18', '0:22'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Cover Frame',
                style: TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Choose a striking frame from your video to display as the cover thumbnail.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
              ),
              const SizedBox(height: 16),
              ...frames.map((frame) {
                final isSelected = provider.coverFrame == frame;
                return ListTile(
                  leading: const Icon(Icons.image, color: AppColors.accentCyan),
                  title: Text(
                    'Frame at $frame',
                    style: TextStyle(
                      color: isSelected ? AppColors.accentCyan : AppColors.primaryText,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.accentCyan) : null,
                  onTap: () {
                    provider.setCoverFrame(frame);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showVisibilityModal() {
    final provider = context.read<PostCreationProvider>();
    final options = [
      {'title': 'Public', 'sub': 'Anyone on VIVA'},
      {'title': 'Followers', 'sub': 'Only your followers'},
      {'title': 'Private', 'sub': 'Only you can see this'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Post Visibility',
                style: TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...options.map((opt) {
                final isSelected = provider.videoVisibility == opt['title'];
                return ListTile(
                  leading: const Icon(Icons.public, color: AppColors.accentCyan),
                  title: Text(
                    opt['title']!,
                    style: TextStyle(
                      color: isSelected ? AppColors.accentCyan : AppColors.primaryText,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(opt['sub']!, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.accentCyan) : null,
                  onTap: () {
                    provider.setVideoVisibility(opt['title']!);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _handlePublish() async {
    final provider = context.read<PostCreationProvider>();
    if (provider.selectedVideo == null) {
      await provider.pickVideo();
    }

    final post = await provider.publishVideoPost();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Video post published successfully!'),
        backgroundColor: AppColors.success,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPostDisplayScreen(post: post),
      ),
    );
  }

  void _handleSaveDraft() {
    final provider = context.read<PostCreationProvider>();
    provider.saveVideoDraft();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Video post saved as draft.'),
        backgroundColor: AppColors.primaryPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PostCreationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // A. Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.primaryText, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Create Post',
                      style: TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(AppAssets.lanaDelRey, width: 32, height: 32, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 8),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Luna Rae', style: TextStyle(color: AppColors.primaryText, fontSize: 13, fontWeight: FontWeight.bold)),
                              SizedBox(width: 4),
                              Icon(Icons.verified, color: AppColors.accentCyan, size: 13),
                            ],
                          ),
                          Text('Posting to Community', style: TextStyle(color: AppColors.secondaryText, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // B. Post Type Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        provider.setPostType('photo');
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const PhotoUploadScreen()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.searchBackground,
                        foregroundColor: AppColors.secondaryText,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.searchBorder)),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Photo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cardBackground,
                        foregroundColor: AppColors.accentCyan,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.accentCyan, width: 1.5)),
                      ),
                      icon: const Icon(Icons.videocam_outlined, size: 18),
                      label: const Text('Short Video', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // C. & D. Video Upload & Player Preview Section
                    GestureDetector(
                      onTap: provider.pickVideo,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 180,
                                width: double.infinity,
                                color: AppColors.searchBackground,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (_isVideoInitialized && _videoPlayerController != null)
                                      SizedBox.expand(
                                        child: FittedBox(
                                          fit: BoxFit.cover,
                                          child: SizedBox(
                                            width: _videoPlayerController!.value.size.width,
                                            height: _videoPlayerController!.value.size.height,
                                            child: VideoPlayer(_videoPlayerController!),
                                          ),
                                        ),
                                      )
                                    else
                                      Image.asset(AppAssets.lanaDelRey, fit: BoxFit.cover, width: double.infinity),
                                    Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.black45,
                                        shape: BoxShape.circle,
                                      ),
                                      child: IconButton(
                                        onPressed: _togglePlay,
                                        icon: Icon(
                                          _isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 32,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text('0:24', style: TextStyle(color: Colors.white, fontSize: 11)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.check_circle, color: AppColors.accentCyan, size: 16),
                                const SizedBox(width: 6),
                                const Expanded(
                                  child: Text(
                                    'kathmandu-encore.mp4\n0:24 · 9.8 MB · Ready',
                                    style: TextStyle(color: AppColors.secondaryText, fontSize: 11, height: 1.2),
                                  ),
                                ),
                                TextButton(
                                  onPressed: provider.replaceVideo,
                                  child: const Text('Replace', style: TextStyle(color: AppColors.accentCyan, fontSize: 12)),
                                ),
                                TextButton(
                                  onPressed: provider.removeVideo,
                                  child: const Text('Remove', style: TextStyle(color: AppColors.error, fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // E. Caption Section
                    const Text(
                      'Caption',
                      style: TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextField(
                            controller: _captionController,
                            maxLines: 5,
                            maxLength: _maxChars,
                            style: const TextStyle(color: AppColors.primaryText, fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: "Kathmandu, you sang it louder than I did. Here's 24 seconds from the encore.\n#LiveMusic #LunaRae",
                              hintStyle: TextStyle(color: AppColors.hintText),
                              border: InputBorder.none,
                              counterText: '',
                              contentPadding: EdgeInsets.all(16),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Text(
                              '${_captionController.text.length} / $_maxChars',
                              style: const TextStyle(color: AppColors.secondaryText, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // F. Cover Frame Section
                    GestureDetector(
                      onTap: _showCoverFrameModal,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.image_outlined, color: AppColors.accentCyan, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Cover frame',
                                    style: TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Selected at ${provider.coverFrame}',
                                    style: const TextStyle(color: AppColors.accentCyan, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: AppColors.secondaryText),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // G. Visibility
                    GestureDetector(
                      onTap: _showVisibilityModal,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.public, color: AppColors.accentCyan, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    provider.videoVisibility,
                                    style: const TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    provider.videoVisibility == 'Public' ? 'Anyone on VIVA' : 'Restricted',
                                    style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: AppColors.secondaryText),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),

            // H. Bottom Action Buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _handleSaveDraft,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.cardBackground,
                        side: const BorderSide(color: AppColors.primaryPurple),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Save Draft', style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GradientButton(
                      text: 'Publish Video',
                      isLoading: provider.isPublishing,
                      onPressed: _handlePublish,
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
