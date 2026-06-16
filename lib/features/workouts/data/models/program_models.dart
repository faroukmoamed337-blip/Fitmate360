import '../../domain/entities/program_entities.dart';

// ── Program Model ─────────────────────────────────────────────────────────────

class ProgramModel extends ProgramEntity {
  const ProgramModel({
    required super.id,
    required super.title,
    required super.description,
    required super.imageUrl,
    required super.categoryCode,
    required super.categoryLabel,
    required super.difficultyCode,
    required super.difficultyLabel,
    required super.durationWeeks,
    required super.daysPerWeek,
    required super.durationMinutes,
    required super.estimatedCalories,
    required super.isEnrolled,
    super.userProgramId,
    super.status,
  });

  factory ProgramModel.fromJson(Map<String, dynamic> j) => ProgramModel(
        id: (j['id'] ?? 0) as int,
        title: (j['title'] ?? '') as String,
        description: (j['description'] ?? '') as String,
        imageUrl: (j['image_url'] ?? j['image'] ?? '') as String,
        categoryCode: (j['category_code'] ?? j['category'] ?? '') as String,
        categoryLabel: (j['category_label'] ?? j['category_name'] ?? '') as String,
        difficultyCode: (j['difficulty_code'] ?? j['difficulty'] ?? '') as String,
        difficultyLabel: (j['difficulty_label'] ?? j['difficulty_name'] ?? '') as String,
        durationWeeks: (j['duration_weeks'] ?? j['weeks'] ?? 4) as int,
        daysPerWeek: (j['days_per_week'] ?? j['days'] ?? 4) as int,
        durationMinutes: (j['duration_mins_avg'] ?? j['duration_minutes'] ?? j['duration'] ?? 0) as int,
        estimatedCalories: (j['calories_per_workout_avg'] ?? j['estimated_calories'] ?? j['calories'] ?? 450) as int,
        isEnrolled: (j['is_enrolled'] ?? j['enrolled'] ?? (j['user_program'] != null)) as bool,
        userProgramId: j['user_program_id'] as int? ?? (j['user_program']?['id'] as int?),
        status: (j['status'] ?? j['user_program']?['status'] ?? 'ACTIVE') as String,
      );
}

// ── Program Exercise Model ─────────────────────────────────────────────────────

class ProgramExerciseModel extends ProgramExerciseEntity {
  const ProgramExerciseModel({
    required super.id,
    required super.name,
    super.imageUrl,
    required super.sets,
    required super.reps,
    required super.durationSeconds,
    required super.sortOrder,
  });

  factory ProgramExerciseModel.fromJson(Map<String, dynamic> j) =>
      ProgramExerciseModel(
        id: (j['id'] ?? 0) as int,
        name: (j['name'] ?? j['exercise_name'] ?? j['title'] ?? '') as String,
        imageUrl: (j['image_url'] ?? j['image'] ?? j['thumbnail']) as String?,
        // sets and reps are separate fields — never alias one into the other
        sets: (j['sets'] ?? 1) as int,
        reps: (j['reps'] ?? j['total_exercises'] ?? 0) as int,
        durationSeconds: (j['duration_seconds'] ?? j['duration_sec'] ?? j['duration'] ?? 0) as int,
        sortOrder: (j['sort_order'] ?? j['order'] ?? j['day_number'] ?? 0) as int,
      );
}

// ── Program Details Model ─────────────────────────────────────────────────────

class ProgramDetailsModel extends ProgramDetailsEntity {
  const ProgramDetailsModel({
    required super.id,
    required super.title,
    required super.description,
    required super.imageUrl,
    required super.categoryCode,
    required super.categoryLabel,
    required super.difficultyCode,
    required super.difficultyLabel,
    required super.durationWeeks,
    required super.daysPerWeek,
    required super.durationMinutes,
    required super.estimatedCalories,
    required super.rounds,
    required super.progressPercentage,
    required super.timeRemainingMinutes,
    required super.isEnrolled,
    super.userProgramId,
    super.userProgramDayId,
    super.status,
    super.nextApi,
    super.nextPayload,
    super.nextAction,
    super.primaryAction,
    super.currentDay,
    super.nextProgramDay,
    super.progress,
    super.summary,
    required super.exercises,
  });

