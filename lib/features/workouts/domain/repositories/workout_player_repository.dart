import '../../../../core/errors/result.dart';
import '../entities/workout_session_entities.dart';

/// Sprint-1 Workout Player Repository
///
/// The exact flow documented in logic/how it works.txt:
///
///  1. startWorkout(user_program_day_id)      → WorkoutStartEntity
///  2. playWorkout(next_payload)              → WorkoutPlaySessionEntity
///  3. completeExercise(primary_action.payload) → WorkoutPlaySessionEntity
///     ↳ repeat 2–3 until is_workout_ready_to_finish == true
///  4. finishWorkout(next_payload)            → WorkoutCompletionEntity
///
/// All payloads come DIRECTLY from the backend — no IDs are ever generated
/// or guessed on the client side.

abstract interface class WorkoutPlayerRepository {
  // ── 1. Start ───────────────────────────────────────────────────────────────
  /// POST /workouts/start.php
  /// Payload: { user_program_day_id }
  /// Returns WorkoutStartEntity carrying next_api + next_payload for play.php.
  Future<Result<WorkoutStartEntity>> startWorkout({
    int? userProgramDayId,
    int? workoutId,
  });

  // ── 2. Play ────────────────────────────────────────────────────────────────
  /// POST to dynamic api (e.g. /api/v1/workouts/play.php)
  /// Payload: exactly the Map returned by start.php next_payload
  ///          OR actions.next_exercise.payload / actions.previous_exercise.payload
  /// Returns WorkoutPlaySessionEntity with current_exercise + actions + primary_action.
  Future<Result<WorkoutPlaySessionEntity>> playWorkout({
    required String api,
    required Map<String, dynamic> payload,
  });

  // ── 3. Complete Exercise ───────────────────────────────────────────────────
  /// POST to dynamic api (e.g. /api/v1/workouts/complete-exercise.php)
  /// Payload: exactly primary_action.payload returned by play.php.
  ///          Client may append sets_completed + actual_reps | actual_duration_sec.
  /// Returns WorkoutTransitionalEntity (next exercise state) or signals ready-to-finish.
  Future<Result<WorkoutTransitionalEntity>> completeExercise({
    required String api,
    required Map<String, dynamic> primaryActionPayload,
    int? setsCompleted,
    int? actualReps,
    int? actualDurationSec,
  });

  // ── 4. Finish (complete.php) ───────────────────────────────────────────────
  /// POST to dynamic api (e.g. /api/v1/workouts/complete.php)
  /// Payload: next_payload returned when is_workout_ready_to_finish == true
  ///          OR actions.finish_partial.payload for early exit.
  /// Returns WorkoutCompletionEntity with summary + next_program_day.id.
  Future<Result<WorkoutCompletionEntity>> finishWorkout({
    required String api,
    required Map<String, dynamic> payload,
  });

  // ── Skip ───────────────────────────────────────────────────────────────────
  /// POST to dynamic api
  /// Payload: exactly actions.skip.payload from play.php response.
  Future<Result<WorkoutTransitionalEntity>> skipExercise({
    required String api,
    required Map<String, dynamic> skipPayload,
    String? skipReason,
  });

  // ── Swap ───────────────────────────────────────────────────────────────────
  /// POST to dynamic api
  /// Payload: actions.swap_exercise.payload + alternative_exercise_id.
  Future<Result<WorkoutTransitionalEntity>> swapExercise({
    required String api,
    required Map<String, dynamic> swapPayload,
    required int alternativeExerciseId,
  });

  // ── Skip Day ───────────────────────────────────────────────────────────────
  /// POST /workouts/skip-day.php
  Future<Result<void>> skipDay({
    required int userProgramDayId,
    required String skipReason,
    String? notes,
  });
}
