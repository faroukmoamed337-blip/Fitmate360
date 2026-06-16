import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../domain/repositories/workout_dashboard_repository.dart';

enum WorkoutDashboardState { initial, loading, loaded, error }

class WorkoutDashboardProvider extends ChangeNotifier {
  final WorkoutDashboardRepository _repository;

  WorkoutDashboardProvider(this._repository);

  // ── State ──────────────────────────────────────────────────────────────────
  WorkoutDashboardState _state = WorkoutDashboardState.initial;
  String? _errorMessage;

  // ── Data ───────────────────────────────────────────────────────────────────
  WorkoutsDataEntity? _workoutsData;
  String? _selectedDate; // Maintain the current selected date

  // ── Getters ────────────────────────────────────────────────────────────────
  WorkoutDashboardState get state => _state;
  bool get isLoading => _state == WorkoutDashboardState.loading;
  bool get isLoaded => _state == WorkoutDashboardState.loaded;
  bool get hasError => _state == WorkoutDashboardState.error;
  String? get errorMessage => _errorMessage;

  WorkoutsDataEntity? get workoutsData => _workoutsData;

  // ── Load Dashboard ─────────────────────────────────────────────────────────

  Future<void> loadWorkoutDashboard([String? date]) async {
    if (_state == WorkoutDashboardState.loading) return;

    if (date != null) {
      _selectedDate = date;
    }

    _state = WorkoutDashboardState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getWorkoutsDashboard(_selectedDate);

    if (result is Success<WorkoutsDataEntity>) {
      _workoutsData = result.data;
      _state = WorkoutDashboardState.loaded;
    } else if (result is Failure<WorkoutsDataEntity>) {
      _errorMessage = (result.exception as AppException).message;
      _state = WorkoutDashboardState.error;
    }

    notifyListeners();
  }

  // ── Refresh ────────────────────────────────────────────────────────────────

  Future<void> refreshDashboard() => loadWorkoutDashboard(_selectedDate);
}