  factory ProgramDetailsModel.fromJson(Map<String, dynamic> j) {
    // Unwrap data envelope
    final data = j['data'] is Map<String, dynamic>
        ? j['data'] as Map<String, dynamic>
        : j;

    final rawExercises =
        (data['exercises'] ?? data['program_exercises'] ?? data['cycle_days'] ?? data['workouts'] ?? []) as List;
    final exercises = rawExercises
        .whereType<Map<String, dynamic>>()
        .map((e) => ProgramExerciseModel.fromJson(e))
        .toList();

    // Extract current_day and next_program_day as raw maps
    final currentDay = data['current_day'] as Map<String, dynamic>?;
    final nextProgramDay = data['next_program_day'] as Map<String, dynamic>?;

    final primaryAction = data['primary_action'] as Map<String, dynamic>?;
    final userProgramDayId =
        currentDay?['user_program_day_id'] as int? ??
        data['user_program_day_id'] as int? ??
        primaryAction?['payload']?['user_program_day_id'] as int?;

    // progress block
    final progress = data['progress'] as Map<String, dynamic>?;
    final progressPct =
        (progress?['percentage'] ?? data['progress_percentage'] ?? data['progress'] ?? 0) as int;

    // summary block (optional)
    final summary = data['summary'] as Map<String, dynamic>?;

    // next_payload — must be Map<String, dynamic> to pass directly to Dio
    final nextPayloadRaw = data['next_payload'];
    final nextPayload = nextPayloadRaw is Map<String, dynamic> ? nextPayloadRaw : null;

    return ProgramDetailsModel(
      id: (data['id'] ?? 0) as int,
      title: (data['title'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      imageUrl: (data['image_url'] ?? data['image'] ?? '') as String,
      categoryCode: (data['category_code'] ?? data['category'] ?? '') as String,
      categoryLabel:
          (data['category_label'] ?? data['category_name'] ?? '') as String,
      difficultyCode:
          (data['difficulty_code'] ?? data['difficulty'] ?? '') as String,
      difficultyLabel:
          (data['difficulty_label'] ?? data['difficulty_name'] ?? 'Hard') as String,
      durationWeeks: (data['duration_weeks'] ?? data['weeks'] ?? 4) as int,
      daysPerWeek: (data['days_per_week'] ?? data['days'] ?? 4) as int,
      durationMinutes:
          (data['duration_mins_avg'] ?? data['duration_minutes'] ?? data['duration'] ?? 0) as int,
      estimatedCalories:
          (data['calories_per_workout_avg'] ?? data['estimated_calories'] ?? data['calories'] ?? 450) as int,
      rounds: (data['rounds'] ?? 3) as int,
      progressPercentage: progressPct > 0 
          ? progressPct 
          : (data['user_program']?['progress_percentage'] as int? ?? 0),
      timeRemainingMinutes:
          (data['time_remaining_minutes'] ?? data['time_remaining'] ?? 0) as int,
      isEnrolled: (data['is_enrolled'] ?? data['enrolled'] ?? (data['user_program'] != null)) as bool,
      // Sprint-1 separate identifiers
      userProgramId: (data['user_program_id'] as int?) ?? (data['user_program']?['id'] as int?),
      userProgramDayId: userProgramDayId,
      // Lifecycle
      status: (data['status'] ?? 'ACTIVE') as String,
      // Backend-driven workflow
      nextApi: data['next_api'] as String?,
      nextPayload: nextPayload,
      nextAction: data['next_action'].toString(),
      primaryAction: data['primary_action'].toString(),
      // Nested day objects
      currentDay: currentDay,
      nextProgramDay: nextProgramDay,
      // Stats
      progress: progress,
      summary: summary,
      exercises: exercises,
    );
  }
}

// ── Programs Result Model ─────────────────────────────────────────────────────

class ProgramsResultModel extends ProgramsResultEntity {
  const ProgramsResultModel({
    required super.programs,
    required super.recommended,
    required super.active,
    required super.byCategory,
    required super.currentPage,
    required super.totalPages,
  });

  factory ProgramsResultModel.fromJson(Map<String, dynamic> j) {
    // Try top-level data envelope
    final data = j['data'] is Map<String, dynamic>
        ? j['data'] as Map<String, dynamic>
        : j;

    List<ProgramEntity> parseList(dynamic raw) {
      if (raw is! List) return [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map((e) => ProgramModel.fromJson(e))
          .toList();
    }

    final allPrograms = parseList(data['programs'] ?? data['data'] ?? []);
    final recommended = parseList(data['recommended'] ?? []);
    final active = parseList(data['active'] ?? data['active_programs'] ?? []);

    // byCategory — could come as a map keyed by category code
    final Map<String, List<ProgramEntity>> byCategory = {};
    final rawCats = data['categories'] ?? data['by_category'];
    if (rawCats is Map) {
      rawCats.forEach((key, value) {
        if (value is List) {
          byCategory[key.toString()] = value
              .whereType<Map<String, dynamic>>()
              .map((e) => ProgramModel.fromJson(e))
              .toList();
        }
      });
    }

    return ProgramsResultModel(
      programs: allPrograms,
      recommended: recommended,
      active: active,
      byCategory: byCategory,
      currentPage: (data['current_page'] ?? data['page'] ?? 1) as int,
      totalPages: (data['total_pages'] ?? data['last_page'] ?? 1) as int,
    );
  }
}
