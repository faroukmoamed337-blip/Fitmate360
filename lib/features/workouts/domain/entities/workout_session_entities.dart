import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Action (primary_action / each entry in actions{})
// Shape: { code, value, label, api, method, payload: { ... } }
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutActionEntity extends Equatable {
  final String code;
  final String? value;
  final String? label;
  final String? api;
  final String? method;
  // The exact payload the backend wants us to send — never constructed manually.
  final Map<String, dynamic> payload;

  const WorkoutActionEntity({
    required this.code,
    this.value,
    this.label,
    this.api,
    this.method,
    required this.payload,
  });

  @override
  List<Object?> get props => [code, payload];
}

// ─────────────────────────────────────────────────────────────────────────────
// Actions block returned by play.php
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutActionsEntity extends Equatable {
  final WorkoutActionEntity? skip;
  final WorkoutActionEntity? swapExercise;
  final WorkoutActionEntity? finishPartial;
  final WorkoutActionEntity? nextExercise;
  final WorkoutActionEntity? previousExercise;
  final WorkoutActionEntity? modifyExercise;
  final WorkoutActionEntity? reportInjury;

  const WorkoutActionsEntity({
    this.skip,
    this.swapExercise,
    this.finishPartial,
    this.nextExercise,
    this.previousExercise,
    this.modifyExercise,
    this.reportInjury,
  });

  @override
  List<Object?> get props => [
        skip,
        swapExercise,
        finishPartial,
        nextExercise,
        previousExercise,
      ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Progress block returned by play.php
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutProgressEntity extends Equatable {
  final int completedExercises;
  final int skippedExercises;
  final int swappedExercises;
  final int totalExercises;
  final double percentage;

  const WorkoutProgressEntity({
    required this.completedExercises,
    required this.skippedExercises,
    required this.swappedExercises,
    required this.totalExercises,
    required this.percentage,
  });

  @override
  List<Object?> get props => [completedExercises, totalExercises, percentage];
}

// ─────────────────────────────────────────────────────────────────────────────
// Current / next / previous exercise shape from play.php
// ─────────────────────────────────────────────────────────────────────────────

class SessionExerciseEntity extends Equatable {
  // IDs
  final int exerciseId;              // exercise_id  (catalog ID)
  final int userWorkoutExerciseId;   // user_workout_exercise_id
  final int exerciseOrder;           // exercise_order (1-based sort)

  // Display
  final String title;
  final String? description;
  final String? instructions;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String? imageUrl;

  // Tracking
  final String trackingTypeCode;     // "reps" | "time"
  final int plannedSets;
  final int? plannedReps;
  final int? plannedDurationSec;
  final int plannedRestSec;

  // Progress (at time of play.php call)
  final int setsCompleted;
  final int currentSet;
  final String? setLabel;
  final String? status;              // NOT_STARTED | IN_PROGRESS | COMPLETED | SKIPPED

  // Derived helpers
  bool get isTimerBased => trackingTypeCode == 'time';

  const SessionExerciseEntity({
    required this.exerciseId,
    required this.userWorkoutExerciseId,
    required this.exerciseOrder,
    required this.title,
    this.description,
    this.instructions,
    this.videoUrl,
    this.thumbnailUrl,
    this.imageUrl,
    required this.trackingTypeCode,
    required this.plannedSets,
    this.plannedReps,
    this.plannedDurationSec,
    required this.plannedRestSec,
    required this.setsCompleted,
    required this.currentSet,
    this.setLabel,
    this.status,
  });

  @override
  List<Object?> get props => [exerciseId, userWorkoutExerciseId, exerciseOrder];
}

// ─────────────────────────────────────────────────────────────────────────────
// Alternative exercise (for swap)
// ─────────────────────────────────────────────────────────────────────────────

class AlternativeExerciseEntity extends Equatable {
  final int exerciseId;
  final String title;
  final String? description;
  final String? trackingTypeCode;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String? imageUrl;

  const AlternativeExerciseEntity({
    required this.exerciseId,
    required this.title,
    this.description,
    this.trackingTypeCode,
    this.videoUrl,
    this.thumbnailUrl,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [exerciseId, title];
}

// ─────────────────────────────────────────────────────────────────────────────
// Full play.php session (top-level entity the provider stores)
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutPlaySessionEntity extends Equatable {
  // ── Session-level IDs ──────────────────────────────────────────────────────
  final int userWorkoutId;
  final int userProgramDayId;
  final int programId;
  final String programTitle;

  // ── Workout meta ───────────────────────────────────────────────────────────
  final String workoutTitle;
  final String? workoutDescription;
  final int totalExercises;

  // ── Progress ───────────────────────────────────────────────────────────────
  final WorkoutProgressEntity progress;

  // ── Exercises ──────────────────────────────────────────────────────────────
  final SessionExerciseEntity currentExercise;
  final SessionExerciseEntity? previousExercise;
  final SessionExerciseEntity? nextExercise;
  final List<SessionExerciseEntity> exercises;          // full ordered list
  final List<AlternativeExerciseEntity> alternatives;

  // ── Server-driven actions ──────────────────────────────────────────────────
  // primary_action: what the "Mark Complete" button does
  final WorkoutActionEntity primaryAction;
  // actions: all other possible actions (skip, swap, next, previous, finish_partial, …)
  final WorkoutActionsEntity actions;

  // ── Finish signals ─────────────────────────────────────────────────────────
  // Set to true on the LAST exercise — signals we must call complete.php next.
  final bool isWorkoutReadyToFinish;
  // next_api / next_payload returned at session level (used to drive complete.php call)
  final String? nextApi;
  final Map<String, dynamic>? nextPayload;

  const WorkoutPlaySessionEntity({
    required this.userWorkoutId,
    required this.userProgramDayId,
    required this.programId,
    required this.programTitle,
    required this.workoutTitle,
    this.workoutDescription,
    required this.totalExercises,
    required this.progress,
    required this.currentExercise,
    this.previousExercise,
    this.nextExercise,
    required this.exercises,
    required this.alternatives,
    required this.primaryAction,
    required this.actions,
    required this.isWorkoutReadyToFinish,
    this.nextApi,
    this.nextPayload,
  });

  @override
  List<Object?> get props => [userWorkoutId, userProgramDayId, currentExercise];

  WorkoutPlaySessionEntity copyWith({
    WorkoutProgressEntity? progress,
    SessionExerciseEntity? currentExercise,
    SessionExerciseEntity? previousExercise,
    SessionExerciseEntity? nextExercise,
    List<SessionExerciseEntity>? exercises,
    List<AlternativeExerciseEntity>? alternatives,
    WorkoutActionEntity? primaryAction,
    WorkoutActionsEntity? actions,
    bool? isWorkoutReadyToFinish,
    String? nextApi,
    Map<String, dynamic>? nextPayload,
  }) {
    return WorkoutPlaySessionEntity(
      userWorkoutId: userWorkoutId,
      userProgramDayId: userProgramDayId,
      programId: programId,
      programTitle: programTitle,
      workoutTitle: workoutTitle,
      workoutDescription: workoutDescription,
      totalExercises: totalExercises,
      progress: progress ?? this.progress,
      currentExercise: currentExercise ?? this.currentExercise,
      previousExercise: previousExercise ?? this.previousExercise,
      nextExercise: nextExercise ?? this.nextExercise,
      exercises: exercises ?? this.exercises,
      alternatives: alternatives ?? this.alternatives,
      primaryAction: primaryAction ?? this.primaryAction,
      actions: actions ?? this.actions,
      isWorkoutReadyToFinish:
          isWorkoutReadyToFinish ?? this.isWorkoutReadyToFinish,
      nextApi: nextApi ?? this.nextApi,
      nextPayload: nextPayload ?? this.nextPayload,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Start.php response (thin — only carries next_api / next_payload)
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutStartEntity extends Equatable {
  final int userWorkoutId;
  final int userProgramDayId;
  final String nextApi;
  final Map<String, dynamic> nextPayload;

  const WorkoutStartEntity({
    required this.userWorkoutId,
    required this.userProgramDayId,
    required this.nextApi,
    required this.nextPayload,
  });

  @override
  List<Object?> get props => [userWorkoutId, userProgramDayId];
}

// ─────────────────────────────────────────────────────────────────────────────
// Transitional state (complete-exercise.php, skip-exercise.php, swap-exercise.php)
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutTransitionalEntity extends Equatable {
  final bool isWorkoutReadyToFinish;
  final String? nextApi;
  final Map<String, dynamic>? nextPayload;
  final WorkoutProgressEntity progress;
  final WorkoutActionsEntity actions;

  const WorkoutTransitionalEntity({
    required this.isWorkoutReadyToFinish,
    this.nextApi,
    this.nextPayload,
    required this.progress,
    required this.actions,
  });

  @override
  List<Object?> get props => [isWorkoutReadyToFinish, nextApi, nextPayload];
}

// ─────────────────────────────────────────────────────────────────────────────
// Completion (complete.php response)
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutCompletionEntity extends Equatable {
  final int userWorkoutId;
  final int userProgramDayId;
  final String status;           // COMPLETED | PARTIAL
  final int durationSec;
  final int caloriesBurned;
  final int pointsEarned;
  final int completedExercises;
  final int totalExercises;
  final int? nextProgramDayId;   // next_program_day.id — used to start the next day

  const WorkoutCompletionEntity({
    required this.userWorkoutId,
    required this.userProgramDayId,
    required this.status,
    required this.durationSec,
    required this.caloriesBurned,
    required this.pointsEarned,
    required this.completedExercises,
    required this.totalExercises,
    this.nextProgramDayId,
  });

  @override
  List<Object?> get props => [userWorkoutId, status];
}

// ─────────────────────────────────────────────────────────────────────────────
// Legacy aliases kept so existing UI widgets that reference the old type names
// still compile without requiring screen changes.
// ─────────────────────────────────────────────────────────────────────────────

/// @deprecated Use [WorkoutPlaySessionEntity] instead.
typedef WorkoutSessionEntity = WorkoutPlaySessionEntity;

/// @deprecated Use [WorkoutCompletionEntity] instead.
class WorkoutCompleteSummaryEntity extends Equatable {
  final int totalDurationMinutes;
  final int totalCalories;
  final int pointsEarned;
  final List<CompletedExerciseSummary> completedExercises;
  final String? nextApi;
  final Map<String, dynamic>? nextPayload;
  final String? nextAction;

  const WorkoutCompleteSummaryEntity({
    required this.totalDurationMinutes,
    required this.totalCalories,
    required this.pointsEarned,
    required this.completedExercises,
    this.nextApi,
    this.nextPayload,
    this.nextAction,
  });

  @override
  List<Object?> get props => [totalDurationMinutes, totalCalories, pointsEarned];
}

class CompletedExerciseSummary extends Equatable {
  final int id;
  final String name;
  final int reps;
  final String? imageUrl;

  const CompletedExerciseSummary({
    required this.id,
    required this.name,
    required this.reps,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, name];
}
