import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';

import '../widgets/account_settings_backdrop.dart';
import '../widgets/privacy_setting_tile.dart';

/// US23 Screen B: Privacy Settings screen using local UI state.
class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _isPublicProfile = true;
  bool _showListeningActivity = true;
  bool _showOnlineStatus = true;

  void _setProfileVisibility(bool isPublic) {
    if (_isPublicProfile == isPublic) return;
    setState(() {
      _isPublicProfile = isPublic;
    });
    AppNotifications.showInfo(
      isPublic ? 'Profile visibility set to Public' : 'Profile visibility set to Private',
    );
  }

  void _toggleListeningActivity(bool value) {
    setState(() {
      _showListeningActivity = value;
    });
    AppNotifications.showInfo(
      value ? 'Listening activity is now visible' : 'Listening activity is now hidden',
    );
  }

  void _toggleOnlineStatus(bool value) {
    setState(() {
      _showOnlineStatus = value;
    });
    AppNotifications.showInfo(
      value ? 'Online status is now visible' : 'Online status is now hidden',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AccountSettingsScaffold(
      title: 'Privacy Settings',
      subtitle: 'Choose what others can see',
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.space16),
        child: Column(
          children: [
            const SizedBox(height: AppDimensions.space8),

            // 1. Profile Visibility Card
            _PrivacyCard(
              padding: const EdgeInsets.all(AppDimensions.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.people_alt_rounded,
                        color: AppColors.primaryPurple,
                        size: 26,
                      ),
                      const SizedBox(width: AppDimensions.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Profile Visibility',
                              style: AppTextStyles.sectionTitle.copyWith(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Control who can view your profile',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.secondaryText,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.space16),
                  _ProfileVisibilitySelector(
                    isPublic: _isPublicProfile,
                    onChanged: _setProfileVisibility,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space16),

            // 2 & 3. Listening Activity & Online Status Switches
            _PrivacyCard(
              child: Column(
                children: [
                  PrivacySettingTile(
                    leading: const Icon(
                      Icons.music_note_rounded,
                      color: AppColors.accentCyan,
                      size: 24,
                    ),
                    title: 'Show Listening Activity',
                    subtitle: "Let others see what you're listening to",
                    value: _showListeningActivity,
                    onChanged: _toggleListeningActivity,
                  ),
                  Divider(
                    color: AppColors.cardBorder.withValues(alpha: 0.8),
                    height: 1,
                    indent: AppDimensions.space16,
                    endIndent: AppDimensions.space16,
                  ),
                  PrivacySettingTile(
                    leading: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: 0.45),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    title: 'Show Online Status',
                    subtitle: "Let others see when you're online",
                    value: _showOnlineStatus,
                    onChanged: _toggleOnlineStatus,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.space16),

            // Informational Note
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.space16,
                vertical: AppDimensions.mediumSpacing,
              ),
              decoration: BoxDecoration(
                color: AppColors.cardBackground.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(AppDimensions.radiusL),
                border: Border.all(
                  color: AppColors.primaryPurple.withValues(alpha: 0.3),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.secondaryText,
                    size: 24,
                  ),
                  const SizedBox(width: AppDimensions.space12),
                  Expanded(
                    child: Text(
                      'You can always change these settings later in your account settings.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: 12.5,
                        height: 1.4,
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

class _PrivacyCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _PrivacyCard({
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.35),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ProfileVisibilitySelector extends StatelessWidget {
  final bool isPublic;
  final ValueChanged<bool> onChanged;

  const _ProfileVisibilitySelector({
    required this.isPublic,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.searchBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.35),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentOption(
              label: 'Public',
              isSelected: isPublic,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _SegmentOption(
              label: 'Private',
              isSelected: !isPublic,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          gradient: isSelected ? AppColors.primaryGradient : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.buttonSmall.copyWith(
            color: isSelected ? AppColors.primaryText : AppColors.secondaryText,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
