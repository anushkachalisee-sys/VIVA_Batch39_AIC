import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/features/search/domain/entities/search_query_params.dart';
import 'package:viva/features/search/domain/entities/search_result_entity.dart';
import 'package:viva/features/search/domain/repositories/search_repository.dart';
import 'package:viva/features/search/domain/usecases/clear_search_history_usecase.dart';
import 'package:viva/features/search/domain/usecases/get_search_history_usecase.dart';
import 'package:viva/features/search/domain/usecases/remove_search_history_item_usecase.dart';
import 'package:viva/features/search/domain/usecases/save_search_query_usecase.dart';
import 'package:viva/features/search/domain/usecases/search_items_usecase.dart';
import 'package:viva/features/search/presentation/viewmodels/search_viewmodel.dart';

class _FakeSearchRepository implements SearchRepository {
  List<SearchResultEntity> itemsPool = const [];
  final List<String> historyStore = <String>[];
  final List<SearchQueryParams> recordedParams = <SearchQueryParams>[];

  Object? searchError;
  Object? historyError;

  Future<List<SearchResultEntity>> Function(SearchQueryParams params)?
      onSearchItems;

  @override
  Future<List<SearchResultEntity>> searchItems(SearchQueryParams params) async {
    recordedParams.add(params);
    if (searchError != null) {
      throw searchError!;
    }
    if (onSearchItems != null) {
      return onSearchItems!(params);
    }

    final query = params.normalizedQuery;
    return itemsPool.where((item) {
      final matchesCategory = params.category == SearchCategoryFilter.all ||
          item.category.label == params.category.label;
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          (item.subtitle?.toLowerCase().contains(query) ?? false);
      final matchesFilters = params.filters.isEmpty ||
          params.filters.every((f) => item.tags.contains(f));
      return matchesCategory && matchesQuery && matchesFilters;
    }).toList();
  }

  @override
  Future<List<String>> getSearchHistory() async {
    if (historyError != null) throw historyError!;
    return List<String>.from(historyStore);
  }

  @override
  Future<void> saveSearchQuery(String query) async {
    if (historyError != null) throw historyError!;
    historyStore.removeWhere(
      (item) => item.toLowerCase() == query.trim().toLowerCase(),
    );
    historyStore.insert(0, query.trim());
  }

  @override
  Future<void> removeSearchHistoryItem(String query) async {
    if (historyError != null) throw historyError!;
    historyStore.removeWhere(
      (item) => item.toLowerCase() == query.trim().toLowerCase(),
    );
  }

  @override
  Future<void> clearSearchHistory() async {
    if (historyError != null) throw historyError!;
    historyStore.clear();
  }
}

SearchViewModel _createViewModel(
  _FakeSearchRepository repository, {
  SearchCategoryFilter initialCategory = SearchCategoryFilter.all,
}) {
  return SearchViewModel(
    searchItemsUseCase: SearchItemsUseCase(repository),
    getSearchHistoryUseCase: GetSearchHistoryUseCase(repository),
    saveSearchQueryUseCase: SaveSearchQueryUseCase(repository),
    removeSearchHistoryItemUseCase: RemoveSearchHistoryItemUseCase(repository),
    clearSearchHistoryUseCase: ClearSearchHistoryUseCase(repository),
    initialCategory: initialCategory,
  );
}

const _sampleItems = <SearchResultEntity>[
  SearchResultEntity(
    id: 'a1',
    title: 'Sajjan Raj Vaidya',
    subtitle: 'Indie Folk',
    category: SearchResultCategory.artist,
    tags: ['Verified Only', 'Trending'],
    popularity: 98,
    isVerified: true,
  ),
  SearchResultEntity(
    id: 'a2',
    title: 'Aurora',
    subtitle: 'Art Pop',
    category: SearchResultCategory.artist,
    tags: ['Verified Only'],
    popularity: 92,
    isVerified: true,
  ),
  SearchResultEntity(
    id: 'c1',
    title: 'Indie Rock Hub',
    subtitle: '14.8K members',
    category: SearchResultCategory.community,
    tags: ['Trending'],
    popularity: 85,
  ),
  SearchResultEntity(
    id: 'e1',
    title: 'Kathmandu Acoustic Night',
    subtitle: 'Patan',
    category: SearchResultCategory.event,
    tags: ['Live Tonight', 'Acoustic'],
    popularity: 89,
  ),
];

