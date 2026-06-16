import '../../../../core/errors/result.dart';
import '../entities/program_entities.dart';

abstract interface class ProgramsRepository {
  // ── Program Discovery ─────────────────────────────────────────────────────

  /// POST programs/list.php
  /// Payload: {category_code, difficulty_code, search, page, limit}
  Future<Result<ProgramsResultEntity>> getPrograms({
    int page = 1,
    int limit = 20,
    String? categoryCode,
    String? difficultyCode,
    String? search,
  });

  /// POST programs/details.php
  /// Payload: {program_id}
  Future<Result<ProgramDetailsEntity>> getProgramDetails(int programId);

  /// POST programs/enroll.php
  /// Payload: {program_id[, make_primary]}
  /// Returns the enrolled ProgramDetailsEntity so callers can read
  /// user_program_id and user_program_day_id from it directly.
  Future<Result<ProgramDetailsEntity>> enrollProgram(
    int programId, {
    bool makePrimary = false,
  });

  // ── Program Lifecycle ─────────────────────────────────────────────────────

  /// POST programs/pause.php
  /// Payload: {user_program_id, pause_reason, pause_until}
  Future<Result<void>> pauseProgram(
    int userProgramId, {
    String? pauseReason,
    String? pauseUntil,
  });

  /// POST programs/resume.php
  /// Payload: {user_program_id}
  Future<Result<void>> resumeProgram(int userProgramId);

  /// POST programs/unenroll.php
  /// Payload: {user_program_id, unenroll_reason[, notes]}
  Future<Result<void>> unenrollProgram(
    int userProgramId, {
    String? unenrollReason,
    String? notes,
  });
}
