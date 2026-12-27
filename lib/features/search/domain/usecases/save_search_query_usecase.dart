import '../repositories/search_repository.dart';

/// Use case for persisting a search query into recent search history.
class SaveSearchQueryUseCase {
  final SearchRepository _repository;

  const SaveSearchQueryUseCase(this._repository);

  Future<void> execute(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return Future.value();
    }
    return _repository.saveSearchQuery(trimmed);
  }
}
