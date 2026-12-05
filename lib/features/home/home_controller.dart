import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../data/models/cat_image.dart';
import '../../data/repositories/cat_repository.dart';

class HomeState {
  const HomeState({
    this.currentCat,
    this.likesCount = 0,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
  });

  final CatImage? currentCat;
  final int likesCount;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;

  HomeState copyWith({
    CatImage? currentCat,
    int? likesCount,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      currentCat: currentCat ?? this.currentCat,
      likesCount: likesCount ?? this.likesCount,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class HomeController extends ChangeNotifier {
  HomeController(this._repository);

  final CatRepository _repository;

  HomeState _state = const HomeState();
  bool _isDisposed = false;

  HomeState get state => _state;

  Future<void> loadInitialCat() async {
    if (_state.isLoading || _state.currentCat != null) {
      return;
    }

    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    try {
      final cat = await _repository.fetchRandomCat();

      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        currentCat: cat,
        isLoading: false,
        clearError: true,
      );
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
        errorMessage: 'Не удалось загрузить кота',
      );
    }

    notifyListeners();
  }

  Future<void> handleDecision({required bool liked}) async {
    if (_state.currentCat == null ||
        _state.isLoading ||
        _state.isActionInProgress) {
      return;
    }

    _state = _state.copyWith(isActionInProgress: true, clearError: true);
    notifyListeners();

    try {
      final nextCat = await _repository.fetchRandomCat();

      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        currentCat: nextCat,
        likesCount: liked ? _state.likesCount + 1 : _state.likesCount,
        isActionInProgress: false,
        clearError: true,
      );
    } on AppException catch (error) {
      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        isActionInProgress: false,
        errorMessage: error.message,
      );
    } catch (_) {
      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Не удалось загрузить следующего кота',
      );
    }

    notifyListeners();
  }

  Future<void> retry() async {
    if (_state.currentCat == null) {
      await loadInitialCat();
      return;
    }

    _state = _state.copyWith(isActionInProgress: true, clearError: true);
    notifyListeners();

    try {
      final cat = await _repository.fetchRandomCat();

      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        currentCat: cat,
        isActionInProgress: false,
        clearError: true,
      );
    } on AppException catch (error) {
      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        isActionInProgress: false,
        errorMessage: error.message,
      );
    } catch (_) {
      if (_isDisposed) {
        return;
      }

      _state = _state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Не удалось повторить запрос',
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
