import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

/// Selectable category filter chip for the US09 Listener Discovery Screen.
/// Uses the vibrant VIVA purple gradient when selected and a dark bordered pill
/// when unselected.
class DiscoveryFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const DiscoveryFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.radiusFull);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 9.0),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: isSelected
                ? const LinearGradient(
                    colors: [
                      AppColors.purpleAccent,
                      AppColors.primaryPurple,
                      Color(0xFFA855F7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isSelected ? null : AppColors.unselectedChip,
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryPurple.withValues(alpha: 0.9)
                  : AppColors.unselectedChipBorder,
              width: 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primaryPurple.withValues(alpha: 0.42),
                      blurRadius: 12.0,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: isSelected
                ? AppTextStyles.chipSelected.copyWith(fontWeight: FontWeight.w700)
                : AppTextStyles.chipUnselected,
          ),
        ),
      ),
    );
  }
}
