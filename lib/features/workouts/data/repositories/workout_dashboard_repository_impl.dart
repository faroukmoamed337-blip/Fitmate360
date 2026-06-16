import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../domain/repositories/workout_dashboard_repository.dart';
import '../models/workout_dashboard_models.dart';
import '../../domain/entities/workout_history_entity.dart';
import '../models/workout_history_model.dart';

class WorkoutDashboardRepositoryImpl implements WorkoutDashboardRepository {
  final Dio _dio;

  WorkoutDashboardRepositoryImpl({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  @override
  Future<Result<WorkoutsDataEntity>> getWorkoutsDashboard([String? date]) async {
    try {
      final payload = <String, dynamic>{};
      if (date != null) {
        payload['date'] = date;
      }
      final response = await _dio.post(
        ApiEndpoints.workoutsScreen,
        data: payload,
      );
      final data = _extractMap(response.data);
      return Success(WorkoutsDataModel.fromJson(data));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  @override
  Future<Result<WorkoutHistoryEntity>> getWorkoutHistory({int page = 1, int limit = 15}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.workoutHistory,
        data: {'page': page, 'limit': limit},
      );
      final body = response.data as Map<String, dynamic>;
      
      try {
        debugPrint('Raw Workout History Response: $body');
        final model = WorkoutHistoryModel.fromJson(body);
        return Success(model);
      } catch (e, stack) {
        debugPrint('WorkoutHistory Parse Error: $e');
        debugPrintStack(stackTrace: stack);
        return Failure(AppException.unknown());
      }
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (e) {
      return Failure(AppException.unknown());
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Map<String, dynamic> _extractMap(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body['data'] is Map<String, dynamic>) return body['data'];
      return body;
    }
    return {};
  }

  AppException _dioToApp(DioException e) {
    if (e.error is AppException) return e.error as AppException;
    return AppException.server(
      message: e.response?.data?['message'] as String? ?? e.message,
      statusCode: e.response?.statusCode,
    );
  }
}
