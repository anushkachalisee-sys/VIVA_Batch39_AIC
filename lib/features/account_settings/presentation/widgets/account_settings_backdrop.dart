import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

/// Shared ambient purple/pink glow backdrop and top header bar
/// for the Account Settings & Privacy screens.
class AccountSettingsScaffold extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBackTap;
  final Widget body;
  final Widget? bottomNavigationBar;

  const AccountSettingsScaffold({
    super.key,
    this.title,
    this.subtitle,
    this.showBackButton = true,
    this.onBackTap,
    required this.body,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          // Subtle cosmic ambient glow accents matching VIVA dark theme
          Positioned(
            top: -80,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryPurple.withValues(alpha: 0.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryPink.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                if (showBackButton || title != null)
                  _HeaderBar(
                    title: title,
                    subtitle: subtitle,
                    showBackButton: showBackButton,
                    onBackTap: onBackTap,
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBackTap;

  const _HeaderBar({
    this.title,
    this.subtitle,
    required this.showBackButton,
    this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.space12,
        AppDimensions.space8,
        AppDimensions.space12,
        AppDimensions.space4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: showBackButton
                    ? IconButton(
                        tooltip: 'Back',
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.primaryText,
                          size: 20,
                        ),
                        onPressed:
                            onBackTap ??
                            () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }
                            },
                      )
                    : null,
              ),
              Expanded(
                child: title != null
                    ? Text(
                        title!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.heading3.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 44, height: 44),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle.copyWith(fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}
