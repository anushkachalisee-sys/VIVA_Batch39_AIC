import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_view_profile/presentation/widgets/artist_image.dart';

/// Circular artist profile avatar with a dark cutout border and gradient ring,
/// designed to overlap the bottom-left edge of the artist cover header.
class ArtistProfileAvatar extends StatelessWidget {
  final String imageAssetPath;
  final double size;

  const ArtistProfileAvatar({
    super.key,
    required this.imageAssetPath,
    this.size = 86.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(2.5),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.avatarGradient,
        ),
        child: ClipOval(
          child: ArtistImage(
            path: imageAssetPath,
            fallbackBuilder: (context) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.avatarGradient,
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.primaryText,
                  size: size * 0.45,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
