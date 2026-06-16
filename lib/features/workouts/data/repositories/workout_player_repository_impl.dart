import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/workout_session_entities.dart';
import '../../domain/repositories/workout_player_repository.dart';
import '../models/workout_session_models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Pretty-print log helper
// ─────────────────────────────────────────────────────────────────────────────

void _log(String title, Map<String, dynamic> data) {
  debugPrint('┌─────────────────────────────────────────────────────────────');
  debugPrint('│ $title');
  data.forEach((k, v) => debugPrint('│  $k: $v'));
  debugPrint('└─────────────────────────────────────────────────────────────');
}

void _logRaw(String title, dynamic body) {
  debugPrint('┌─────────────────────────────────────────────────────────────');
  debugPrint('│ $title');
  try {
    final pretty = JsonEncoder.withIndent('  ').convert(body);
    for (final line in pretty.split('\n')) {
      debugPrint('│ $line');
    }
  } catch (_) {
    debugPrint('│ $body');
  }
  debugPrint('└─────────────────────────────────────────────────────────────');
}

// ─────────────────────────────────────────────────────────────────────────────
// URL Normalizer
// ─────────────────────────────────────────────────────────────────────────────

String _normalizeApi(String api) {
  if (api.startsWith('/api/v1/')) {
    return api.replaceFirst('/api/v1/', '');
  }
  if (api.startsWith('/')) {
    return api.substring(1);
  }
  return api;
}

