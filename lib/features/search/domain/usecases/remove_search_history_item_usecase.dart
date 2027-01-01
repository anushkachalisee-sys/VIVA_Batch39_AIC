import '../repositories/search_repository.dart';

/// Use case for removing a single entry from recent search history.
class RemoveSearchHistoryItemUseCase {
  final SearchRepository _repository;

  const RemoveSearchHistoryItemUseCase(this._repository);

  Future<void> execute(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return Future.value();
    }
    return _repository.removeSearchHistoryItem(trimmed);
  }
}
