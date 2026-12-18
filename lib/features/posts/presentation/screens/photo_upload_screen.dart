import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/features/posts/presentation/providers/post_creation_provider.dart';
import 'package:viva/features/posts/presentation/screens/photo_post_display_screen.dart';
import 'package:viva/features/posts/presentation/screens/video_upload_screen.dart';

class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key});

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  late final TextEditingController _captionController;
  final int _maxChars = 2000;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PostCreationProvider>();
    _captionController = TextEditingController(text: provider.photoCaption);
    _captionController.addListener(() {
      provider.setPhotoCaption(_captionController.text);
    });
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _showAltTextModal() {
    final provider = context.read<PostCreationProvider>();
    final altController = TextEditingController(text: provider.altText);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Alt Text',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Describe the photo for screen readers and accessibility.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: altController,
                maxLines: 4,
                style: const TextStyle(color: AppColors.primaryText, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Artist performing live on stage under a glowing moon...',
                  hintStyle: const TextStyle(color: AppColors.hintText),
                  filled: true,
                  fillColor: AppColors.searchBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.searchBorder),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: GradientButton(
                  text: 'Save Alt Text',
                  onPressed: () {
                    provider.setAltText(altController.text.trim());
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Alt text saved successfully.')),
                    );
                  },
                ),
              ),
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
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...options.map((opt) {
                final isSelected = provider.photoVisibility == opt['title'];
                return ListTile(
                  leading: const Icon(Icons.public, color: AppColors.accentCyan),
                  title: Text(
                    opt['title']!,
                    style: TextStyle(
                      color: isSelected ? AppColors.accentCyan : AppColors.primaryText,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    opt['sub']!,
                    style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.accentCyan)
                      : null,
                  onTap: () {
                    provider.setPhotoVisibility(opt['title']!);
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
    if (provider.selectedPhotos.isEmpty) {
      // Add default sample photo if none selected
      await provider.pickPhotos();
    }

    final post = await provider.publishPhotoPost();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo post published successfully!'),
        backgroundColor: AppColors.success,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PhotoPostDisplayScreen(post: post),
      ),
    );
  }

  void _handleSaveDraft() {
    final provider = context.read<PostCreationProvider>();
    provider.savePhotoDraft();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo post saved as draft.'),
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
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          AppAssets.lanaDelRey,
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Anushka',
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Posting to Community',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // B. Post Type Selector (Photo vs Short Video)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cardBackground,
                        foregroundColor: AppColors.accentCyan,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.accentCyan, width: 1.5),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Photo', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        provider.setPostType('video');
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const VideoUploadScreen()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.searchBackground,
                        foregroundColor: AppColors.secondaryText,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: AppColors.searchBorder),
                        ),
                      ),
                      icon: const Icon(Icons.videocam_outlined, size: 18),
                      label: const Text('Short Video'),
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
                    // C. Photo Upload Section
                    GestureDetector(
                      onTap: () => provider.pickPhotos(multiple: true),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: provider.selectedPhotos.isEmpty
                            ? Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.add_photo_alternate_rounded,
                                      color: AppColors.accentCyan,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Tap to select photos',
                                    style: TextStyle(
                                      color: AppColors.primaryText,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Support JPG, JPEG, PNG · Up to 10 photos',
                                    style: TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Selected Photos',
                                        style: TextStyle(
                                          color: AppColors.primaryText,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '1 / ${provider.selectedPhotos.length}',
                                          style: const TextStyle(
                                            color: AppColors.accentCyan,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      height: 180,
                                      width: double.infinity,
                                      color: AppColors.searchBackground,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.asset(
                                            AppAssets.lanaDelRey,
                                            fit: BoxFit.cover,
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
                                              child: Text(
                                                '1/${provider.selectedPhotos.length}',
                                                style: const TextStyle(color: Colors.white, fontSize: 11),
                                              ),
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
                                          'kathmandu-lights.jpg\n1 photo · 2.4 MB · Ready',
                                          style: TextStyle(
                                            color: AppColors.secondaryText,
                                            fontSize: 11,
                                            height: 1.2,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () => provider.replacePhoto(0),
                                        child: const Text('Replace', style: TextStyle(color: AppColors.accentCyan, fontSize: 12)),
                                      ),
                                      TextButton(
                                        onPressed: () => provider.removePhoto(0),
                                        child: const Text('Remove', style: TextStyle(color: AppColors.error, fontSize: 12)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // D. Caption Section
                    const Text(
                      'Caption',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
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
                              hintText: 'Write your caption...\n#Kathmandu #LunaRae',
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

                    // E. Alt Text Section
                    GestureDetector(
                      onTap: _showAltTextModal,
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
                              child: const Icon(Icons.edit_outlined, color: AppColors.accentCyan, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Alt text',
                                    style: TextStyle(
                                      color: AppColors.primaryText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    provider.altText.isEmpty
                                        ? 'Describe the photo for screen readers.'
                                        : provider.altText,
                                    style: TextStyle(
                                      color: provider.altText.isEmpty
                                          ? AppColors.secondaryText
                                          : AppColors.accentCyan,
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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

                    // F. Post Visibility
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
                                    provider.photoVisibility,
                                    style: const TextStyle(
                                      color: AppColors.primaryText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    provider.photoVisibility == 'Public'
                                        ? 'Anyone on VIVA'
                                        : provider.photoVisibility == 'Followers'
                                            ? 'Only followers'
                                            : 'Only you',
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

            // G. Bottom Action Buttons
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
                      text: 'Publish Photo',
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
