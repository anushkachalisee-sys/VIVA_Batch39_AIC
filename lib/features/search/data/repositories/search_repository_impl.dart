import '../../../../core/errors/error_message_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/search_query_params.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/repositories/search_repository.dart';
import '../datasources/search_remote_datasource.dart';

/// Data-layer implementation of [SearchRepository] backed by Cloud Firestore.
class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDataSource remoteDataSource;

  SearchRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<SearchResultEntity>> searchItems(SearchQueryParams params) async {
    return _guard(() async {
      final models = await remoteDataSource.searchItems(params);
      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<List<String>> getSearchHistory() {
    return _guard(() => remoteDataSource.getSearchHistory());
  }

  @override
  Future<void> saveSearchQuery(String query) {
    return _guard(() => remoteDataSource.saveSearchQuery(query));
  }

  @override
  Future<void> removeSearchHistoryItem(String query) {
    return _guard(() => remoteDataSource.removeSearchHistoryItem(query));
  }

  @override
  Future<void> clearSearchHistory() {
    return _guard(() => remoteDataSource.clearSearchHistory());
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure(ErrorMessageMapper.map(e));
    }
  }
}
