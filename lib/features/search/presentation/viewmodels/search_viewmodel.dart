import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_message_mapper.dart';
import '../../domain/entities/search_query_params.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/usecases/clear_search_history_usecase.dart';
import '../../domain/usecases/get_search_history_usecase.dart';
import '../../domain/usecases/remove_search_history_item_usecase.dart';
import '../../domain/usecases/save_search_query_usecase.dart';
import '../../domain/usecases/search_items_usecase.dart';

/// Asynchronous state for [SearchViewModel].
enum SearchStatus {
  initial,
  loading,
  success,
  empty,
  error,
}

/// ViewModel managing US25 Search & Filters state via [ChangeNotifier].
///
/// Connects the US25 Domain Layer use cases to the presentation layer without
/// duplicating repository, Firestore, or filtering logic.
class SearchViewModel extends ChangeNotifier {
  static const Duration debounceDuration = Duration(milliseconds: 300);
  static const int maxHistoryItems = 20;
  static const List<String> defaultAvailableFilters = [
    'Verified Only',
    'Live Tonight',
    'Trending',
    'Acoustic',
  ];

  final SearchItemsUseCase searchItemsUseCase;
  final GetSearchHistoryUseCase getSearchHistoryUseCase;
  final SaveSearchQueryUseCase saveSearchQueryUseCase;
  final RemoveSearchHistoryItemUseCase removeSearchHistoryItemUseCase;
  final ClearSearchHistoryUseCase clearSearchHistoryUseCase;

  SearchViewModel({
    required this.searchItemsUseCase,
    required this.getSearchHistoryUseCase,
    required this.saveSearchQueryUseCase,
    required this.removeSearchHistoryItemUseCase,
    required this.clearSearchHistoryUseCase,
    SearchCategoryFilter initialCategory = SearchCategoryFilter.all,
  }) : _selectedCategory = initialCategory;

  SearchStatus _status = SearchStatus.initial;
  String _query = '';
  SearchCategoryFilter _selectedCategory;
  final Set<String> _selectedFilters = <String>{};
  SearchSortOption _selectedSort = SearchSortOption.relevance;
  List<SearchResultEntity> _results = const <SearchResultEntity>[];
  Map<String, int> _categoryCounts = const <String, int>{
    'All': 0,
    'Artists': 0,
    'Communities': 0,
    'Events': 0,
  };
  String? _countsQueryFilterKey;
  bool _hasAllCountsForCurrentKey = false;
  String? _errorMessage;

  List<String> _searchHistory = const <String>[];
  bool _isHistoryLoading = false;
  String? _historyErrorMessage;

  Timer? _debounceTimer;
  int _requestEpoch = 0;
  int _historyEpoch = 0;
  bool _isDisposed = false;

  SearchStatus get status => _status;
  String get query => _query;
  SearchCategoryFilter get selectedCategory => _selectedCategory;
  String get selectedCategoryLabel => _selectedCategory.label;
  Set<String> get selectedFilters => Set.unmodifiable(_selectedFilters);
  int get activeFilterCount => _selectedFilters.length;
  bool get hasActiveFilters => _selectedFilters.isNotEmpty;
  SearchSortOption get selectedSort => _selectedSort;
  String get selectedSortLabel => _selectedSort.label;
  List<SearchResultEntity> get results => List.unmodifiable(_results);
  Map<String, int> get categoryCounts => Map.unmodifiable(_categoryCounts);
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == SearchStatus.loading;
  bool get isSuccess => _status == SearchStatus.success;
  bool get isEmpty => _status == SearchStatus.empty;
  bool get hasError => _status == SearchStatus.error;

  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  bool get isHistoryLoading => _isHistoryLoading;
  String? get historyErrorMessage => _historyErrorMessage;

  @visibleForTesting
  bool get hasPendingDebounce => _debounceTimer?.isActive ?? false;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Loads initial search results and recent search history concurrently.
  Future<void> initialize() async {
    await Future.wait([
      executeSearch(),
      loadSearchHistory(),
    ]);
  }

