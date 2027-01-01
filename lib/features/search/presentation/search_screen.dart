import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_dimensions.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';
import 'package:viva/core/widgets/loading_widget.dart';
import 'package:viva/features/search/domain/entities/search_query_params.dart';
import 'package:viva/features/search/domain/entities/search_result_entity.dart';
import 'package:viva/features/search/presentation/viewmodels/search_viewmodel.dart';
import 'package:viva/features/search/presentation/widgets/category_tabs.dart';
import 'package:viva/features/search/presentation/widgets/custom_search_bar.dart';
import 'package:viva/features/search/presentation/widgets/filter_button.dart';
import 'package:viva/features/search/presentation/widgets/search_history_section.dart';
import 'package:viva/features/search/presentation/widgets/search_suggestion_tile.dart';
import 'package:viva/features/search/presentation/widgets/sort_dropdown.dart';

/// Shared Search screen supporting an [initialCategory] ('All', 'Artists',
/// 'Communities', or 'Events') so different screens can open it pre-filtered.
class SearchScreen extends StatefulWidget {
  final String initialCategory;

  const SearchScreen({
    super.key,
    this.initialCategory = 'All',
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncWithViewModelOnOpen();
    });
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategory != widget.initialCategory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<SearchViewModel>().selectCategory(widget.initialCategory);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _syncWithViewModelOnOpen() {
    final vm = context.read<SearchViewModel>();
    _syncControllerText(vm.query);

    final targetCategory =
        SearchCategoryFilter.fromLabel(widget.initialCategory);
    if (vm.selectedCategory != targetCategory) {
      vm.selectCategory(targetCategory.label);
      vm.loadSearchHistory();
    } else if (vm.status == SearchStatus.initial) {
      vm.initialize();
    } else {
      vm.loadSearchHistory();
    }
  }

