import 'package:flutter/material.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/gradient_button.dart';

import '../widgets/account_settings_backdrop.dart';

/// US23 Screen D: Password Updated confirmation screen (frontend demonstration).
class PasswordUpdatedScreen extends StatelessWidget {
  const PasswordUpdatedScreen({super.key});

  void _navigateBackToSettings(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacementNamed(context, AppRoutes.settings);
  }

  @override
  Widget build(BuildContext context) {
    return AccountSettingsScaffold(
      showBackButton: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space24,
              vertical: AppDimensions.space24,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppDimensions.space40,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _GlowingSuccessBadge(),
                  const SizedBox(height: AppDimensions.space32),
                  Text(
                    'Password Updated!',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.heading1.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.space12),
                  Text(
                    'Your password has been changed successfully.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle.copyWith(
                      color: AppColors.secondaryText,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.space40),
                  GradientButton(
                    text: 'Back to Settings',
                    onPressed: () => _navigateBackToSettings(context),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GlowingSuccessBadge extends StatelessWidget {
  const _GlowingSuccessBadge();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.85, end: 1.0),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: SizedBox(
        width: 190,
        height: 160,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryPurple.withValues(alpha: 0.42),
                    AppColors.primaryPink.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Container(
              width: 102,
              height: 102,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryPurple.withValues(alpha: 0.35),
                    AppColors.cardBackground.withValues(alpha: 0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: AppColors.primaryPurple,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(alpha: 0.55),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.primaryText,
                size: 54,
              ),
            ),
            Positioned(
              top: 20,
              left: 14,
              child: Icon(
                Icons.music_note_rounded,
                size: 22,
                color: AppColors.primaryPurple.withValues(alpha: 0.8),
              ),
            ),
            Positioned(
              bottom: 24,
              right: 12,
              child: Icon(
                Icons.music_note_rounded,
                size: 20,
                color: AppColors.primaryPink.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
