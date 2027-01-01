import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viva/app/routes/app_routes.dart';
import 'package:viva/app/theme/app_theme.dart';
import 'package:viva/core/errors/failures.dart';
import 'package:viva/core/widgets/loading_widget.dart';
import 'package:viva/features/search/domain/entities/search_query_params.dart';
import 'package:viva/features/search/domain/entities/search_result_entity.dart';
import 'package:viva/features/search/domain/repositories/search_repository.dart';
import 'package:viva/features/search/domain/usecases/clear_search_history_usecase.dart';
import 'package:viva/features/search/domain/usecases/get_search_history_usecase.dart';
import 'package:viva/features/search/domain/usecases/remove_search_history_item_usecase.dart';
import 'package:viva/features/search/domain/usecases/save_search_query_usecase.dart';
import 'package:viva/features/search/domain/usecases/search_items_usecase.dart';
import 'package:viva/features/search/presentation/search_screen.dart';
import 'package:viva/features/search/presentation/viewmodels/search_viewmodel.dart';
import 'package:viva/features/search/presentation/widgets/category_tabs.dart';
import 'package:viva/features/search/presentation/widgets/custom_search_bar.dart';
import 'package:viva/features/search/presentation/widgets/filter_button.dart';
import 'package:viva/features/search/presentation/widgets/search_history_section.dart';
import 'package:viva/features/search/presentation/widgets/search_suggestion_tile.dart';
import 'package:viva/features/search/presentation/widgets/sort_dropdown.dart';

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
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    historyStore.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    historyStore.insert(0, trimmed);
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

const _sampleItems = <SearchResultEntity>[
  SearchResultEntity(
    id: 'firebase_artist_uid_001',
    title: 'Sajjan Raj Vaidya',
    subtitle: '1.2M followers • Indie Folk',
    category: SearchResultCategory.artist,
    tags: ['Verified Only', 'Trending', 'Acoustic'],
    popularity: 98,
    isVerified: true,
    genre: 'Indie Folk',
  ),
  SearchResultEntity(
    id: 'comm_indie_rock_001',
    title: 'Indie Rock Hub',
    subtitle: '14.8K members • Active discussion',
    category: SearchResultCategory.community,
    tags: ['Trending'],
    popularity: 85,
  ),
  SearchResultEntity(
    id: 'evt_kathmandu_001',
    title: 'Kathmandu Acoustic Night',
    subtitle: 'Dec 27 • Patan',
    category: SearchResultCategory.event,
    tags: ['Live Tonight', 'Acoustic'],
    popularity: 89,
    location: 'Patan',
  ),
];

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

Widget _buildTestableSearchScreen({
  required SearchViewModel viewModel,
  String initialCategory = 'All',
  Map<String, WidgetBuilder>? routes,
}) {
  return ChangeNotifierProvider<SearchViewModel>.value(
    value: viewModel,
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      routes: routes ?? const <String, WidgetBuilder>{},
      home: SearchScreen(initialCategory: initialCategory),
    ),
  );
}