// ─────────────────────────────────────────────────────────────────────────────
// Implementation
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutPlayerRepositoryImpl implements WorkoutPlayerRepository {
  final Dio _dio;

  WorkoutPlayerRepositoryImpl({Dio? dio})
      : _dio = dio ?? DioClient.instance.dio;

  // ── 1. Start ───────────────────────────────────────────────────────────────

  @override
  Future<Result<WorkoutStartEntity>> startWorkout({
    int? userProgramDayId,
    int? workoutId,
  }) async {
    final payload = <String, dynamic>{};
    if (userProgramDayId != null) payload['user_program_day_id'] = userProgramDayId;
    if (workoutId != null) payload['workout_id'] = workoutId;

    _log('🚀 POST workouts/start.php — REQUEST', payload.cast());

    try {
      final response = await _dio.post(
        ApiEndpoints.workoutStart,
        data: payload,
      );

      final body = response.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? body;

      _log('📥 POST workouts/start.php — RESPONSE', {
        'user_workout_id': data['user_workout_id'],
        'user_program_day_id': data['user_program_day_id'],
        'next_api': data['next_api'],
        'next_payload': data['next_payload'],
      });

      return Success(WorkoutStartModel.fromJson(body));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e) {
      debugPrint('❌ startWorkout error: $e');
      return const Failure(AppException.unknown());
    }
  }

  // ── 2. Play ────────────────────────────────────────────────────────────────

  @override
  Future<Result<WorkoutPlaySessionEntity>> playWorkout({
    required String api,
    required Map<String, dynamic> payload,
  }) async {
    final endpoint = _normalizeApi(api);
    _log('🚀 POST $endpoint — REQUEST', payload);

    try {
      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      debugPrint('RAW PLAY RESPONSE: ${response.data}');

      final body = response.data as Map<String, dynamic>;

      // Log full raw for debugging primary_action location
      _logRaw('🔍 play.php — FULL RAW RESPONSE', body);

      final data = body['data'] as Map<String, dynamic>? ?? body;
      final currentEx = data['current_exercise'] as Map<String, dynamic>?;
      final primaryAction = data['primary_action'] as Map<String, dynamic>?;
      final actions = data['actions'] as Map<String, dynamic>?;
      final progress = data['progress'] as Map<String, dynamic>?;

      _log('📥 POST workouts/play.php — PARSED', {
        'user_workout_id': data['user_workout_id'],
        'user_program_day_id': data['user_program_day_id'],
        'current_exercise.title': currentEx?['title'],
        'current_exercise.user_workout_exercise_id':
            currentEx?['user_workout_exercise_id'],
        'current_exercise.tracking_type_code':
            currentEx?['tracking_type_code'],
        'primary_action.code': primaryAction?['code'],
        'primary_action.payload': primaryAction?['payload'],
        'actions.next_exercise.payload':
            (actions?['next_exercise'] as Map?)?.containsKey('payload') == true
                ? (actions!['next_exercise'] as Map)['payload']
                : null,
        'actions.skip.payload':
            (actions?['skip'] as Map?)?.containsKey('payload') == true
                ? (actions!['skip'] as Map)['payload']
                : null,
        'actions.finish_partial.payload':
            (actions?['finish_partial'] as Map?)?.containsKey('payload') == true
                ? (actions!['finish_partial'] as Map)['payload']
                : null,
        'is_workout_ready_to_finish': data['is_workout_ready_to_finish'],
        'next_api': data['next_api'],
        'next_payload': data['next_payload'],
        'progress.completed_exercises': progress?['completed_exercises'],
        'progress.total_exercises': progress?['total_exercises'],
      });

      return Success(WorkoutPlaySessionModel.fromJson(body));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } on FormatException catch (e) {
      debugPrint('❌ play.php parse error: $e');
      return Failure(AppException.server(message: e.message));
    } catch (e) {
      debugPrint('❌ playWorkout error: $e');
      return const Failure(AppException.unknown());
    }
  }

  // ── 3. Complete Exercise ───────────────────────────────────────────────────

  @override
  Future<Result<WorkoutTransitionalEntity>> completeExercise({
    required String api,
    required Map<String, dynamic> primaryActionPayload,
    int? setsCompleted,
    int? actualReps,
    int? actualDurationSec,
  }) async {
    // Start from the exact server-provided payload — add client measurements
    final payload = Map<String, dynamic>.from(primaryActionPayload);
    if (setsCompleted != null) payload['sets_completed'] = setsCompleted;
    if (actualReps != null) {
      payload['actual_reps'] = actualReps;
    } else if (actualDurationSec != null) {
      payload['actual_duration_sec'] = actualDurationSec;
    }

    final endpoint = _normalizeApi(api);
    _log('🚀 POST $endpoint — REQUEST', payload);

    try {
      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      final body = response.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? body;

      _log('📥 POST workouts/complete-exercise.php — RESPONSE', {
        'next_api': data['next_api'],
        'next_payload': data['next_payload'],
        'is_workout_ready_to_finish': data['is_workout_ready_to_finish'],
      });

      return Success(WorkoutTransitionalModel.fromJson(body));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } on FormatException catch (e) {
      debugPrint('❌ completeExercise parse error: $e');
      return Failure(AppException.server(message: e.message));
    } catch (e) {
      debugPrint('❌ completeExercise error: $e');
      return const Failure(AppException.unknown());
    }
  }

  // ── 4. Finish Workout ──────────────────────────────────────────────────────

  @override
  Future<Result<WorkoutCompletionEntity>> finishWorkout({
    required String api,
    required Map<String, dynamic> payload,
  }) async {
    final endpoint = _normalizeApi(api);
    _log('🚀 POST $endpoint — REQUEST', payload);

    try {
      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      final body = response.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? body;
      final summary = data['summary'] as Map<String, dynamic>? ?? {};
      final nextDay = data['next_program_day'] as Map<String, dynamic>?;

      _log('📥 POST workouts/complete.php — RESPONSE', {
        'status': summary['status'],
        'duration_sec': summary['duration_sec'],
        'calories_burned': summary['calories_burned'],
        'points_earned': summary['points_earned'],
        'completed_exercises': summary['completed_exercises'],
        'total_exercises': summary['total_exercises'],
        'finish_mode': summary['finish_mode'],
        'next_program_day.id': nextDay?['id'],
        'next_program_day.day_type': nextDay?['day_type'],
      });

      return Success(WorkoutCompletionModel.fromJson(body));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e) {
      debugPrint('❌ finishWorkout error: $e');
      return const Failure(AppException.unknown());
    }
  }

  // ── Skip Exercise ──────────────────────────────────────────────────────────

  @override
  Future<Result<WorkoutTransitionalEntity>> skipExercise({
    required String api,
    required Map<String, dynamic> skipPayload,
    String? skipReason,
  }) async {
    final payload = Map<String, dynamic>.from(skipPayload);
    if (skipReason != null) payload['skip_reason'] = skipReason;

    final endpoint = _normalizeApi(api);
    _log('🚀 POST $endpoint — REQUEST', payload);

    try {
      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      final body = response.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? body;

      _log('📥 POST workouts/skip-exercise.php — RESPONSE', {
        'next_api': data['next_api'],
        'next_payload': data['next_payload'],
      });

      return Success(WorkoutTransitionalModel.fromJson(body));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } on FormatException catch (e) {
      debugPrint('❌ skipExercise parse error: $e');
      return Failure(AppException.server(message: e.message));
    } catch (e) {
      debugPrint('❌ skipExercise error: $e');
      return const Failure(AppException.unknown());
    }
  }

  // ── Swap Exercise ──────────────────────────────────────────────────────────

  @override
  Future<Result<WorkoutTransitionalEntity>> swapExercise({
    required String api,
    required Map<String, dynamic> swapPayload,
    required int alternativeExerciseId,
  }) async {
    final payload = Map<String, dynamic>.from(swapPayload);
    payload['alternative_exercise_id'] = alternativeExerciseId;

    final endpoint = _normalizeApi(api);
    _log('🚀 POST $endpoint — REQUEST', payload);

    try {
      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      final body = response.data as Map<String, dynamic>;

      _logRaw('📥 POST workouts/swap-exercise.php — RESPONSE', body);

      return Success(WorkoutTransitionalModel.fromJson(body));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } on FormatException catch (e) {
      debugPrint('❌ swapExercise parse error: $e');
      return Failure(AppException.server(message: e.message));
    } catch (e) {
      debugPrint('❌ swapExercise error: $e');
      return const Failure(AppException.unknown());
    }
  }

  // ── Skip Day ───────────────────────────────────────────────────────────────

  @override
  Future<Result<void>> skipDay({
    required int userProgramDayId,
    required String skipReason,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      'user_program_day_id': userProgramDayId,
      'skip_reason': skipReason,
    };
    if (notes != null) payload['notes'] = notes;

    try {
      await _dio.post(ApiEndpoints.workoutSkipDay, data: payload);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Error mapping ──────────────────────────────────────────────────────────

  AppException _dioToApp(DioException e) {
    if (e.error is AppException) return e.error as AppException;
    final data = e.response?.data;
    final message = (data is Map ? data['message'] as String? : null) ??
        e.message ??
        'Network error';
    final errorCode =
        data is Map ? (data['error_code'] ?? data['code']) as String? : null;
    debugPrint('❌ API error ${e.response?.statusCode}: $message ($errorCode)');
    return AppException.server(
      message: message,
      statusCode: e.response?.statusCode,
      errorCode: errorCode,
    );
  }
}
