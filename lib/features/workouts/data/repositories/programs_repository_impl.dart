import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/program_entities.dart';
import '../../domain/repositories/programs_repository.dart';
import '../models/program_models.dart';

class ProgramsRepositoryImpl implements ProgramsRepository {
  final Dio _dio;

  ProgramsRepositoryImpl({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  // ── List Programs ─────────────────────────────────────────────────────────
  // POST programs/list.php
  // Payload: {category_code, difficulty_code, search, page, limit}

  @override
  Future<Result<ProgramsResultEntity>> getPrograms({
    int page = 1,
    int limit = 20,
    String? categoryCode,
    String? difficultyCode,
    String? search,
  }) async {
    try {
      final payload = <String, dynamic>{
        'page': page,
        'limit': limit,
        // Postman shows null for unused filters — send null so server
        // ignores them rather than omitting the key entirely.
        'category_code': categoryCode?.isEmpty == true ? null : categoryCode,
        'difficulty_code': difficultyCode?.isEmpty == true ? null : difficultyCode,
        'search': search ?? '',
      };

      final response = await _dio.post(
        ApiEndpoints.programsList,
        data: payload,
      );

      return Success(
          ProgramsResultModel.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Program Details ───────────────────────────────────────────────────────
  // POST programs/details.php  {program_id}

  @override
  Future<Result<ProgramDetailsEntity>> getProgramDetails(int programId) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.programDetails,
        data: {'program_id': programId},
      );
      
      final rawData = response.data as Map<String, dynamic>;
      final dataObj = rawData['data'] is Map ? rawData['data'] as Map<String, dynamic> : rawData;
      final currentDay = dataObj['current_day'] as Map<String, dynamic>?;
      
      debugPrint(
        'Program Details API:\n'
        '  current_day.status = ${currentDay?['status']}\n'
        '  current_day.completion_percentage = ${currentDay?['completion_percentage']}\n'
        '  primary_action = ${dataObj['primary_action']}'
      );

      return Success(ProgramDetailsModel.fromJson(rawData));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Enroll Program ────────────────────────────────────────────────────────
  // POST programs/enroll.php  {program_id[, make_primary]}
  // Returns the full details response so the caller can extract
  // user_program_id and user_program_day_id as separate fields.

  @override
  Future<Result<ProgramDetailsEntity>> enrollProgram(
    int programId, {
    bool makePrimary = false,
  }) async {
    try {
      final payload = <String, dynamic>{
        'program_id': programId,
        'make_primary': makePrimary, // Explicitly send false if not set
      };

      final response = await _dio.post(
        ApiEndpoints.programEnroll,
        data: payload,
      );
      return Success(ProgramDetailsModel.fromJson(
          response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Pause Program ─────────────────────────────────────────────────────────
  // POST programs/pause.php  {user_program_id, pause_reason, pause_until}

  @override
  Future<Result<void>> pauseProgram(
    int userProgramId, {
    String? pauseReason,
    String? pauseUntil,
  }) async {
    try {
      final payload = <String, dynamic>{
        'user_program_id': userProgramId,
        'pause_reason': pauseReason ?? '',
        'pause_until': pauseUntil ?? '',
      };

      await _dio.post(ApiEndpoints.programPause, data: payload);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Resume Program ────────────────────────────────────────────────────────
  // POST programs/resume.php  {user_program_id}

  @override
  Future<Result<void>> resumeProgram(int userProgramId) async {
    try {
      await _dio.post(
        ApiEndpoints.programResume,
        data: {'user_program_id': userProgramId},
      );
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Unenroll Program ──────────────────────────────────────────────────────
  // POST programs/unenroll.php  {user_program_id, unenroll_reason[, notes]}

  @override
  Future<Result<void>> unenrollProgram(
    int userProgramId, {
    String? unenrollReason,
    String? notes,
  }) async {
    try {
      final payload = <String, dynamic>{
        'user_program_id': userProgramId,
        'unenroll_reason': unenrollReason ?? '',
        'notes': notes ?? '',
      };

      await _dio.post(ApiEndpoints.programUnenroll, data: payload);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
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
