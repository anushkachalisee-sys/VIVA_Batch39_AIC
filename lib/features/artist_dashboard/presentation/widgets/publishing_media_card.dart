import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_dashboard/presentation/providers/artist_publishing_provider.dart';

/// Reusable media preview and upload/replace card for Release Artwork
/// (single square cover) and Project Media (photo list with attachment count).
class PublishingMediaCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? previewImagePath;
  final List<String> attachedImages;
  final bool allowMultiple;
  final String uploadLabel;
  final String replaceLabel;
  final VoidCallback onPickOrReplace;
  final ValueChanged<int>? onRemoveAt;

  const PublishingMediaCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.previewImagePath,
    this.attachedImages = const [],
    this.allowMultiple = false,
    required this.uploadLabel,
    required this.replaceLabel,
    required this.onPickOrReplace,
    this.onRemoveAt,
  });

  bool get _hasMedia =>
      previewImagePath != null && previewImagePath!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryPurple.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.42),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Square Media Preview or Placeholder
              GestureDetector(
                onTap: onPickOrReplace,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _hasMedia
                          ? AppColors.secondaryText.withValues(alpha: 0.7)
                          : AppColors.primaryPurple.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _hasMedia
                      ? Image.asset(
                          previewImagePath!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _MediaPlaceholder(isCompact: true);
                          },
                        )
                      : const _MediaPlaceholder(isCompact: true),
                ),
              ),
              const SizedBox(width: 14),

              // Title, Subtitle & Upload/Replace Action
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: onPickOrReplace,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          _hasMedia ? replaceLabel : uploadLabel,
                          style: const TextStyle(
                            color: Color(0xFFA855F7),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Multi-photo strip for Project Media when 2+ photos are attached
          if (allowMultiple && attachedImages.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: attachedImages.length + 1,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == attachedImages.length) {
                    return InkWell(
                      onTap: onPickOrReplace,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.searchBackground,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.primaryPurple.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: AppColors.accentCyan,
                          size: 20,
                        ),
                      ),
                    );
                  }

                  final path = attachedImages[index];
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          path,
                          width: 46,
                          height: 46,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 46,
                              height: 46,
                              color: AppColors.searchBackground,
                              child: const Icon(
                                Icons.image_outlined,
                                color: AppColors.accentCyan,
                                size: 18,
                              ),
                            );
                          },
                        ),
                      ),
                      if (onRemoveAt != null)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: GestureDetector(
                            onTap: () => onRemoveAt!(index),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 11,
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
        ],
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  final bool isCompact;

  const _MediaPlaceholder({this.isCompact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.searchBackground,
            AppColors.primaryPurple.withValues(alpha: 0.18),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.accentCyan,
          size: isCompact ? 26 : 32,
        ),
      ),
    );
  }
}

/// Interactive gallery picker modal allowing artists to select, replace,
/// add, or remove artwork / studio photos without external platform plugins.
class PublishingMediaPickerSheet extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? selectedPath;
  final List<String> selectedPaths;
  final bool allowMultiple;
  final ValueChanged<String> onImageSelected;
  final VoidCallback? onClearMedia;

  const PublishingMediaPickerSheet({
    super.key,
    required this.title,
    required this.subtitle,
    this.selectedPath,
    this.selectedPaths = const [],
    this.allowMultiple = false,
    required this.onImageSelected,
    this.onClearMedia,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    String? selectedPath,
    List<String> selectedPaths = const [],
    bool allowMultiple = false,
    required ValueChanged<String> onImageSelected,
    VoidCallback? onClearMedia,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppColors.cardBorder),
      ),
      builder: (sheetContext) {
        return PublishingMediaPickerSheet(
          title: title,
          subtitle: subtitle,
          selectedPath: selectedPath,
          selectedPaths: selectedPaths,
          allowMultiple: allowMultiple,
          onImageSelected: onImageSelected,
          onClearMedia: onClearMedia,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final samples = ArtistPublishingProvider.gallerySampleImages;
    final hasAnySelected =
        (selectedPath != null && selectedPath!.isNotEmpty) ||
        selectedPaths.isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: samples.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final path = samples[index];
                final isSelected = allowMultiple
                    ? selectedPaths.contains(path)
                    : selectedPath == path;
                return GestureDetector(
                  onTap: () {
                    onImageSelected(path);
                    Navigator.pop(context);
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accentCyan
                                : AppColors.cardBorder,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          path,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const _MediaPlaceholder();
                          },
                        ),
                      ),
                      if (isSelected)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: AppColors.accentCyan,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: AppColors.background,
                              size: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            if (hasAnySelected && onClearMedia != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    onClearMedia!();
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryPink,
                    side: BorderSide(
                      color: AppColors.primaryPink.withValues(alpha: 0.6),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(
                    allowMultiple ? 'Remove All Photos' : 'Remove Cover',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