  /// Updates the search query and schedules a 300ms debounced search.
  void onQueryChanged(String value) {
    if (_isDisposed || value == _query) return;

    _query = value;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      if (!_isDisposed) {
        executeSearch();
      }
    });
  }

  /// Bypasses debounce, executes the search immediately, and saves non-empty
  /// queries to search history.
  Future<List<SearchResultEntity>> submitQuery(String value) async {
    if (_isDisposed) return const <SearchResultEntity>[];

    _debounceTimer?.cancel();
    _query = value;
    final resultsFuture = executeSearch();
    await Future.wait([
      resultsFuture,
      saveSearchQuery(value),
    ]);
    return resultsFuture;
  }

  /// Clears the current query and executes an immediate search.
  Future<List<SearchResultEntity>> clearQuery() {
    if (_isDisposed) return Future.value(const <SearchResultEntity>[]);
    if (_query.isEmpty && !hasPendingDebounce) {
      return Future.value(_results);
    }

    _debounceTimer?.cancel();
    _query = '';
    return executeSearch();
  }

  /// Updates the active category tab and executes an immediate search.
  Future<List<SearchResultEntity>> selectCategory(String categoryLabel) {
    if (_isDisposed) return Future.value(const <SearchResultEntity>[]);

    final nextCategory = SearchCategoryFilter.fromLabel(categoryLabel);
    if (nextCategory == _selectedCategory) {
      return Future.value(_results);
    }

    _debounceTimer?.cancel();
    _selectedCategory = nextCategory;
    return executeSearch();
  }

  /// Toggles a filter chip and executes an immediate search.
  Future<List<SearchResultEntity>> toggleFilter(String filter) {
    if (_isDisposed) return Future.value(const <SearchResultEntity>[]);

    _debounceTimer?.cancel();
    if (!_selectedFilters.add(filter)) {
      _selectedFilters.remove(filter);
    }
    return executeSearch();
  }

  /// Clears all active filters and executes an immediate search.
  Future<List<SearchResultEntity>> clearFilters() {
    if (_isDisposed || _selectedFilters.isEmpty) {
      return Future.value(_results);
    }

    _debounceTimer?.cancel();
    _selectedFilters.clear();
    return executeSearch();
  }

  /// Updates the active sort option and executes an immediate search.
  Future<List<SearchResultEntity>> selectSort(String sortLabel) {
    if (_isDisposed) return Future.value(const <SearchResultEntity>[]);

    final nextSort = SearchSortOption.fromLabel(sortLabel);
    if (nextSort == _selectedSort) {
      return Future.value(_results);
    }

    _debounceTimer?.cancel();
    _selectedSort = nextSort;
    return executeSearch();
  }

  /// Executes a search using the current query, category, filters, and sort.
  Future<List<SearchResultEntity>> executeSearch() async {
    if (_isDisposed) return const <SearchResultEntity>[];

    final capturedEpoch = ++_requestEpoch;
    final requestCategory = _selectedCategory;
    final requestCountsKey = _buildCountsKey(_query, _selectedFilters);

    _status = SearchStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final params = SearchQueryParams(
      query: _query,
      category: requestCategory,
      filters: Set<String>.unmodifiable(_selectedFilters),
      sortBy: _selectedSort,
    );

    try {
      final fetched = await searchItemsUseCase.execute(params);
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return const <SearchResultEntity>[];
      }

      _results = fetched;
      _updateCategoryCounts(requestCategory, requestCountsKey, fetched);
      _status = fetched.isEmpty ? SearchStatus.empty : SearchStatus.success;
      notifyListeners();
      return _results;
    } catch (e) {
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return const <SearchResultEntity>[];
      }

      _status = SearchStatus.error;
      _errorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load search results right now.',
      );
      notifyListeners();
      return const <SearchResultEntity>[];
    }
  }

  /// Loads recent search history independently from search results.
  Future<List<String>> loadSearchHistory() async {
    if (_isDisposed) return const <String>[];

    final capturedEpoch = ++_historyEpoch;
    _isHistoryLoading = true;
    _historyErrorMessage = null;
    notifyListeners();

    try {
      final items = await getSearchHistoryUseCase.execute();
      if (_isDisposed || capturedEpoch != _historyEpoch) {
        return const <String>[];
      }

      _searchHistory = _deduplicateAndCapHistory(items);
      _isHistoryLoading = false;
      notifyListeners();
      return _searchHistory;
    } catch (e) {
      if (_isDisposed || capturedEpoch != _historyEpoch) {
        return const <String>[];
      }

      _isHistoryLoading = false;
      _historyErrorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load search history right now.',
      );
      notifyListeners();
      return const <String>[];
    }
  }

  /// Persists [query] to search history, keeping the most recent entry at the
  /// top without duplicates and respecting [maxHistoryItems].
  Future<void> saveSearchQuery(String query) async {
    if (_isDisposed) return;

    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final normalized = _normalizeHistoryQuery(trimmed);
    final updated = List<String>.from(_searchHistory)
      ..removeWhere((item) => _normalizeHistoryQuery(item) == normalized)
      ..insert(0, trimmed);

    _searchHistory = _deduplicateAndCapHistory(updated);
    _historyErrorMessage = null;
    notifyListeners();

    try {
      await saveSearchQueryUseCase.execute(trimmed);
    } catch (e) {
      if (_isDisposed) return;
      _historyErrorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to save search query right now.',
      );
      notifyListeners();
    }
  }

  /// Applies a history item as the active query and executes an immediate search.
  Future<List<SearchResultEntity>> applyHistoryQuery(String query) async {
    if (_isDisposed) return const <SearchResultEntity>[];

    _debounceTimer?.cancel();
    _query = query;
    final resultsFuture = executeSearch();
    await Future.wait([
      resultsFuture,
      saveSearchQuery(query),
    ]);
    return resultsFuture;
  }

  /// Removes a single entry from recent search history.
  Future<void> removeHistoryItem(String query) async {
    if (_isDisposed) return;

    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final normalized = _normalizeHistoryQuery(trimmed);
    _searchHistory = _searchHistory
        .where((item) => _normalizeHistoryQuery(item) != normalized)
        .toList();
    _historyErrorMessage = null;
    notifyListeners();

    try {
      await removeSearchHistoryItemUseCase.execute(trimmed);
    } catch (e) {
      if (_isDisposed) return;
      _historyErrorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to remove search history item right now.',
      );
      notifyListeners();
    }
  }

  /// Clears all recent search history entries.
  Future<void> clearHistory() async {
    if (_isDisposed) return;

    _searchHistory = const <String>[];
    _historyErrorMessage = null;
    notifyListeners();

    try {
      await clearSearchHistoryUseCase.execute();
    } catch (e) {
      if (_isDisposed) return;
      _historyErrorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to clear search history right now.',
      );
      notifyListeners();
    }
  }

  String _buildCountsKey(String query, Set<String> filters) {
    final normalizedQuery = query.trim().toLowerCase();
    final sortedFilters = filters.toList()..sort();
    return '$normalizedQuery|${sortedFilters.join(',')}';
  }

  void _updateCategoryCounts(
    SearchCategoryFilter requestCategory,
    String requestCountsKey,
    List<SearchResultEntity> fetched,
  ) {
    if (_countsQueryFilterKey != requestCountsKey) {
      _categoryCounts = const <String, int>{
        'All': 0,
        'Artists': 0,
        'Communities': 0,
        'Events': 0,
      };
      _hasAllCountsForCurrentKey = false;
      _countsQueryFilterKey = requestCountsKey;
    }

    if (requestCategory == SearchCategoryFilter.all) {
      var artistCount = 0;
      var communityCount = 0;
      var eventCount = 0;
      for (final item in fetched) {
        switch (item.category) {
          case SearchResultCategory.artist:
            artistCount++;
            break;
          case SearchResultCategory.community:
            communityCount++;
            break;
          case SearchResultCategory.event:
            eventCount++;
            break;
        }
      }
      _categoryCounts = {
        'All': fetched.length,
        'Artists': artistCount,
        'Communities': communityCount,
        'Events': eventCount,
      };
      _hasAllCountsForCurrentKey = true;
      return;
    }

    final updated = Map<String, int>.from(_categoryCounts);
    updated[requestCategory.label] = fetched.length;
    if (!_hasAllCountsForCurrentKey) {
      updated['All'] = (updated['Artists'] ?? 0) +
          (updated['Communities'] ?? 0) +
          (updated['Events'] ?? 0);
    }
    _categoryCounts = updated;
  }

  List<String> _deduplicateAndCapHistory(List<String> items) {
    final seen = <String>{};
    final result = <String>[];
    for (final item in items) {
      final trimmed = item.trim();
      if (trimmed.isEmpty) continue;
      final normalized = _normalizeHistoryQuery(trimmed);
      if (seen.add(normalized)) {
        result.add(trimmed);
        if (result.length >= maxHistoryItems) {
          break;
        }
      }
    }
    return result;
  }

  String _normalizeHistoryQuery(String query) {
    return query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }
}
