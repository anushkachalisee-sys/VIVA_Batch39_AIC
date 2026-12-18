import 'package:flutter/material.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/artist_dashboard/data/models/artist_publishing_models.dart';

/// Expandable Listening Link card for the New Release screen.
///
/// Displays a cyan link icon, current URL or hint, and expand/collapse arrow.
/// Tapping the card, link icon, or arrow toggles the editable URL field.
class ExpandableListeningLinkCard extends StatelessWidget {
  final TextEditingController controller;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const ExpandableListeningLinkCard({
    super.key,
    required this.controller,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final currentLink = controller.text.trim();
    final hasLink = currentLink.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isExpanded
              ? AppColors.primaryPurple.withValues(alpha: 0.55)
              : AppColors.cardBorder,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onToggleExpanded,
                    child: const Icon(
                      Icons.link_rounded,
                      color: AppColors.accentCyan,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Listening link',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasLink
                              ? currentLink
                              : 'Add a streaming or pre-save link',
                          style: TextStyle(
                            color: hasLink
                                ? AppColors.secondaryText
                                : AppColors.searchHint,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.secondaryText,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: AppColors.cardBorder, height: 1),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: controller,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.done,
                    onChanged: onChanged,
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) return null;
                      final hasValidFormat =
                          trimmed.contains('.') && !trimmed.contains(' ');
                      if (!hasValidFormat) {
                        return 'Enter a valid URL (e.g. viva.fm/s/midnight-dreams)';
                      }
                      return null;
                    },
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 13.5,
                    ),
                    decoration: InputDecoration(
                      hintText: 'viva.fm/s/midnight-dreams',
                      hintStyle: const TextStyle(
                        color: AppColors.searchHint,
                        fontSize: 13.5,
                      ),
                      filled: true,
                      fillColor: AppColors.searchBackground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      suffixIcon: hasLink
                          ? IconButton(
                              tooltip: 'Clear link',
                              onPressed: onClear,
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppColors.secondaryText,
                                size: 18,
                              ),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: AppColors.cardBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: AppColors.cardBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.accentCyan,
                          width: 1.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

/// Expandable Public Post / Audience Visibility card shared by both screens.
///
/// Displays a cyan globe icon, active visibility title & subtitle,
/// expand/collapse chevron, and interactive visibility selection tiles.
class ExpandableVisibilityCard extends StatelessWidget {
  final PostVisibility selectedVisibility;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final ValueChanged<PostVisibility> onVisibilitySelected;

  const ExpandableVisibilityCard({
    super.key,
    required this.selectedVisibility,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onVisibilitySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isExpanded
              ? AppColors.primaryPurple.withValues(alpha: 0.55)
              : AppColors.cardBorder,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onToggleExpanded,
                    child: const Icon(
                      Icons.public_rounded,
                      color: AppColors.accentCyan,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedVisibility.title,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedVisibility.subtitle,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.secondaryText,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  const Divider(color: AppColors.cardBorder, height: 1),
                  const SizedBox(height: 10),
                  ...PostVisibility.values.map((option) {
                    final isSelected = option == selectedVisibility;
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: InkWell(
                        onTap: () => onVisibilitySelected(option),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryPurple.withValues(alpha: 0.2)
                                : AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryPurple
                                  : AppColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      option.title,
                                      style: TextStyle(
                                        color: AppColors.primaryText,
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      option.subtitle,
                                      style: const TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: isSelected
                                    ? AppColors.accentCyan
                                    : AppColors.mutedText,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}
