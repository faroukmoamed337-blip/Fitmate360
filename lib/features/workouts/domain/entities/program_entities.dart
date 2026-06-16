import 'package:equatable/equatable.dart';

// ── Program (List item) ───────────────────────────────────────────────────────

class ProgramEntity extends Equatable {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String categoryCode;
  final String categoryLabel;
  final String difficultyCode;
  final String difficultyLabel;
  final int durationWeeks;
  final int daysPerWeek;
  final int durationMinutes;
  final int estimatedCalories;
  final bool isEnrolled;
  final int? userProgramId; // non-null when enrolled

  /// Program lifecycle status: ACTIVE, PAUSED, COMPLETED, LOCKED, UNLOCKED,
  /// IN_PROGRESS, REST_DAY — as returned by Sprint-1 API.
  final String status;

  const ProgramEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.categoryCode,
    required this.categoryLabel,
    required this.difficultyCode,
    required this.difficultyLabel,
    required this.durationWeeks,
    required this.daysPerWeek,
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.isEnrolled,
    this.userProgramId,
    this.status = 'ACTIVE',
  });

  @override
  List<Object?> get props => [id, title, categoryCode, difficultyCode, isEnrolled, status];
}

// ── Program Details ───────────────────────────────────────────────────────────

class ProgramDetailsEntity extends Equatable {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String categoryCode;
  final String categoryLabel;
  final String difficultyCode;
  final String difficultyLabel;
  final int durationWeeks;
  final int daysPerWeek;
  final int durationMinutes;
  final int estimatedCalories;
  final int rounds;
  final int progressPercentage;
  final int timeRemainingMinutes;
  final bool isEnrolled;

  /// Separate Sprint-1 identifiers — never alias one to another.
  final int? userProgramId;        // from enroll.php / details.php
  final int? userProgramDayId;     // from details.php → current_day.user_program_day_id

  /// Lifecycle status as returned by Sprint-1 API.
  final String status; // ACTIVE, PAUSED, COMPLETED, LOCKED, UNLOCKED, IN_PROGRESS, REST_DAY

  /// Backend-driven workflow fields returned by enroll.php / details.php.
  final String? nextApi;                         // e.g. "workouts/start.php"
  final Map<String, dynamic>? nextPayload;       // e.g. {"user_program_day_id": 27}
  final String? nextAction;                      // e.g. "start_workout", "rest_day"
  final String? primaryAction;                   // e.g. "start_workout", "resume_workout"

  /// Current day and next day as raw maps — avoids coupling to a nested entity
  /// that may change shape; the repository/provider picks out the needed fields.
  final Map<String, dynamic>? currentDay;        // keys: day_number, day_type, user_program_day_id …
  final Map<String, dynamic>? nextProgramDay;    // keys: day_number, day_type, user_program_day_id …

  /// Progress stats from the API response.
  final Map<String, dynamic>? progress;          // keys: percentage, days_completed, total_days …

  /// Summary shown after completion (optional, backend-driven).
  final Map<String, dynamic>? summary;

  final List<ProgramExerciseEntity> exercises;

  const ProgramDetailsEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.categoryCode,
    required this.categoryLabel,
    required this.difficultyCode,
    required this.difficultyLabel,
    required this.durationWeeks,
    required this.daysPerWeek,
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.rounds,
    required this.progressPercentage,
    required this.timeRemainingMinutes,
    required this.isEnrolled,
    this.userProgramId,
    this.userProgramDayId,
    this.status = 'ACTIVE',
    this.nextApi,
    this.nextPayload,
    this.nextAction,
    this.primaryAction,
    this.currentDay,
    this.nextProgramDay,
    this.progress,
    this.summary,
    required this.exercises,
  });

  /// True when the next program day is a rest day (backend-driven).
  bool get isNextDayRestDay =>
      nextProgramDay?['day_type'] == 'rest';

  /// True when this program is currently paused.
  bool get isPaused => status == 'PAUSED';

  @override
  List<Object?> get props => [id, title, progressPercentage, isEnrolled, status, userProgramId];
}

// ── Exercise inside a Program ─────────────────────────────────────────────────

class ProgramExerciseEntity extends Equatable {
  final int id;
  final String name;
  final String? imageUrl;
  final int sets;
  final int reps;
  final int durationSeconds;
  final int sortOrder;

  const ProgramExerciseEntity({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.sets,
    required this.reps,
    required this.durationSeconds,
    required this.sortOrder,
  });

  /// Formatted duration, e.g. "00:30 sec"
  String get formattedDuration {
    final m = (durationSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  List<Object?> get props => [id, name, durationSeconds];
}

// ── Programs List Result (for pagination) ─────────────────────────────────────

class ProgramsResultEntity extends Equatable {
  final List<ProgramEntity> programs;
  final List<ProgramEntity> recommended;
  final List<ProgramEntity> active;
  final Map<String, List<ProgramEntity>> byCategory;
  final int currentPage;
  final int totalPages;

  const ProgramsResultEntity({
    required this.programs,
    required this.recommended,
    required this.active,
    required this.byCategory,
    required this.currentPage,
    required this.totalPages,
  });

  bool get hasMore => currentPage < totalPages;

  @override
  List<Object?> get props => [programs, currentPage, totalPages];
}