void main() {
  group('SearchScreen widget integration', () {
    testWidgets('1-2. renders search bar, category tabs, and uses shared ViewModel without disposing it',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      expect(find.byType(CustomSearchBar), findsOneWidget);
      expect(find.byType(CategoryTabs), findsOneWidget);
      expect(find.byType(FilterButton), findsOneWidget);
      expect(find.byType(SortDropdown), findsOneWidget);
      expect(find.byType(SearchHistorySection), findsOneWidget);
      expect(vm.results.length, 3);

      // Unmount SearchScreen and verify shared ViewModel is NOT disposed.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(() => vm.onQueryChanged('test'), returnsNormally);

      vm.dispose();
    });

    testWidgets('3. synchronizes initialCategory on open', (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(
        _buildTestableSearchScreen(
          viewModel: vm,
          initialCategory: 'Artists',
        ),
      );
      await tester.pumpAndSettle();

      expect(vm.selectedCategory, SearchCategoryFilter.artists);
      expect(vm.results.map((e) => e.id).toList(), ['firebase_artist_uid_001']);
      expect(find.text('Sajjan Raj Vaidya'), findsOneWidget);
      expect(find.text('Indie Rock Hub'), findsNothing);

      vm.dispose();
    });

    testWidgets('4-5. search input updates ViewModel and submitting triggers immediate search + saves history',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();
      repo.recordedParams.clear();

      await tester.enterText(find.byType(TextField), 'Indie Rock');
      expect(vm.query, 'Indie Rock');
      expect(vm.hasPendingDebounce, isTrue);

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(vm.hasPendingDebounce, isFalse);
      expect(repo.recordedParams.length, 1);
      expect(repo.recordedParams.single.query, 'Indie Rock');
      expect(vm.results.map((e) => e.id).toList(), ['comm_indie_rock_001']);
      expect(vm.searchHistory.first, 'Indie Rock');

      vm.dispose();
    });

    testWidgets('6. category selection updates ViewModel and filtered results',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(CategoryTabs),
          matching: find.text('Events'),
        ),
      );
      await tester.pumpAndSettle();

      expect(vm.selectedCategory, SearchCategoryFilter.events);
      expect(vm.results.map((e) => e.id).toList(), ['evt_kathmandu_001']);
      expect(find.text('Kathmandu Acoustic Night'), findsOneWidget);

      vm.dispose();
    });

    testWidgets('7. filter selection and reset update ViewModel',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FilterButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Verified Only'));
      await tester.pumpAndSettle();

      expect(vm.selectedFilters, {'Verified Only'});
      expect(vm.results.map((e) => e.id).toList(), ['firebase_artist_uid_001']);

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(vm.selectedFilters, isEmpty);
      expect(vm.results.length, 3);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      vm.dispose();
    });

    testWidgets('8. sort selection updates ViewModel', (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(SortDropdown));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Alphabetical').last);
      await tester.pumpAndSettle();

      expect(vm.selectedSort, SearchSortOption.alphabetical);

      vm.dispose();
    });

    testWidgets('9. loading state renders LoadingWidget while search is pending',
        (tester) async {
      final completer = Completer<List<SearchResultEntity>>();
      final repo = _FakeSearchRepository()
        ..onSearchItems = (_) => completer.future;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pump();

      expect(vm.isLoading, isTrue);
      expect(find.byType(LoadingWidget), findsOneWidget);

      completer.complete(_sampleItems);
      await tester.pumpAndSettle();

      expect(vm.isSuccess, isTrue);
      expect(find.byType(SearchSuggestionTile), findsNWidgets(3));

      vm.dispose();
    });

    testWidgets('10-11. renders successful results and empty state',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      expect(find.byType(SearchSuggestionTile), findsNWidgets(3));
      expect(find.text('3 results'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Nonexistent Query');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(vm.isEmpty, isTrue);
      expect(
        find.text('No matching suggestions for the current search or filters.'),
        findsOneWidget,
      );

      vm.dispose();
    });

    testWidgets('12. error state displays message and Retry invokes another search',
        (tester) async {
      final repo = _FakeSearchRepository()
        ..searchError = const ServerFailure('Network error occurred');
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      expect(vm.hasError, isTrue);
      expect(find.text('Network error occurred'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      repo.searchError = null;
      repo.itemsPool = _sampleItems;

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(vm.isSuccess, isTrue);
      expect(find.byType(SearchSuggestionTile), findsNWidgets(3));

      vm.dispose();
    });

    testWidgets('13-15. renders history, applies item, removes item, and clears all',
        (tester) async {
      final repo = _FakeSearchRepository()
        ..itemsPool = _sampleItems
        ..historyStore.addAll(['Aurora', 'Indie Rock Hub']);
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      expect(find.text('Aurora'), findsOneWidget);
      expect(find.text('Indie Rock Hub'), findsWidgets);

      // Tap history item to apply query
      await tester.tap(find.text('Aurora'));
      await tester.pumpAndSettle();
      expect(vm.query, 'Aurora');

      // Remove individual history item via its close icon
      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(vm.searchHistory.contains('Aurora'), isFalse);

      // Clear all history
      await tester.tap(find.text('Clear All'));
      await tester.pumpAndSettle();
      expect(vm.searchHistory, isEmpty);
      expect(find.text('No recent searches'), findsOneWidget);

      vm.dispose();
    });

    testWidgets('16. tapping an artist navigates to AppRoutes.artistViewProfile with Firebase UID',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);
      Object? capturedArgs;
      String? capturedRoute;

      await tester.pumpWidget(
        _buildTestableSearchScreen(
          viewModel: vm,
          routes: {
            AppRoutes.artistViewProfile: (context) {
              capturedRoute = AppRoutes.artistViewProfile;
              capturedArgs = ModalRoute.of(context)?.settings.arguments;
              return const Scaffold(body: Text('Artist Profile Stub'));
            },
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sajjan Raj Vaidya'));
      await tester.pumpAndSettle();

      expect(capturedRoute, AppRoutes.artistViewProfile);
      expect(capturedArgs, 'firebase_artist_uid_001');
      expect(find.text('Artist Profile Stub'), findsOneWidget);

      vm.dispose();
    });

    testWidgets('17. tapping community shows SnackBar without navigating',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);

      await tester.pumpWidget(_buildTestableSearchScreen(viewModel: vm));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Indie Rock Hub'));
      await tester.pump();
      expect(
        find.text('Selected "Indie Rock Hub" (Communities)'),
        findsOneWidget,
      );
      expect(find.byType(SearchScreen), findsOneWidget);

      vm.dispose();
    });

    testWidgets('18. tapping an event navigates to AppRoutes.eventDetail with eventId',
        (tester) async {
      final repo = _FakeSearchRepository()..itemsPool = _sampleItems;
      final vm = _createViewModel(repo);
      Object? capturedArgs;
      String? capturedRoute;

      await tester.pumpWidget(
        _buildTestableSearchScreen(
          viewModel: vm,
          routes: {
            AppRoutes.eventDetail: (context) {
              capturedRoute = AppRoutes.eventDetail;
              capturedArgs = ModalRoute.of(context)?.settings.arguments;
              return const Scaffold(body: Text('Event Detail Stub'));
            },
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kathmandu Acoustic Night'));
      await tester.pumpAndSettle();

      expect(capturedRoute, AppRoutes.eventDetail);
      expect(capturedArgs, 'evt_kathmandu_001');
      expect(find.text('Event Detail Stub'), findsOneWidget);

      vm.dispose();
    });
  });
}
