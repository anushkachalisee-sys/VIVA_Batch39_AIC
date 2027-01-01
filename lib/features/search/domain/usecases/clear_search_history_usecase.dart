import '../repositories/search_repository.dart';

/// Use case for clearing all entries from recent search history.
class ClearSearchHistoryUseCase {
  final SearchRepository _repository;

  const ClearSearchHistoryUseCase(this._repository);

  Future<void> execute() {
    return _repository.clearSearchHistory();
  }
}
