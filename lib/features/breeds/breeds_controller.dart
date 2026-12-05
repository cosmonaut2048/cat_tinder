import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../data/models/breed.dart';
import '../../data/repositories/cat_repository.dart';

class BreedsState {
  const BreedsState({
    this.breeds = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<Breed> breeds;
  final bool isLoading;
  final String? errorMessage;

  bool get hasData => breeds.isNotEmpty;

  BreedsState copyWith({
    List<Breed>? breeds,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BreedsState(
      breeds: breeds ?? this.breeds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class BreedsController extends ChangeNotifier {
  BreedsController(this._repository);

  final CatRepository _repository;

  BreedsState _state = const BreedsState();

  bool _hasLoadedSuccessfully = false;
  bool _isDisposed = false;

  BreedsState get state => _state;

  Future<void> loadIfNeeded() async {
    if (_state.isLoading || _hasLoadedSuccessfully) {
      return;
    }

    await _load();
  }

  Future<void> retry() async {
    if (_state.isLoading) {
      return;
    }

    await _load();
  }

  Future<void> _load() async {
    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    try {
      final breeds = await _repository.fetchBreeds();

      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        breeds: breeds,
        isLoading: false,
        clearError: true,
      );

      _hasLoadedSuccessfully = true;
    } on AppException catch (error) {
      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(isLoading: false, errorMessage: error.message);
    } catch (_) {
      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Не удалось загрузить список пород',
      );
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
