import '../entities/search_query_params.dart';
import '../entities/search_result_entity.dart';
import '../repositories/search_repository.dart';

/// Use case for searching artists, communities, and events with category,
/// filter, and sort criteria.
class SearchItemsUseCase {
  final SearchRepository _repository;

  const SearchItemsUseCase(this._repository);

  Future<List<SearchResultEntity>> execute(SearchQueryParams params) {
    return _repository.searchItems(params);
  }
}