void main() {
  group('SearchViewModel state & search execution', () {
    test('1. starts in initial state with default values', () {
      final repo = _FakeSearchRepository();
      final vm = _createViewModel(repo);

      expect(vm.status, SearchStatus.initial);
      expect(vm.query, '');
      expect(vm.selectedCategory, SearchCategoryFilter.all);
      expect(vm.selectedFilters, isEmpty);
      expect(vm.activeFilterCount, 0);
      expect(vm.hasActiveFilters, isFalse);
      expect(vm.selectedSort, SearchSortOption.relevance);
      expect(vm.results, isEmpty);
      expect(vm.categoryCounts, {
        'All': 0,
        'Artists': 0,
        'Communities': 0,
        'Events': 0,
      });
      expect(vm.errorMessage, isNull);
      expect(vm.searchHistory, isEmpty);

      vm.dispose();
    });

    test('2. successful search populates results and status', () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await vm.executeSearch();

      expect(vm.status, SearchStatus.success);
      expect(vm.isSuccess, isTrue);
      expect(vm.isLoading, isFalse);
      expect(vm.results.length, 4);
      expect(vm.errorMessage, isNull);

      vm.dispose();
    });

    test('3. empty search results transitions to empty status', () async {
      final repo = _FakeSearchRepository()..itemsPool = const [];
      final vm = _createViewModel(repo);

      await vm.executeSearch();

      expect(vm.status, SearchStatus.empty);
      expect(vm.isEmpty, isTrue);
      expect(vm.results, isEmpty);
      expect(vm.errorMessage, isNull);

      vm.dispose();
    });

    test('4. search errors set error status and clear loading', () async {
      final repo = _FakeSearchRepository()
        ..searchError = const ServerFailure(
          'Permission denied',
          code: 'permission-denied',
        );
      final vm = _createViewModel(repo);

      await vm.executeSearch();

      expect(vm.status, SearchStatus.error);
      expect(vm.hasError, isTrue);
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, isNotNull);
      expect(vm.errorMessage, isNotEmpty);

      vm.dispose();
    });
  });

  group('SearchViewModel debouncing & concurrency', () {
    test('5. onQueryChanged debounces for 300ms before calling use case',
        () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      vm.onQueryChanged('Aurora');
      expect(vm.query, 'Aurora');
      expect(vm.hasPendingDebounce, isTrue);
      expect(repo.recordedParams, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(vm.hasPendingDebounce, isFalse);
      expect(repo.recordedParams.length, 1);
      expect(repo.recordedParams.single.query, 'Aurora');
      expect(vm.results.map((e) => e.id).toList(), ['a2']);

      vm.dispose();
    });

    test('6. rapid onQueryChanged cancels previous timer', () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      vm.onQueryChanged('A');
      await Future<void>.delayed(const Duration(milliseconds: 120));
      vm.onQueryChanged('Au');
      await Future<void>.delayed(const Duration(milliseconds: 120));
      vm.onQueryChanged('Aurora');

      expect(repo.recordedParams, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(repo.recordedParams.length, 1);
      expect(repo.recordedParams.single.query, 'Aurora');

      vm.dispose();
    });

    test('7. request race-condition protection ignores stale responses',
        () async {
      final firstCompleter = Completer<List<SearchResultEntity>>();
      final secondCompleter = Completer<List<SearchResultEntity>>();
      var callCount = 0;

      final repo = _FakeSearchRepository()
        ..onSearchItems = (params) {
          callCount++;
          return callCount == 1
              ? firstCompleter.future
              : secondCompleter.future;
        };

      final vm = _createViewModel(repo);

      final firstFuture = vm.executeSearch();
      final secondFuture = vm.selectCategory('Events');

      secondCompleter.complete([_sampleItems[3]]);
      await secondFuture;

      expect(vm.results.map((e) => e.id).toList(), ['e1']);

      // Complete stale first request with different items; must be ignored.
      firstCompleter.complete(_sampleItems);
      await firstFuture;

      expect(vm.results.map((e) => e.id).toList(), ['e1']);
      expect(vm.selectedCategory, SearchCategoryFilter.events);

      vm.dispose();
    });
  });

  group('SearchViewModel category, filters, sorting & counts', () {
    test('8. category changes execute search immediately', () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await vm.selectCategory('Artists');

      expect(vm.selectedCategory, SearchCategoryFilter.artists);
      expect(repo.recordedParams.length, 1);
      expect(repo.recordedParams.single.category, SearchCategoryFilter.artists);
      expect(vm.results.length, 2);

      vm.dispose();
    });

    test('9. filter toggling and clearing update state and execute search',
        () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await vm.toggleFilter('Verified Only');
      expect(vm.selectedFilters, {'Verified Only'});
      expect(vm.activeFilterCount, 1);
      expect(vm.hasActiveFilters, isTrue);
      expect(vm.results.length, 2);

      await vm.toggleFilter('Trending');
      expect(vm.activeFilterCount, 2);
      expect(vm.results.map((e) => e.id).toList(), ['a1']);

      await vm.clearFilters();
      expect(vm.selectedFilters, isEmpty);
      expect(vm.hasActiveFilters, isFalse);
      expect(vm.results.length, 4);

      vm.dispose();
    });

    test('10. sorting changes execute search immediately with updated sort',
        () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await vm.selectSort('Alphabetical');

      expect(vm.selectedSort, SearchSortOption.alphabetical);
      expect(repo.recordedParams.length, 1);
      expect(repo.recordedParams.single.sortBy, SearchSortOption.alphabetical);

      vm.dispose();
    });

    test('11. changing category preserves cached counts for other categories',
        () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await vm.executeSearch();
      expect(vm.categoryCounts, {
        'All': 4,
        'Artists': 2,
        'Communities': 1,
        'Events': 1,
      });

      await vm.selectCategory('Artists');
      expect(vm.results.length, 2);
      expect(vm.categoryCounts, {
        'All': 4,
        'Artists': 2,
        'Communities': 1,
        'Events': 1,
      });
      expect(repo.recordedParams.length, 2);

      // Changing query/filter invalidates stale counts from previous key.
      await vm.toggleFilter('Trending');
      expect(vm.categoryCounts, {
        'All': 1,
        'Artists': 1,
        'Communities': 0,
        'Events': 0,
      });

      vm.dispose();
    });

    test('11b. starting on non-All category keeps All count consistent',
        () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(
        repo,
        initialCategory: SearchCategoryFilter.artists,
      );

      await vm.executeSearch();
      expect(vm.categoryCounts, {
        'All': 2,
        'Artists': 2,
        'Communities': 0,
        'Events': 0,
      });

      await vm.selectCategory('Events');
      expect(vm.categoryCounts, {
        'All': 3,
        'Artists': 2,
        'Communities': 0,
        'Events': 1,
      });

      vm.dispose();
    });

    test('11c. onQueryChanged and clearQuery skip redundant no-op calls',
        () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      // Already empty with no pending debounce: clearQuery is a no-op.
      await vm.clearQuery();
      expect(repo.recordedParams, isEmpty);

      // Same value as current query ('') does not schedule debounce.
      vm.onQueryChanged('');
      expect(vm.hasPendingDebounce, isFalse);

      vm.dispose();
    });
  });

  group('SearchViewModel search history', () {
    test('12. loads search history independently without altering search status',
        () async {
      final repo = _FakeSearchRepository()
        ..historyStore.addAll(['Aurora', 'Indie Rock Hub']);
      final vm = _createViewModel(repo);

      await vm.loadSearchHistory();

      expect(vm.searchHistory, ['Aurora', 'Indie Rock Hub']);
      expect(vm.status, SearchStatus.initial);
      expect(vm.isHistoryLoading, isFalse);

      // History failure should not corrupt search result state.
      repo.historyError = const ServerFailure('History error');
      await vm.loadSearchHistory();
      expect(vm.status, SearchStatus.initial);
      expect(vm.errorMessage, isNull);
      expect(vm.historyErrorMessage, isNotNull);

      vm.dispose();
    });

    test('13. saves history, deduplicates, keeps newest first, and caps at 20',
        () async {
      final repo = _FakeSearchRepository();
      final vm = _createViewModel(repo);

      for (var i = 1; i <= 25; i++) {
        await vm.saveSearchQuery('query $i');
      }
      expect(vm.searchHistory.length, 20);
      expect(vm.searchHistory.first, 'query 25');

      // Duplicate with different casing/spacing moves to top without growing.
      await vm.saveSearchQuery('  QUERY   10  ');
      expect(vm.searchHistory.length, 20);
      expect(vm.searchHistory.first, 'QUERY   10');
      expect(
        vm.searchHistory
            .where(
              (q) =>
                  q.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') ==
                  'query 10',
            )
            .length,
        1,
      );

      // Empty/whitespace query is ignored.
      await vm.saveSearchQuery('   ');
      expect(vm.searchHistory.length, 20);

      vm.dispose();
    });

    test('14. removes individual history item', () async {
      final repo = _FakeSearchRepository()
        ..historyStore.addAll(['Aurora', 'Indie Rock Hub']);
      final vm = _createViewModel(repo);
      await vm.loadSearchHistory();

      await vm.removeHistoryItem('aurora');

      expect(vm.searchHistory, ['Indie Rock Hub']);
      expect(repo.historyStore, ['Indie Rock Hub']);

      vm.dispose();
    });

    test('15. clears all search history', () async {
      final repo = _FakeSearchRepository()
        ..historyStore.addAll(['Aurora', 'Indie Rock Hub']);
      final vm = _createViewModel(repo);
      await vm.loadSearchHistory();

      await vm.clearHistory();

      expect(vm.searchHistory, isEmpty);
      expect(repo.historyStore, isEmpty);

      vm.dispose();
    });
  });

  group('SearchViewModel lifecycle & disposal', () {
    test('16. dispose cancels pending debounce timer and prevents notifications',
        () async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);
      var notificationCount = 0;
      vm.addListener(() => notificationCount++);

      vm.onQueryChanged('Aurora');
      expect(vm.hasPendingDebounce, isTrue);

      vm.dispose();
      expect(vm.hasPendingDebounce, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(repo.recordedParams, isEmpty);
      expect(notificationCount, 0);
    });
  });
}
