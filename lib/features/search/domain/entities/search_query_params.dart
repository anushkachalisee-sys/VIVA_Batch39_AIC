/// Category tabs supported by unified search.
enum SearchCategoryFilter {
  all('All'),
  artists('Artists'),
  communities('Communities'),
  events('Events');

  final String label;
  const SearchCategoryFilter(this.label);

  static SearchCategoryFilter fromLabel(String label) {
    final normalized = label.trim().toLowerCase();
    for (final value in SearchCategoryFilter.values) {
      if (value.label.toLowerCase() == normalized) {
        return value;
      }
    }
    return SearchCategoryFilter.all;
  }
}

/// Sorting options supported by unified search.
enum SearchSortOption {
  relevance('Relevance'),
  popularity('Popularity'),
  newestFirst('Newest First'),
  oldestFirst('Oldest First'),
  alphabetical('Alphabetical');

  final String label;
  const SearchSortOption(this.label);

  static SearchSortOption fromLabel(String label) {
    final normalized = label.trim().toLowerCase();
    for (final value in SearchSortOption.values) {
      if (value.label.toLowerCase() == normalized) {
        return value;
      }
    }
    return SearchSortOption.relevance;
  }
}

/// Pure domain value object encapsulating search query, category tab,
/// active filter tags, and sorting selection.
class SearchQueryParams {
  final String query;
  final SearchCategoryFilter category;
  final Set<String> filters;
  final SearchSortOption sortBy;

  const SearchQueryParams({
    this.query = '',
    this.category = SearchCategoryFilter.all,
    this.filters = const <String>{},
    this.sortBy = SearchSortOption.relevance,
  });

  String get normalizedQuery => query.trim().toLowerCase();

  bool get hasActiveFilters => filters.isNotEmpty;

  SearchQueryParams copyWith({
    String? query,
    SearchCategoryFilter? category,
    Set<String>? filters,
    SearchSortOption? sortBy,
  }) {
    return SearchQueryParams(
      query: query ?? this.query,
      category: category ?? this.category,
      filters: filters ?? this.filters,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchQueryParams &&
        other.query == query &&
        other.category == category &&
        _setEquals(other.filters, filters) &&
        other.sortBy == sortBy;
  }

  @override
  int get hashCode => Object.hash(
        query,
        category,
        Object.hashAllUnordered(filters),
        sortBy,
      );

  static bool _setEquals(Set<String> a, Set<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    return a.containsAll(b);
  }
}
