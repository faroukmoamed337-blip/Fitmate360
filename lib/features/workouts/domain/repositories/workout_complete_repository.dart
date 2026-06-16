import '../../../../core/errors/result.dart';
import '../entities/workout_session_entities.dart';

abstract interface class WorkoutCompleteRepository {
  /// Finalize the workout session.
  /// POST workouts/complete.php
  /// Required: user_workout_id
  /// Optional: user_program_day_id, finish_mode, total_duration_spent_sec,
  ///           difficulty_feedback, user_rating, notes
  Future<Result<void>> completeWorkout({
    required int userWorkoutId,
    int? userProgramDayId,
    String? finishMode,
    int? totalDurationSpentSec,
    String? difficultyFeedback,
    int? userRating,
    String? notes,
  });

  /// Fetch the final summary for the workout session.
  /// POST workouts/summary.php  {user_workout_id}
  Future<Result<WorkoutCompleteSummaryEntity>> getWorkoutSummary(
      int userWorkoutId);
}
