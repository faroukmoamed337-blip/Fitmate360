import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/workout_session_entities.dart';
import '../../domain/repositories/workout_complete_repository.dart';
import '../models/workout_session_models.dart';

class WorkoutCompleteRepositoryImpl implements WorkoutCompleteRepository {
  final Dio _dio;

  WorkoutCompleteRepositoryImpl({Dio? dio})
      : _dio = dio ?? DioClient.instance.dio;

  // ── Complete Workout ──────────────────────────────────────────────────────
  // POST workouts/complete.php
  // Required: user_workout_id
  // Optional: user_program_day_id, finish_mode, total_duration_spent_sec,
  //           difficulty_feedback, user_rating, notes

  @override
  Future<Result<void>> completeWorkout({
    required int userWorkoutId,
    int? userProgramDayId,
    String? finishMode,
    int? totalDurationSpentSec,
    String? difficultyFeedback,
    int? userRating,
    String? notes,
  }) async {
    try {
      final payload = <String, dynamic>{
        'user_workout_id': userWorkoutId,
      };
      // user_program_day_id — separate identifier, only sent when available
      if (userProgramDayId != null) {
        payload['user_program_day_id'] = userProgramDayId;
      }
      if (finishMode != null) payload['finish_mode'] = finishMode;
      if (totalDurationSpentSec != null) {
        payload['total_duration_spent_sec'] = totalDurationSpentSec;
      }
      if (difficultyFeedback != null) {
        payload['difficulty_feedback'] = difficultyFeedback;
      }
      if (userRating != null) payload['user_rating'] = userRating;
      if (notes != null) payload['notes'] = notes;

      await _dio.post(ApiEndpoints.workoutComplete, data: payload);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e, st) {
      // debugPrint('❌ completeWorkout error: $e');
      // debugPrintStack(stackTrace: st);
      return const Failure(AppException.unknown());
    }
  }

  // ── Workout Summary ───────────────────────────────────────────────────────
  // POST workouts/summary.php  {user_workout_id}

  @override
  Future<Result<WorkoutCompleteSummaryEntity>> getWorkoutSummary(
      int userWorkoutId) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.workoutSummary,
        data: {'user_workout_id': userWorkoutId},
      );
      
      final rawJson = response.data;
      debugPrint('SUMMARY RAW JSON: $rawJson');

      final model = WorkoutCompleteSummaryModel.fromJson(rawJson as Map<String, dynamic>);
      debugPrint('SUMMARY MODEL CREATED SUCCESSFULLY');

      return Success(model);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e, st) {
      debugPrint('❌ SUMMARY PARSE ERROR: $e');
      // debugPrintStack(stackTrace: st);
      return const Failure(AppException.unknown());
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  AppException _dioToApp(DioException e) {
    if (e.error is AppException) return e.error as AppException;
    final data = e.response?.data;
    return AppException.server(
      message: (data is Map ? data['message'] as String? : null) ?? e.message,
      statusCode: e.response?.statusCode,
      errorCode: data is Map
          ? (data['error_code'] ?? data['code']) as String?
          : null,
    );
  }
}
