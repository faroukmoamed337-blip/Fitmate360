import 'package:flutter/material.dart';

import '../../domain/entities/workout_session_entities.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

Map<String, dynamic>? _asMap(dynamic v) =>
    v is Map<String, dynamic> ? v : null;

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

double _asDouble(dynamic v, [double fallback = 0.0]) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

// ─────────────────────────────────────────────────────────────────────────────
// WorkoutActionModel
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutActionModel extends WorkoutActionEntity {
  const WorkoutActionModel({
    required super.code,
    super.value,
    super.label,
    super.api,
    super.method,
    required super.payload,
  });

  factory WorkoutActionModel.fromJson(Map<String, dynamic> j) {
    return WorkoutActionModel(
      code: (j['code'] ?? j['value'] ?? '') as String,
      value: j['value'] as String?,
      label: j['label'] as String?,
      api: j['api'] as String?,
      method: j['method'] as String?,
      payload: _asMap(j['payload']) ?? {},
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WorkoutActionsModel
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutActionsModel extends WorkoutActionsEntity {
  const WorkoutActionsModel({
    super.skip,
    super.swapExercise,
    super.finishPartial,
    super.nextExercise,
    super.previousExercise,
    super.modifyExercise,
    super.reportInjury,
  });

  factory WorkoutActionsModel.fromJson(Map<String, dynamic> j) {
    WorkoutActionEntity? _action(String key) {
      final raw = _asMap(j[key]);
      return raw != null ? WorkoutActionModel.fromJson(raw) : null;
    }

    return WorkoutActionsModel(
      skip: _action('skip'),
      swapExercise: _action('swap_exercise'),
      finishPartial: _action('finish_partial'),
      nextExercise: _action('next_exercise'),
      previousExercise: _action('previous_exercise'),
      modifyExercise: _action('modify_exercise'),
      reportInjury: _action('report_injury'),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WorkoutProgressModel
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutProgressModel extends WorkoutProgressEntity {
  const WorkoutProgressModel({
    required super.completedExercises,
    required super.skippedExercises,
    required super.swappedExercises,
    required super.totalExercises,
    required super.percentage,
  });

  factory WorkoutProgressModel.fromJson(Map<String, dynamic> j) {
    return WorkoutProgressModel(
      completedExercises: _asInt(j['completed_exercises']),
      skippedExercises: _asInt(j['skipped_exercises']),
      swappedExercises: _asInt(j['swapped_exercises']),
      totalExercises: _asInt(j['total_exercises']),
      percentage: _asDouble(j['percentage']),
    );
  }

  static WorkoutProgressModel zero(int total) => WorkoutProgressModel(
        completedExercises: 0,
        skippedExercises: 0,
        swappedExercises: 0,
        totalExercises: total,
        percentage: 0,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// SessionExerciseModel
// ─────────────────────────────────────────────────────────────────────────────

class SessionExerciseModel extends SessionExerciseEntity {
  const SessionExerciseModel({
    required super.exerciseId,
    required super.userWorkoutExerciseId,
    required super.exerciseOrder,
    required super.title,
    super.description,
    super.instructions,
    super.videoUrl,
    super.thumbnailUrl,
    super.imageUrl,
    required super.trackingTypeCode,
    required super.plannedSets,
    super.plannedReps,
    super.plannedDurationSec,
    required super.plannedRestSec,
    required super.setsCompleted,
    required super.currentSet,
    super.setLabel,
    super.status,
  });

  factory SessionExerciseModel.fromJson(Map<String, dynamic> j) {
    return SessionExerciseModel(
      exerciseId: _asInt(j['exercise_id']),
      userWorkoutExerciseId: _asInt(j['user_workout_exercise_id']),
      exerciseOrder: _asInt(j['exercise_order']),
      title: (j['title'] ?? j['name'] ?? j['exercise_name'] ?? '') as String,
      description: j['description'] as String?,
      instructions: j['instructions'] as String?,
      videoUrl: (j['video_url'] ?? j['video']) as String?,
      thumbnailUrl: j['thumbnail_url'] as String?,
      imageUrl: (j['image_url'] ?? j['image']) as String?,
      trackingTypeCode: (j['tracking_type_code'] ?? 'reps') as String,
      plannedSets: _asInt(j['planned_sets'], 1),
      plannedReps: j['planned_reps'] == null ? null : _asInt(j['planned_reps']),
      plannedDurationSec: j['planned_duration_sec'] == null
          ? null
          : _asInt(j['planned_duration_sec']),
      plannedRestSec: _asInt(j['planned_rest_sec'], 30),
      setsCompleted: _asInt(j['sets_completed']),
      currentSet: _asInt(j['current_set'], 1),
      setLabel: j['set_label'] as String?,
      status: j['status'] as String?,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AlternativeExerciseModel
// ─────────────────────────────────────────────────────────────────────────────

class AlternativeExerciseModel extends AlternativeExerciseEntity {
  const AlternativeExerciseModel({
    required super.exerciseId,
    required super.title,
    super.description,
    super.trackingTypeCode,
    super.videoUrl,
    super.thumbnailUrl,
    super.imageUrl,
  });

  factory AlternativeExerciseModel.fromJson(Map<String, dynamic> j) {
    return AlternativeExerciseModel(
      exerciseId: _asInt(j['exercise_id'] ?? j['id']),
      title: (j['title'] ?? j['name'] ?? '') as String,
      description: j['description'] as String?,
      trackingTypeCode: j['tracking_type_code'] as String?,
      videoUrl: j['video_url'] as String?,
      thumbnailUrl: j['thumbnail_url'] as String?,
      imageUrl: j['image_url'] as String?,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WorkoutStartModel  (start.php response)
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutStartModel extends WorkoutStartEntity {
  const WorkoutStartModel({
    required super.userWorkoutId,
    required super.userProgramDayId,
    required super.nextApi,
    required super.nextPayload,
  });

  factory WorkoutStartModel.fromJson(Map<String, dynamic> j) {
    final data = _asMap(j['data']) ?? j;
    final nextPayload = _asMap(data['next_payload']) ?? {};
    return WorkoutStartModel(
      userWorkoutId: _asInt(data['user_workout_id']),
      userProgramDayId: _asInt(data['user_program_day_id']),
      nextApi: (data['next_api'] ?? '') as String,
      nextPayload: nextPayload,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WorkoutPlaySessionModel  (play.php response) — the main model
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutPlaySessionModel extends WorkoutPlaySessionEntity {
  const WorkoutPlaySessionModel({
    required super.userWorkoutId,
    required super.userProgramDayId,
    required super.programId,
    required super.programTitle,
    required super.workoutTitle,
    super.workoutDescription,
    required super.totalExercises,
    required super.progress,
    required super.currentExercise,
    super.previousExercise,
    super.nextExercise,
    required super.exercises,
    required super.alternatives,
    required super.primaryAction,
    required super.actions,
    required super.isWorkoutReadyToFinish,
    super.nextApi,
    super.nextPayload,
  });

  factory WorkoutPlaySessionModel.fromJson(Map<String, dynamic> j) {
    final data = _asMap(j['data']) ?? j;

    // ── Program / Workout meta ─────────────────────────────────────────────
    final program = _asMap(data['program']) ?? {};
    final workout = _asMap(data['workout']) ?? {};
    final session = _asMap(data['session']) ?? {};

    // ── Progress ──────────────────────────────────────────────────────────
    final progressRaw = _asMap(data['progress']);
    final totalExercises = _asInt(
      workout['total_exercises'] ?? session['total_exercises'] ?? 0,
    );
    final progress = progressRaw != null
        ? WorkoutProgressModel.fromJson(progressRaw)
        : WorkoutProgressModel.zero(totalExercises);

    // ── current_exercise (required) ───────────────────────────────────────
    final currentRaw = _asMap(data['current_exercise']);
    if (currentRaw == null) {
      throw FormatException(
          '[play.php] current_exercise is missing from response');
    }
    final currentExercise = SessionExerciseModel.fromJson(currentRaw);

    // ── previous_exercise / next_exercise ─────────────────────────────────
    final prevRaw = _asMap(data['previous_exercise']);
    final nextRaw = _asMap(data['next_exercise']);

    // ── exercises (full ordered list) ─────────────────────────────────────
    final exercisesRaw =
        (data['exercises'] as List? ?? []).whereType<Map<String, dynamic>>();
    final exercises = exercisesRaw
        .map((e) => SessionExerciseModel.fromJson(e))
        .toList()
      ..sort((a, b) => a.exerciseOrder.compareTo(b.exerciseOrder));

    // ── alternatives ──────────────────────────────────────────────────────
    final altsRaw =
        (data['alternative_exercises'] as List? ?? [])
            .whereType<Map<String, dynamic>>();
    final alternatives =
        altsRaw.map((e) => AlternativeExerciseModel.fromJson(e)).toList();

    // ── primary_action (at data level per spec) ───────────────────────────
    final primaryActionRaw = _asMap(data['primary_action']);
    if (primaryActionRaw == null) {
      // Defensive: create a dummy so the entity is always non-null
      // (real responses always include it — this guards stale/partial responses)
      throw FormatException(
          '[play.php] primary_action is missing from response. '
          'Keys present: ${data.keys.toList()}');
    }
    final primaryAction = WorkoutActionModel.fromJson(primaryActionRaw);

    // ── actions block ──────────────────────────────────────────────────────
    final actionsRaw = _asMap(data['actions']) ?? {};
    final actions = WorkoutActionsModel.fromJson(actionsRaw);

    // ── Finish signal ──────────────────────────────────────────────────────
    final isReady = data['is_workout_ready_to_finish'] == true;
    final nextApiStr = data['next_api'] as String?;
    final nextPayload = _asMap(data['next_payload']);

    return WorkoutPlaySessionModel(
      userWorkoutId: _asInt(data['user_workout_id']),
      userProgramDayId: _asInt(data['user_program_day_id']),
      programId: _asInt(program['id']),
      programTitle: (program['title'] ?? '') as String,
      workoutTitle: (workout['title'] ?? '') as String,
      workoutDescription: workout['description'] as String?,
      totalExercises: totalExercises,
      progress: progress,
      currentExercise: currentExercise,
      previousExercise: prevRaw != null
          ? SessionExerciseModel.fromJson(prevRaw)
          : null,
      nextExercise:
          nextRaw != null ? SessionExerciseModel.fromJson(nextRaw) : null,
      exercises: exercises,
      alternatives: alternatives,
      primaryAction: primaryAction,
      actions: actions,
      isWorkoutReadyToFinish: isReady,
      nextApi: nextApiStr,
      nextPayload: nextPayload,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WorkoutTransitionalModel (complete-exercise.php, skip-exercise.php, swap-exercise.php)
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutTransitionalModel extends WorkoutTransitionalEntity {
  const WorkoutTransitionalModel({
    required super.isWorkoutReadyToFinish,
    super.nextApi,
    super.nextPayload,
    required super.progress,
    required super.actions,
  });

  factory WorkoutTransitionalModel.fromJson(Map<String, dynamic> j) {
    final data = _asMap(j['data']) ?? j;

    final progressRaw = _asMap(data['progress']);
    final progress = progressRaw != null
        ? WorkoutProgressModel.fromJson(progressRaw)
        : WorkoutProgressModel.zero(0);

    final actionsRaw = _asMap(data['actions']) ?? {};
    final actions = WorkoutActionsModel.fromJson(actionsRaw);

    return WorkoutTransitionalModel(
      isWorkoutReadyToFinish: data['is_workout_ready_to_finish'] == true,
      nextApi: data['next_api'] as String?,
      nextPayload: _asMap(data['next_payload']),
      progress: progress,
      actions: actions,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WorkoutCompletionModel  (complete.php response)
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutCompletionModel extends WorkoutCompletionEntity {
  const WorkoutCompletionModel({
    required super.userWorkoutId,
    required super.userProgramDayId,
    required super.status,
    required super.durationSec,
    required super.caloriesBurned,
    required super.pointsEarned,
    required super.completedExercises,
    required super.totalExercises,
    super.nextProgramDayId,
  });

  factory WorkoutCompletionModel.fromJson(Map<String, dynamic> j) {
    final data = _asMap(j['data']) ?? j;
    final summary = _asMap(data['summary']) ?? {};
    final nextDay = _asMap(data['next_program_day']);

    return WorkoutCompletionModel(
      userWorkoutId: _asInt(data['user_workout_id']),
      userProgramDayId: _asInt(data['user_program_day_id']),
      status: (summary['status'] ?? 'COMPLETED') as String,
      durationSec: _asInt(summary['duration_sec']),
      caloriesBurned: _asInt(summary['calories_burned']),
      pointsEarned: _asInt(summary['points_earned']),
      completedExercises: _asInt(summary['completed_exercises']),
      totalExercises: _asInt(summary['total_exercises']),
      nextProgramDayId: nextDay != null ? _asInt(nextDay['id']) : null,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Legacy model — kept so the WorkoutCompleteSummaryEntity alias compiles.
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutCompleteSummaryModel extends WorkoutCompleteSummaryEntity {
  const WorkoutCompleteSummaryModel({
    required super.totalDurationMinutes,
    required super.totalCalories,
    required super.pointsEarned,
    required super.completedExercises,
    super.nextApi,
    super.nextPayload,
    super.nextAction,
  });

  factory WorkoutCompleteSummaryModel.fromJson(Map<String, dynamic> j) {
    final data = _asMap(j['data']) ?? j;
    final summary = _asMap(data['summary']) ?? data;

    debugPrint(
      'Workout Complete Response: '
      'duration_spent_sec=${summary['duration_spent_sec']}, '
      'duration_spent_mins=${summary['duration_spent_mins']}, '
      'total_duration_spent_sec=${summary['total_duration_spent_sec']}'
    );

    final exercisesData = _asMap(data['completed_exercises']) ?? {};
    final List<dynamic> itemsList = exercisesData['items'] as List<dynamic>? ??
        (data['completed_exercises'] is List ? data['completed_exercises'] as List<dynamic> : <dynamic>[]);

    final exercises = itemsList.map<CompletedExerciseSummary>((e) {
      final map = _asMap(e) ?? {};
      return CompletedExerciseSummary(
        id: _asInt(map['exercise_id'] ?? map['id']),
        name: (map['title'] ?? map['name'] ?? '') as String,
        reps: _asInt(map['actual_reps'] ?? map['planned_reps'] ?? map['reps']),
        imageUrl: map['thumbnail_url'] as String? ?? map['image_url'] as String?,
      );
    }).toList();

    // The backend uses duration_spent_mins or duration_spent_sec, we should map them defensively.
    int durationMins = _asInt(summary['duration_spent_mins'] ?? summary['duration_mins'] ?? summary['total_duration_minutes']);
    if (durationMins == 0) {
      final durationSec = _asInt(summary['duration_spent_sec'] ?? summary['total_duration_spent_sec'] ?? summary['duration_sec']);
      if (durationSec > 0) {
        durationMins = (durationSec / 60).round();
      }
    }

    return WorkoutCompleteSummaryModel(
      totalDurationMinutes: durationMins,
      totalCalories: _asInt(summary['calories_burned'] ?? summary['total_calories']),
      pointsEarned: _asInt(summary['points_earned']),
      completedExercises: exercises,
      nextApi: data['next_api'] as String?,
      nextPayload: _asMap(data['next_payload']),
      nextAction: data['next_action'] as String?,
    );
  }
}