  void _syncControllerText(String value) {
    if (_searchController.text == value) return;
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _applyQuery(String value) {
    _syncControllerText(value);
    context.read<SearchViewModel>().applyHistoryQuery(value);
  }

  void _handleSuggestionTap(SearchResultEntity item) {
    final vm = context.read<SearchViewModel>();
    vm.saveSearchQuery(item.title);

    if (item.category == SearchResultCategory.artist &&
        item.id.trim().isNotEmpty) {
      Navigator.pushNamed(
        context,
        AppRoutes.artistViewProfile,
        arguments: item.id,
      );
      return;
    }

    if (item.category == SearchResultCategory.event &&
        item.id.trim().isNotEmpty) {
      Navigator.pushNamed(
        context,
        AppRoutes.eventDetail,
        arguments: item.id.trim(),
      );
      return;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Selected "${item.title}" (${item.category.label})',
          style: AppTextStyles.body,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  IconData _iconForCategory(SearchResultCategory category) {
    switch (category) {
      case SearchResultCategory.artist:
        return Icons.mic_external_on_rounded;
      case SearchResultCategory.community:
        return Icons.people_alt_rounded;
      case SearchResultCategory.event:
        return Icons.event_rounded;
    }
  }

  Color _accentColorForCategory(SearchResultCategory category) {
    switch (category) {
      case SearchResultCategory.artist:
        return AppColors.primaryPink;
      case SearchResultCategory.community:
        return AppColors.primaryPurple;
      case SearchResultCategory.event:
        return AppColors.accentCyan;
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.cardRadius),
        ),
        side: BorderSide(color: AppColors.cardBorder),
      ),
      builder: (sheetContext) {
        return Consumer<SearchViewModel>(
          builder: (context, vm, _) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.space24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filters',
                          style: AppTextStyles.heading3,
                        ),
                        if (vm.hasActiveFilters)
                          TextButton(
                            onPressed: vm.clearFilters,
                            child: Text(
                              'Reset',
                              style: AppTextStyles.buttonSmall.copyWith(
                                color: AppColors.primaryPink,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.space8),
                    const Text(
                      'Refine search results across artists, communities, and events.',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppDimensions.space16),
                    Wrap(
                      spacing: AppDimensions.space8,
                      runSpacing: AppDimensions.space8,
                      children: SearchViewModel.defaultAvailableFilters
                          .map((filter) {
                        final isSelected = vm.selectedFilters.contains(filter);
                        return GestureDetector(
                          onTap: () => vm.toggleFilter(filter),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: AppDimensions.chipPadding,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.chipRadius,
                              ),
                              gradient:
                                  isSelected ? AppColors.primaryGradient : null,
                              color:
                                  isSelected ? null : AppColors.unselectedChip,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : AppColors.unselectedChipBorder,
                              ),
                            ),
                            child: Text(
                              filter,
                              style: isSelected
                                  ? AppTextStyles.chipSelected
                                  : AppTextStyles.chipUnselected,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDimensions.space24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildResultsSection(SearchViewModel vm) {
    if (vm.isLoading) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.space24),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const LoadingWidget(size: 28.0),
      );
    }

    if (vm.hasError) {
      return Container(
        padding: AppDimensions.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              vm.errorMessage ?? 'Unable to load search results right now.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.space12),
            TextButton(
              onPressed: vm.executeSearch,
              child: Text(
                'Retry',
                style: AppTextStyles.buttonSmall.copyWith(
                  color: AppColors.primaryPink,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (vm.isEmpty || vm.results.isEmpty) {
      return Container(
        padding: AppDimensions.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Text(
          'No matching suggestions for the current search or filters.',
          style: AppTextStyles.bodySmall,
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: vm.results.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppDimensions.space8),
      itemBuilder: (context, index) {
        final item = vm.results[index];
        final accentColor = _accentColorForCategory(item.category);
        return SearchSuggestionTile(
          title: item.title,
          subtitle: item.subtitle,
          categoryLabel: item.category.label,
          imageUrl: item.imageUrl,
          leadingIcon: _iconForCategory(item.category),
          leadingIconColor: accentColor,
          categoryColor: accentColor,
          isCircularLeading: item.category == SearchResultCategory.artist,
          onTap: () => _handleSuggestionTap(item),
          onTrailingTap: () => _applyQuery(item.title),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.horizontalScreenPadding,
            vertical: AppDimensions.verticalScreenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Optional Back Button + CustomSearchBar
              Row(
                children: [
                  if (canPop) ...[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        tooltip: 'Back',
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: AppColors.primaryText,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.space12),
                  ],
                  Expanded(
                    child: CustomSearchBar(
                      controller: _searchController,
                      hintText: 'Search songs, artists or lyrics...',
                      showFilterIcon: true,
                      hasActiveFilter: vm.hasActiveFilters,
                      onFilterTap: _openFilterSheet,
                      onChanged: vm.onQueryChanged,
                      onSubmitted: (value) => vm.submitQuery(value),
                      onClear: vm.clearQuery,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.space16),

              // 2. CategoryTabs
              CategoryTabs(
                categories: CategoryTabs.defaultCategories,
                selectedCategory: vm.selectedCategoryLabel,
                categoryCounts: vm.categoryCounts,
                onCategoryChanged: vm.selectCategory,
              ),
              const SizedBox(height: AppDimensions.space12),

              // 3. FilterButton & 4. SortDropdown
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FilterButton(
                    label: 'Filters',
                    hasActiveFilters: vm.hasActiveFilters,
                    activeFilterCount:
                        vm.hasActiveFilters ? vm.activeFilterCount : null,
                    onTap: _openFilterSheet,
                  ),
                  const SizedBox(width: AppDimensions.space8),
                  Flexible(
                    child: SortDropdown(
                      options: SortDropdown.defaultOptions,
                      selectedOption: vm.selectedSortLabel,
                      prefixLabel: 'Sort:',
                      onSelected: vm.selectSort,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.space16),

              // Scrollable search suggestions & history area
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 5. SearchSuggestionTile list
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Suggestions',
                            style: AppTextStyles.sectionTitle,
                          ),
                          Text(
                            '${vm.results.length} results',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.accentCyan,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.space12),
                      _buildResultsSection(vm),
                      const SizedBox(height: AppDimensions.space24),

                      // 6. SearchHistorySection
                      if (vm.isHistoryLoading && vm.searchHistory.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: AppDimensions.space8),
                          child: LoadingWidget(size: 20.0),
                        ),
                      if (vm.historyErrorMessage != null)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppDimensions.space8),
                          child: Text(
                            vm.historyErrorMessage!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      SearchHistorySection(
                        items: vm.searchHistory,
                        emptySubtitle:
                            'Tap a suggestion or submit a query to add one.',
                        onItemTap: _applyQuery,
                        onRemoveItem: vm.removeHistoryItem,
                        onClearAll: vm.clearHistory,
                      ),
                      const SizedBox(height: AppDimensions.space16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
