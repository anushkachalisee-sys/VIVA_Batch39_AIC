import '../entities/search_query_params.dart';
import '../entities/search_result_entity.dart';

/// Domain repository contract for US25 Search & Filters.
abstract class SearchRepository {
  /// Searches across artists, communities, and events matching [params].
  Future<List<SearchResultEntity>> searchItems(SearchQueryParams params);

  /// Retrieves the user's recent search queries ordered most-recent first.
  Future<List<String>> getSearchHistory();

  /// Persists [query] in the user's recent search history.
  Future<void> saveSearchQuery(String query);

  /// Removes a single [query] entry from the user's recent search history.
  Future<void> removeSearchHistoryItem(String query);

  /// Clears all entries from the user's recent search history.
  Future<void> clearSearchHistory();
}
