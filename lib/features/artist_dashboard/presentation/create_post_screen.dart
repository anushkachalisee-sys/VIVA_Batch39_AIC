import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/widgets/gradient_button.dart';
import 'package:viva/app/routes/app_routes.dart';

/// Screen implementing US31: Artist Posts & Announcements creation.
/// Allows artists to compose updates, choose categories, upload media (up to 10 files),
/// attach events, and publish to their community.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _textController = TextEditingController();
  int _characterCount = 0;
  final int _maxCharacters = 2000;
  bool _isLoading = false;

  String _selectedCategory = 'Announcement';
  final List<String> _categories = [
    'Announcement',
    'Behind the Scenes',
    'New Release',
    'Personal Update',
  ];

  final List<String> _selectedMedia = [];
  String? _selectedEvent;

  final List<String> _availableEvents = [
    'Midnight Dreams Live Tour (Oct 14)',
    'VIVA Secret Rooftop Jam (Nov 02)',
    'Virtual Listening Party (Nov 15)',
  ];

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateCharacterCount);
  }

  void _updateCharacterCount() {
    setState(() {
      _characterCount = _textController.text.length;
    });
  }

  @override
  void dispose() {
    _textController.removeListener(_updateCharacterCount);
    _textController.dispose();
    super.dispose();
  }

  void _handleAddMedia() {
    if (_selectedMedia.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 10 files allowed.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _selectedMedia.add('Media File #${_selectedMedia.length + 1}');
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Media file added successfully.'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _removeMedia(int index) {
    setState(() {
      _selectedMedia.removeAt(index);
    });
  }

  void _showEventPicker() {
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
                'Attach an Event',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Select one of your upcoming events to link with this post:',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              ..._availableEvents.map((event) {
                final isSelected = _selectedEvent == event;
                return ListTile(
                  title: Text(
                    event,
                    style: TextStyle(
                      color: isSelected ? AppColors.accentCyan : AppColors.primaryText,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.accentCyan)
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedEvent = event;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
              if (_selectedEvent != null) ...[
                const Divider(color: AppColors.cardBorder),
                ListTile(
                  leading: const Icon(Icons.remove_circle_outline, color: AppColors.error),
                  title: const Text(
                    'Remove Attached Event',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedEvent = null;
                    });
                    Navigator.pop(context);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _handlePublish() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write something for your announcement.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post published successfully to your community!'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Arrow
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.primaryText,
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),

                  // Title
                  const Text(
                    'Create Post',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.artistFanInteractions),
                        icon: const Icon(Icons.forum_outlined, color: AppColors.accentCyan, size: 22),
                        tooltip: 'Fan Interactions',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryPurple,
                            width: 1,
                          ),
                        ),
                        child: const Text(
                          'ARTIST',
                          style: TextStyle(
                            color: AppColors.accentCyan,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Artist Profile Header Row
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/images/artists/lana_del_rey.jpg',
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                AppAssets.soundwaveLogo,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Text(
                                  'LUNA RAE',
                                  style: TextStyle(
                                    color: AppColors.primaryText,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.verified,
                                  color: AppColors.accentCyan,
                                  size: 16,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Posting to your community',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Dedicated Publishing Screens Entry Row
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.photoUpload),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.cardBackground,
                                  side: const BorderSide(color: AppColors.accentCyan),
                                  minimumSize: const Size(0, 42),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.add_a_photo_outlined, color: AppColors.accentCyan, size: 18),
                                label: const Text('Photo Upload', style: TextStyle(color: AppColors.primaryText, fontSize: 13)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.videoUpload),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.cardBackground,
                                  side: const BorderSide(color: AppColors.accentCyan),
                                  minimumSize: const Size(0, 42),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.videocam_outlined, color: AppColors.accentCyan, size: 18),
                                label: const Text('Video Upload', style: TextStyle(color: AppColors.primaryText, fontSize: 13)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.photoPostDisplay),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.cardBackground,
                                  side: BorderSide(color: AppColors.primaryPurple.withValues(alpha: 0.5)),
                                  minimumSize: const Size(0, 42),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.photo_size_select_actual_outlined, color: AppColors.accentCyan, size: 18),
                                label: const Text('Photo Post View', style: TextStyle(color: AppColors.primaryText, fontSize: 13)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.videoPostDisplay),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.cardBackground,
                                  side: BorderSide(color: AppColors.primaryPurple.withValues(alpha: 0.5)),
                                  minimumSize: const Size(0, 42),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.play_circle_outline, color: AppColors.accentCyan, size: 18),
                                label: const Text('Video Post View', style: TextStyle(color: AppColors.primaryText, fontSize: 13)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Post Category Selection
                    const Text(
                      'Select Category',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          selectedColor: AppColors.primaryPurple.withValues(alpha: 0.4),
                          backgroundColor: AppColors.searchBackground,
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.accentCyan : AppColors.primaryText,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected ? AppColors.primaryPurple : AppColors.searchBorder,
                              width: 1.5,
                            ),
                          ),
                          avatar: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: AppColors.accentCyan,
                                  size: 16,
                                )
                              : null,
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // Post Text Editor
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primaryPurple.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextField(
                            controller: _textController,
                            style: AppTextStyles.input,
                            maxLines: 6,
                            minLines: 4,
                            maxLength: _maxCharacters,
                            decoration: InputDecoration(
                              hintText: "What's happening with your music?",
                              hintStyle: AppTextStyles.hint,
                              border: InputBorder.none,
                              counterText: '',
                              contentPadding: const EdgeInsets.all(16),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Emoji Button
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _textController.text += ' 🎵✨';
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.emoji_emotions_outlined,
                                    color: AppColors.secondaryText,
                                    size: 22,
                                  ),
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                ),
                                // Character Counter
                                Text(
                                  '$_characterCount / $_maxCharacters',
                                  style: TextStyle(
                                    color: _characterCount > _maxCharacters
                                        ? AppColors.error
                                        : AppColors.secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Photo / Video Upload Container
                    GestureDetector(
                      onTap: _handleAddMedia,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryPurple.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_photo_alternate_outlined,
                                color: AppColors.accentCyan,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Add Photo/Video',
                              style: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bring your fans behind the music · Up to 10 files (${_selectedMedia.length}/10)',
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Selected Media Previews
                    if (_selectedMedia.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 80,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _selectedMedia.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: AppColors.searchBackground,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.cardBorder),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.image, color: AppColors.accentCyan, size: 28),
                                        const SizedBox(height: 4),
                                        Text(
                                          'File ${index + 1}',
                                          style: const TextStyle(
                                            color: AppColors.secondaryText,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => _removeMedia(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: AppColors.error,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Attach an Event Card
                    GestureDetector(
                      onTap: _showEventPicker,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.cardBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.link,
                                color: AppColors.primaryPurple,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Attach an event',
                                    style: TextStyle(
                                      color: AppColors.primaryText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _selectedEvent ?? 'Optional · Link to one of your events',
                                    style: TextStyle(
                                      color: _selectedEvent != null
                                          ? AppColors.accentCyan
                                          : AppColors.secondaryText,
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _selectedEvent != null ? Icons.check_circle : Icons.add_rounded,
                              color: _selectedEvent != null
                                  ? AppColors.accentCyan
                                  : AppColors.primaryText,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Publish Post Button
                    GradientButton(
                      text: 'Publish Post',
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                      isLoading: _isLoading,
                      onPressed: _handlePublish,
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
