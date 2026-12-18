import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

/// Visual semantic variants for [MusicInterestChip].
enum MusicInterestChipStyle {
  standard,
  shared,
  uniqueCurrentUser,
  uniqueListener,
  mood,
}

/// Compact pill chip used to display music genres, artists, moods, and shared
/// or contrasting music preferences across US09 screens.
class MusicInterestChip extends StatelessWidget {
  final String label;
  final MusicInterestChipStyle style;
  final IconData? icon;
  final bool compact;

  const MusicInterestChip({
    super.key,
    required this.label,
    this.style = MusicInterestChipStyle.standard,
    this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _resolvePalette(style);
    final padding = compact
        ? const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.5)
        : const EdgeInsets.symmetric(horizontal: 13.0, vertical: 7.0);
    final fontSize = compact ? 11.0 : 12.5;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: palette.border, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null || palette.defaultIcon != null) ...[
            Icon(
              icon ?? palette.defaultIcon,
              size: compact ? 11.0 : 13.5,
              color: palette.iconColor,
            ),
            SizedBox(width: compact ? 4.0 : 5.5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                color: palette.textColor,
                fontSize: fontSize,
                fontWeight: style == MusicInterestChipStyle.standard
                    ? FontWeight.w500
                    : FontWeight.w600,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _ChipPalette _resolvePalette(MusicInterestChipStyle chipStyle) {
    switch (chipStyle) {
      case MusicInterestChipStyle.standard:
        return _ChipPalette(
          background: AppColors.unselectedChip,
          border: AppColors.unselectedChipBorder,
          textColor: AppColors.primaryText.withValues(alpha: 0.9),
          iconColor: AppColors.secondaryText,
        );
      case MusicInterestChipStyle.shared:
        return _ChipPalette(
          background: AppColors.accentCyan.withValues(alpha: 0.14),
          border: AppColors.accentCyan.withValues(alpha: 0.55),
          textColor: AppColors.primaryText,
          iconColor: AppColors.accentCyan,
          defaultIcon: Icons.check_circle_outline_rounded,
        );
      case MusicInterestChipStyle.uniqueCurrentUser:
        return _ChipPalette(
          background: AppColors.primaryPurple.withValues(alpha: 0.16),
          border: AppColors.primaryPurple.withValues(alpha: 0.55),
          textColor: AppColors.primaryText,
          iconColor: AppColors.primaryPurple,
          defaultIcon: Icons.person_outline_rounded,
        );
      case MusicInterestChipStyle.uniqueListener:
        return _ChipPalette(
          background: AppColors.primaryPink.withValues(alpha: 0.15),
          border: AppColors.primaryPink.withValues(alpha: 0.55),
          textColor: AppColors.primaryText,
          iconColor: AppColors.primaryPink,
          defaultIcon: Icons.auto_awesome_rounded,
        );
      case MusicInterestChipStyle.mood:
        return _ChipPalette(
          background: AppColors.cardBackground,
          border: AppColors.primaryPurple.withValues(alpha: 0.45),
          textColor: AppColors.primaryText,
          iconColor: AppColors.accentCyan,
          defaultIcon: Icons.music_note_rounded,
        );
    }
  }
}

class _ChipPalette {
  final Color background;
  final Color border;
  final Color textColor;
  final Color iconColor;
  final IconData? defaultIcon;

  const _ChipPalette({
    required this.background,
    required this.border,
    required this.textColor,
    required this.iconColor,
    this.defaultIcon,
  });
}
