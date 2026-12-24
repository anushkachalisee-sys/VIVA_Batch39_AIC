import 'package:flutter/foundation.dart';
import '../models/achievement_badge_model.dart';

/// ViewModel managing state and operations for US41 Achievements & Badges.
class AchievementsViewModel extends ChangeNotifier {
  final List<AchievementBadgeModel> _badges = AchievementBadgeModel.sampleBadges;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  int _selectedTabIndex = 0; // 0 = All Achievements, 1 = Earned Badges

  // Profile display info
  String _displayName = 'Anushka';
  String _username = '@anushka';
  String _achievementLevel = 'Level 5 Music Explorer';

  List<AchievementBadgeModel> get badges => _badges;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  int get selectedTabIndex => _selectedTabIndex;
  String get displayName => _displayName;
  String get username => _username;
  String get achievementLevel => _achievementLevel;

  /// Categories for filter chips
  List<String> get availableCategories => [
        'All',
        'Exploration',
        'Streaming',
        'Events',
        'Social',
        'Matching',
      ];

  int get totalBadgesCount => _badges.length;

  int get earnedBadgesCount => _badges.where((b) => b.isUnlocked).length;

  int get lockedBadgesCount => _badges.where((b) => !b.isUnlocked).length;

  double get overallProgressPercentage {
    if (_badges.isEmpty) return 0.0;
    return earnedBadgesCount / totalBadgesCount;
  }

  int get overallProgressPercentInt => (overallProgressPercentage * 100).round();

  /// Badge nearest to unlock (locked badge with highest progress percentage)
  AchievementBadgeModel? get nextBadgeToUnlock {
    final locked = _badges.where((b) => !b.isUnlocked).toList();
    if (locked.isEmpty) return null;
    locked.sort((a, b) => b.progressPercentage.compareTo(a.progressPercentage));
    return locked.first;
  }

  /// All unlocked badges
  List<AchievementBadgeModel> get earnedBadgesList {
    return _badges.where((b) => b.isUnlocked).toList();
  }

  /// All locked badges
  List<AchievementBadgeModel> get lockedBadgesList {
    return _badges.where((b) => !b.isUnlocked).toList();
  }

  /// Filtered badges according to active tab, selected category, and search query
  List<AchievementBadgeModel> get filteredBadges {
    return _badges.where((badge) {
      // 1. Tab filter
      if (_selectedTabIndex == 1 && !badge.isUnlocked) {
        return false;
      }

      // 2. Category filter
      if (_selectedCategory != 'All' &&
          badge.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }

      // 3. Search query filter
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.trim().toLowerCase();
        final matchName = badge.name.toLowerCase().contains(query);
        final matchDesc = badge.shortDescription.toLowerCase().contains(query);
        final matchCategory = badge.category.toLowerCase().contains(query);
        if (!matchName && !matchDesc && !matchCategory) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void setCategoryFilter(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void syncWithUser({String? name, String? handle, String? level}) {
    if (name != null) _displayName = name;
    if (handle != null) _username = handle;
    if (level != null) _achievementLevel = level;
    notifyListeners();
  }
}
