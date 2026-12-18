import 'package:flutter/material.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';

/// Shared page shell for Artist New Release and Project Update screens.
///
/// Renders the dark navy background with a subtle top purple ambient glow,
/// pins the [bottomBar] cleanly outside the scroll view to prevent overflow,
/// and keeps content responsive across Android screen sizes.
class PublishingScaffold extends StatelessWidget {
  final Widget header;
  final Widget body;
  final Widget bottomBar;

  const PublishingScaffold({
    super.key,
    required this.header,
    required this.body,
    required this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Subtle top radial purple glow matching the VIVA publishing aesthetic.
          Positioned(
            top: -90,
            left: 0,
            right: 0,
            height: 320,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.3),
                    radius: 0.95,
                    colors: [
                      AppColors.primaryPurple.withValues(alpha: 0.24),
                      AppColors.background.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                header,
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: body,
                  ),
                ),
                bottomBar,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Top navigation bar, artist identity row, and publishing type selector pills
/// shared by both New Release and Project Update screens.
class PublishingHeader extends StatelessWidget {
  final String title;
  final ArtistPublishingType selectedType;
  final VoidCallback onBack;
  final ValueChanged<ArtistPublishingType> onTypeSelected;
  final String artistName;
  final String artistSubtitle;
  final String artistAvatarAsset;

  const PublishingHeader({
    super.key,
    required this.title,
    required this.selectedType,
    required this.onBack,
    required this.onTypeSelected,
    this.artistName = 'LUNA RAE',
    this.artistSubtitle = 'Posting to your community',
    this.artistAvatarAsset = AppAssets.lanaDelRey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Navigation Row
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                tooltip: 'Back',
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primaryText,
                  size: 22,
                ),
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentCyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primaryPurple.withValues(alpha: 0.55),
                    width: 1,
                  ),
                ),
                child: const Text(
                  'ARTIST',
                  style: TextStyle(
                    color: AppColors.accentCyan,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Artist Profile Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      artistAvatarAsset,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 40,
                          height: 40,
                          color: AppColors.avatarPlaceholder,
                          child: const Icon(
                            Icons.person,
                            color: AppColors.primaryText,
                            size: 20,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              artistName,
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Tooltip(
                            message: 'Verified VIVA Artist',
                            child: Icon(
                              Icons.verified,
                              color: AppColors.accentCyan,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        artistSubtitle,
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
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Publishing Type Selector Pills
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: ArtistPublishingType.values.map((type) {
                final isSelected = type == selectedType;
                return _PublishingTypeChip(
                  label: type.label,
                  isSelected: isSelected,
                  onTap: () => onTypeSelected(type),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PublishingTypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PublishingTypeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryPurple.withValues(alpha: 0.24)
                : AppColors.cardBackground,
            borderRadius: radius,
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryPurple
                  : AppColors.cardBorder,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.accentCyan,
                  size: 16,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.primaryText
                      : AppColors.secondaryText,
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact cyan status indicator shown when a draft has been saved locally.
class PublishingDraftBanner extends StatelessWidget {
  final String label;

  const PublishingDraftBanner({
    super.key,
    this.label = 'Draft saved locally',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.accentCyan.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bookmark_added_outlined,
            color: AppColors.accentCyan,
            size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.accentCyan,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
