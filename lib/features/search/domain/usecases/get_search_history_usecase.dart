import '../repositories/search_repository.dart';

/// Use case for retrieving the user's recent search history.
class GetSearchHistoryUseCase {
  final SearchRepository _repository;

  const GetSearchHistoryUseCase(this._repository);

  Future<List<String>> execute() {
    return _repository.getSearchHistory();
  }
}
