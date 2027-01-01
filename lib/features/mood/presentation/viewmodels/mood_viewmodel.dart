import 'package:flutter/foundation.dart';

import '../../../../core/errors/error_message_mapper.dart';
import '../../data/models/mood_model.dart';
import '../../data/repositories/mood_repository.dart';

/// Asynchronous state for [MoodViewModel].
enum MoodStatus { initial, loading, success, empty, error }

/// ViewModel managing Firestore-backed mood recommendations state via [ChangeNotifier].
class MoodViewModel extends ChangeNotifier {
  final MoodRepository repository;

  MoodViewModel({MoodRepository? repository})
    : repository = repository ?? MoodRepository();

  MoodStatus _status = MoodStatus.initial;
  List<Mood> _moods = const [];
  String? _errorMessage;
  int _requestEpoch = 0;
  bool _isDisposed = false;

  MoodStatus get status => _status;
  List<Mood> get moods => List.unmodifiable(_moods);
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == MoodStatus.loading;
  bool get isSuccess => _status == MoodStatus.success;
  bool get isEmpty => _status == MoodStatus.empty;
  bool get hasError => _status == MoodStatus.error;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Loads moods from Firestore via [repository].
  Future<List<Mood>> loadMoods() async {
    if (_isDisposed) return const [];

    final capturedEpoch = ++_requestEpoch;
    _status = MoodStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetchedMoods = await repository.getMoodsFromFirestore();
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return const [];
      }

      _moods = fetchedMoods;
      _status = _moods.isEmpty ? MoodStatus.empty : MoodStatus.success;
      notifyListeners();
      return _moods;
    } catch (e) {
      if (_isDisposed || capturedEpoch != _requestEpoch) {
        return const [];
      }

      _status = MoodStatus.error;
      _errorMessage = ErrorMessageMapper.map(
        e,
        fallbackMessage: 'Unable to load moods right now.',
      );
      notifyListeners();
      return const [];
    }
  }

  /// Refreshes moods from Firestore.
  Future<List<Mood>> refreshMoods() => loadMoods();
}
