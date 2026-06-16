import 'package:fitmate360/core/errors/result.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/home_entities.dart';
import '../../domain/repositories/home_repository.dart';
import '../../../../core/errors/app_exception.dart';

enum HomeState { initial, loading, loaded, error }

class HomeProvider extends ChangeNotifier {
  final HomeRepository _repository;

  HomeProvider(this._repository);

  HomeState _state = HomeState.initial;
  String? _errorMessage;

  HomeDataEntity? _homeData;

  HomeState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == HomeState.loading;
  bool get hasError => _state == HomeState.error;
  bool get isLoaded => _state == HomeState.loaded;

  HomeDataEntity? get homeData => _homeData;

  Future<void> fetchHomeData([String? date]) async {
    _state = HomeState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getHomeData(date);

    if (result is Success<HomeDataEntity>) {
      _homeData = result.data;
      _state = HomeState.loaded;
    } else if (result is Failure<HomeDataEntity>) {
      _errorMessage = (result.exception as AppException).message;
      _state = HomeState.error;
    }

    notifyListeners();
  }
}
