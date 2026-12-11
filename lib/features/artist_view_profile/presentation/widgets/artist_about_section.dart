import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';

/// Displays the "About" heading and multiline biography for the artist.
class ArtistAboutSection extends StatelessWidget {
  final String bio;

  const ArtistAboutSection({
    super.key,
    required this.bio,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.horizontalScreenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: AppDimensions.space8),
          Text(
            bio,
            style: AppTextStyles.subtitle.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
