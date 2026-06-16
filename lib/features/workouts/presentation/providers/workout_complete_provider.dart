import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/workout_session_entities.dart';
import '../../domain/repositories/workout_complete_repository.dart';

enum WorkoutCompleteState {
  initial,
  loading,
  loaded,
  error,
}

class WorkoutCompleteProvider extends ChangeNotifier {
  final WorkoutCompleteRepository _repository;

  WorkoutCompleteProvider(this._repository);

  WorkoutCompleteState _state = WorkoutCompleteState.initial;
  String? _errorMessage;
  WorkoutCompleteSummaryEntity? _summary;

  WorkoutCompleteState get state => _state;
  bool get isLoading => _state == WorkoutCompleteState.loading;
  bool get isLoaded => _state == WorkoutCompleteState.loaded;
  bool get hasError => _state == WorkoutCompleteState.error;
  String? get errorMessage => _errorMessage;
  WorkoutCompleteSummaryEntity? get summary => _summary;

  /// Finalize the workout and load the summary.
  /// All optional feedback fields (difficultyFeedback, userRating, notes,
  /// finishMode, totalDurationSpentSec) are part of the same complete.php call.
  /// user_program_day_id is a separate identifier — never aliased to userWorkoutId.
  Future<void> completeWorkout({
    required int userWorkoutId,
    int? userProgramDayId,
    String? finishMode,
    int? totalDurationSpentSec,
    String? difficultyFeedback,
    int? userRating,
    String? notes,
  }) async {
    _state = WorkoutCompleteState.loading;
    _errorMessage = null;
    notifyListeners();

    // POST workouts/complete.php with all available fields
    final completeResult = await _repository.completeWorkout(
      userWorkoutId: userWorkoutId,
      userProgramDayId: userProgramDayId,
      finishMode: finishMode,
      totalDurationSpentSec: totalDurationSpentSec,
      difficultyFeedback: difficultyFeedback,
      userRating: userRating,
      notes: notes,
    );

    if (completeResult.isFailure) {
      _state = WorkoutCompleteState.error;
      final err = completeResult.exceptionOrNull;
      if (err is AppException) {
        if (err.isExercisesStillOpen) {
          _errorMessage = 'Please complete all exercises before finishing.';
        } else {
          _errorMessage = err.message;
        }
      } else {
        _errorMessage = 'Failed to complete workout.';
      }
      notifyListeners();
      return;
    }

    // POST workouts/summary.php
    await loadSummary(userWorkoutId);
  }

  /// Load just the summary (useful when restoring a completed session).
  Future<void> loadSummary(int userWorkoutId) async {
    debugPrint('🔄 WorkoutCompleteProvider.loadSummary() called for userWorkoutId=$userWorkoutId');
    _state = WorkoutCompleteState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getWorkoutSummary(userWorkoutId);
    debugPrint('📥 WorkoutCompleteProvider.loadSummary() got result: $result');
    
    result.when(
      success: (summaryData) {
        // debugPrint('✅ WorkoutCompleteProvider.loadSummary() SUCCESS. summaryData=${summaryData.status}');
        _summary = summaryData;
        _state = WorkoutCompleteState.loaded;
      },
      failure: (e) {
        debugPrint('❌ WorkoutCompleteProvider.loadSummary() FAILURE: $e');
        _state = WorkoutCompleteState.error;
        _errorMessage =
            e is AppException ? e.message : 'Failed to load workout summary.';
      },
    );

    notifyListeners();
  }

  void reset() {
    _state = WorkoutCompleteState.initial;
    _errorMessage = null;
    _summary = null;
    notifyListeners();
  }
}
