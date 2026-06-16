import 'package:flutter/material.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/workout_history_entity.dart';
import '../../domain/repositories/workout_dashboard_repository.dart';

class WorkoutHistoryProvider extends ChangeNotifier {
  final WorkoutDashboardRepository _repository;

  WorkoutHistoryProvider({required WorkoutDashboardRepository repository})
      : _repository = repository;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  
  List<WorkoutHistoryItemEntity> _items = [];
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  List<WorkoutHistoryItemEntity> get items => _items;
  bool get hasMore => _hasMore;
  bool get isEmpty => _items.isEmpty && !_isLoading && _errorMessage == null;

  Future<void> fetchHistory({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _items.clear();
      _hasMore = true;
      _errorMessage = null;
    }

    if (!_hasMore || _isLoading || _isLoadingMore) return;

    if (_currentPage == 1) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    notifyListeners();

    debugPrint('➡️ Workout History Request (page: $_currentPage)');
    final result = await _repository.getWorkoutHistory(page: _currentPage, limit: 15);

    if (result is Success<WorkoutHistoryEntity>) {
      debugPrint('⬅️ Workout History Response: SUCCESS');
      final data = result.data;
      
      if (_currentPage == 1) {
        _items = data.items;
      } else {
        _items.addAll(data.items);
      }
      
      _totalPages = data.totalPages;
      _hasMore = _currentPage < _totalPages && data.items.isNotEmpty;
      _currentPage++;
      
      _errorMessage = null;
    } else if (result is Failure<WorkoutHistoryEntity>) {
      debugPrint('⬅️ Workout History Error: ${result.exception}');
      if (_currentPage == 1) {
        _errorMessage = _errorMsg(result.exception);
      } else {
        // Just print error if it fails on load more, maybe show a toast in UI
      }
    }

    _isLoading = false;
    _isLoadingMore = false;
    notifyListeners();
  }

  String _errorMsg(Exception e) {
    if (e is AppException) return e.message;
    return 'Failed to load workout history';
  }
}
