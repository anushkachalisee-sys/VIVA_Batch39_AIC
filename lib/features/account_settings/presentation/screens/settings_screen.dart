import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/utils/app_notifications.dart';
import 'package:viva/features/listener_profile/presentation/widgets/profile_bottom_navigation.dart';

import '../widgets/account_settings_backdrop.dart';
import '../widgets/settings_option_tile.dart';

/// US23 Screen A: Main Account Settings hub.
/// Displays only Privacy Settings and Change Password options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _onBottomNavSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.moodSelection);
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.discover);
      case 2:
        AppNotifications.showInfo('Events coming soon');
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.userCommunity);
      case 4:
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AccountSettingsScaffold(
      title: 'Settings',
      bottomNavigationBar: ProfileBottomNavigation(
        selectedIndex: 4,
        onTabSelected: (index) => _onBottomNavSelected(context, index),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.space16,
          vertical: AppDimensions.space16,
        ),
        child: Column(
          children: [
            const SizedBox(height: AppDimensions.space12),
            const _SettingsHeroHeader(),
            const SizedBox(height: AppDimensions.space24),
            SettingsOptionTile(
              icon: Icons.workspace_premium_rounded,
              title: 'Achievements & Badges',
              subtitle: 'View earned badges, progress & levels',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.achievements);
              },
            ),
            const SizedBox(height: AppDimensions.space16),
            SettingsOptionTile(
              icon: Icons.security_rounded,
              title: 'Privacy Settings',
              subtitle: 'Control who can see your activity',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.privacySettings);
              },
            ),
            const SizedBox(height: AppDimensions.space16),
            SettingsOptionTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change Password',
              subtitle: 'Update your password',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.changePassword);
              },
            ),
            const SizedBox(height: AppDimensions.space16),
            SettingsOptionTile(
              icon: Icons.report_gmailerrorred_rounded,
              title: 'My Reports',
              subtitle: 'Track your submitted content reports',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.myReports);
              },
            ),
            const SizedBox(height: AppDimensions.space16),
            SettingsOptionTile(
              icon: Icons.flag_rounded,
              title: 'Report Content',
              subtitle: 'Submit a new content report',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.reportContent);
              },
            ),
            const SizedBox(height: AppDimensions.space24),
          ],
        ),
      ),
    );
  }
}

class _SettingsHeroHeader extends StatelessWidget {
  const _SettingsHeroHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 110,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryPurple.withValues(alpha: 0.35),
                      AppColors.primaryPink.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardBackground.withValues(alpha: 0.8),
                  border: Border.all(
                    color: AppColors.primaryPurple.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPurple.withValues(alpha: 0.45),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.settings_outlined,
                  size: 42,
                  color: AppColors.primaryText,
                ),
              ),
              Positioned(
                top: 16,
                right: 12,
                child: Icon(
                  Icons.music_note_rounded,
                  size: 22,
                  color: AppColors.primaryPurple.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.space12),
        Text(
          'Manage your account\nand privacy preferences',
          textAlign: TextAlign.center,
          style: AppTextStyles.subtitle.copyWith(
            color: AppColors.secondaryText,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
