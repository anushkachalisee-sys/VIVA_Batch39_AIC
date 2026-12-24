import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/core/constants/app_assets.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/features/authentication/presentation/providers/auth_provider.dart';
import 'package:viva/features/listener_profile/presentation/models/achievement_badge_model.dart';
import 'package:viva/features/listener_profile/presentation/viewmodels/achievements_viewmodel.dart';
import 'package:viva/features/listener_profile/presentation/widgets/badge_details_bottom_sheet.dart';

/// US41 Screen A: Achievements Screen displaying all user achievements,
/// progress indicators, levels, and grid of locked & unlocked badges.
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  late AchievementsViewModel _viewModel;
  bool _ownsViewModel = false;

  @override
  void initState() {
    super.initState();
    // Try to get provided ViewModel or create standalone instance
    final auth = Provider.of<AuthProvider?>(context, listen: false);
    _viewModel = AchievementsViewModel();
    _ownsViewModel = true;
    if (auth?.currentUser != null) {
      final user = auth!.currentUser!;
      final username = user.username;
      final handle = (username != null && username.isNotEmpty)
          ? '@$username'
          : '@${user.displayName.toLowerCase().replaceAll(' ', '')}';
      _viewModel.syncWithUser(
        name: user.displayName,
        handle: handle,
      );
    }
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<AchievementsViewModel>(
        builder: (context, viewModel, _) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.primaryText, size: 20),
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              ),
              title: const Text(
                'Achievements',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
              actions: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.earnedBadges);
                  },
                  icon: const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.primaryPink,
                    size: 18,
                  ),
                  label: const Text(
                    'Earned',
                    style: TextStyle(
                      color: AppColors.primaryPink,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. User Profile Section
                  _buildUserProfileSection(viewModel),
                  const SizedBox(height: 16),

                  // 2. Total Earned & Progress Overview Card
                  _buildProgressOverviewCard(viewModel),
                  const SizedBox(height: 20),

                  // 3. Tab Switcher (All Badges vs Earned Only)
                  _buildTabSwitcher(viewModel),
                  const SizedBox(height: 14),

                  // 4. Category Filter Chips
                  _buildCategoryFilterChips(viewModel),
                  const SizedBox(height: 16),

                  // 5. Badge Collection Grid
                  _buildBadgeGrid(viewModel),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Header section displaying profile picture, username, display name, and achievement level.
  Widget _buildUserProfileSection(AchievementsViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          // Glowing Avatar Container
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryPurple.withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(
                AppAssets.avatarPlaceholder,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.avatarPurple,
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 14),

          // User Info & Achievement Level
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  viewModel.displayName,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  viewModel.username,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),

                // Achievement Level Badge Chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryPurple.withValues(alpha: 0.2),
                        AppColors.primaryPink.withValues(alpha: 0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryPink.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        color: AppColors.primaryPink,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        viewModel.achievementLevel,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Card displaying total earned badges counter, overall progress bar, and next achievement goal.
  Widget _buildProgressOverviewCard(AchievementsViewModel viewModel) {
    final nextBadge = viewModel.nextBadgeToUnlock;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.cardBackground,
            AppColors.cardBackground.withValues(alpha: 0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.1),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Counter Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Badge Collection',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        '${viewModel.earnedBadgesCount}',
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ' / ${viewModel.totalBadgesCount} Badges',
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Percentage Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryPurple.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  '${viewModel.overallProgressPercentInt}% Complete',
                  style: const TextStyle(
                    color: AppColors.accentCyan,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Overall Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: viewModel.overallProgressPercentage,
              minHeight: 10,
              backgroundColor: AppColors.unselectedChip,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
            ),
          ),

          // Next Achievement Preview Section
          if (nextBadge != null) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: nextBadge.accentColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    nextBadge.iconData,
                    size: 16,
                    color: nextBadge.accentColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Next Goal: ${nextBadge.name}',
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${nextBadge.currentProgress}/${nextBadge.maxProgress}',
                            style: TextStyle(
                              color: nextBadge.accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: nextBadge.progressPercentage,
                          minHeight: 5,
                          backgroundColor: AppColors.searchBackground,
                          valueColor: AlwaysStoppedAnimation<Color>(nextBadge.accentColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Tab bar switcher between "All Achievements" and "Earned Badges".
  Widget _buildTabSwitcher(AchievementsViewModel viewModel) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => viewModel.setSelectedTabIndex(0),
              child: Container(
                decoration: BoxDecoration(
                  color: viewModel.selectedTabIndex == 0
                      ? AppColors.primaryPurple
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  'All Badges (${viewModel.totalBadgesCount})',
                  style: TextStyle(
                    color: viewModel.selectedTabIndex == 0
                        ? Colors.white
                        : AppColors.secondaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => viewModel.setSelectedTabIndex(1),
              child: Container(
                decoration: BoxDecoration(
                  color: viewModel.selectedTabIndex == 1
                      ? AppColors.primaryPurple
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Earned (${viewModel.earnedBadgesCount})',
                  style: TextStyle(
                    color: viewModel.selectedTabIndex == 1
                        ? Colors.white
                        : AppColors.secondaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Horizontal scrolling category filter chips.
  Widget _buildCategoryFilterChips(AchievementsViewModel viewModel) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: viewModel.availableCategories.map((category) {
          final isSelected = viewModel.selectedCategory.toLowerCase() == category.toLowerCase();
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) => viewModel.setCategoryFilter(category),
              selectedColor: AppColors.primaryPurple.withValues(alpha: 0.3),
              backgroundColor: AppColors.unselectedChip,
              side: BorderSide(
                color: isSelected
                    ? AppColors.primaryPurple
                    : AppColors.unselectedChipBorder,
              ),
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primaryText : AppColors.secondaryText,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Grid View displaying achievements/badges.
  Widget _buildBadgeGrid(AchievementsViewModel viewModel) {
    final badges = viewModel.filteredBadges;

    if (badges.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 12),
            const Text(
              'No Badges Found',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try selecting a different category filter.',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => viewModel.setCategoryFilter('All'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Reset Filter'),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.80,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: badges.length,
      itemBuilder: (context, index) {
        final badge = badges[index];
        return _buildBadgeCard(badge);
      },
    );
  }

  /// Individual Badge Card for Grid View.
  Widget _buildBadgeCard(AchievementBadgeModel badge) {
    return GestureDetector(
      onTap: () => BadgeDetailsBottomSheet.show(context, badge),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: badge.isUnlocked
              ? AppColors.cardBackground
              : AppColors.cardBackground.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: badge.isUnlocked
                ? badge.accentColor.withValues(alpha: 0.5)
                : AppColors.cardBorder,
            width: badge.isUnlocked ? 1.5 : 1.0,
          ),
          boxShadow: badge.isUnlocked
              ? [
                  BoxShadow(
                    color: badge.accentColor.withValues(alpha: 0.15),
                    blurRadius: 10,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Badge Icon with Glow / Lock Indicator
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: badge.isUnlocked
                        ? badge.accentColor.withValues(alpha: 0.2)
                        : AppColors.searchBackground,
                    border: Border.all(
                      color: badge.isUnlocked
                          ? badge.accentColor
                          : AppColors.cardBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    badge.iconData,
                    size: 26,
                    color: badge.isUnlocked
                        ? badge.accentColor
                        : AppColors.secondaryText.withValues(alpha: 0.5),
                  ),
                ),
                if (!badge.isUnlocked)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Badge Name
            Text(
              badge.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: badge.isUnlocked
                    ? AppColors.primaryText
                    : AppColors.secondaryText,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),

            // Short Description
            Text(
              badge.shortDescription,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.secondaryText.withValues(alpha: 0.8),
                fontSize: 11,
                height: 1.2,
              ),
            ),
            const Spacer(),

            // Completion Status / Progress Indicator
            if (badge.isUnlocked) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 11,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      badge.dateEarned ?? 'Unlocked',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Progress',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 9,
                        ),
                      ),
                      Text(
                        '${badge.currentProgress}/${badge.maxProgress}',
                        style: TextStyle(
                          color: badge.accentColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: badge.progressPercentage,
                      minHeight: 4,
                      backgroundColor: AppColors.searchBackground,
                      valueColor: AlwaysStoppedAnimation<Color>(badge.accentColor),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
