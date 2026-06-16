import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/lookup_entities.dart';
import '../../domain/repositories/lookup_repository.dart';

class LookupRepositoryImpl implements LookupRepository {
  final Dio _dio;

  LookupRepositoryImpl({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Fetches the complete dictionary with group_name: "all".
  /// POST /lookup/dictionary.php  {"group_name": "all"}
  @override
  Future<Result<DictionaryEntity>> getDictionary() async {
    return _fetchGroup('all');
  }

  /// Fetches a single named group.
  /// POST /lookup/dictionary.php  {"group_name": "<groupName>"}
  @override
  Future<Result<DictionaryEntity>> getDictionaryGroup(String groupName) async {
    return _fetchGroup(groupName);
  }

  // ── Internal ───────────────────────────────────────────────────────────────

  Future<Result<DictionaryEntity>> _fetchGroup(String groupName) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.dictionary,
        data: {'group_name': groupName},
      );

      // The API may return data under a 'data' key or directly at root.
      final raw = response.data is Map<String, dynamic>
          ? (response.data as Map<String, dynamic>)['data'] ??
              response.data as Map<String, dynamic>
          : <String, dynamic>{};

      final data = raw as Map<String, dynamic>;

      return Success(_parseAll(data));
    } on DioException catch (e) {
      return Failure(_dioToApp(e));
    } catch (_) {
      return const Failure(AppException.unknown());
    }
  }

  // ── Parsing ────────────────────────────────────────────────────────────────

  DictionaryEntity _parseAll(Map<String, dynamic> data) {
    return DictionaryEntity(
      // Onboarding / Auth
      categories:  _parseItems(data['categories']),
      difficulties: _parseItems(data['difficulties']),
      goals:       _parseItems(data['goals'] ?? data['primary_fitness_goals']),
      fitnessLevels: _parseItems(data['fitness_levels'] ?? data['experience_levels']),
      activityLevels: _parseItems(data['activity_levels'] ?? data['current_activity_levels']),
      bodyTypes:   _parseItems(data['body_types']),
      injuries:    _parseItems(data['injuries'] ?? data['injuries_or_limitations']),
      genders:     _parseItems(data['genders'] ?? data['gender']),
      workoutTypes: _parseItems(data['workout_types'] ?? data['preferred_workout_types']),

      // Measurement
      weightUnits: _parseItems(data['weight_units'] ?? data['current_weight_unit']),
      heightUnits: _parseItems(data['height_units'] ?? data['height_unit']),
      durations:   _parseItems(data['durations'] ?? data['workout_duration_preferences'] ?? data['workout_durations']),
      times:       _parseItems(data['times'] ?? data['preferred_workout_times'] ?? data['workout_times']),
      equipment:   _parseItems(data['equipment'] ?? data['available_equipment']),
      locations:   _parseItems(data['locations'] ?? data['workout_locations']),

      // Program lifecycle
      programSources:        _parseItems(data['program_source']),
      programPauseReasons:   _parseItems(data['program_pause_reason']),
      programUnenrollReasons:_parseItems(data['program_unenroll_reason']),

      // Workout player
      workoutPlayerActions:         _parseItems(data['workout_player_action']),
      programDetailsPrimaryActions: _parseItems(data['program_details_primary_action']),
      generatedProgramActions:      _parseItems(data['generated_program_action']),
      workoutDifficultyFeedbacks:   _parseItems(data['workout_difficulty_feedback']),
      skipReasons:                  _parseItems(data['skip_reason']),
    );
  }

  List<LookupItemEntity> _parseItems(dynamic items) {
    if (items is! List) return [];
    return items
        .map((i) {
          if (i is! Map<String, dynamic>) return null;
          // Prioritize 'id' so that int.tryParse(code) yields the numeric ID
          final code = (i['id'] ?? i['code'] ?? i['def_code'] ?? '').toString();
          final label = (i['label'] ?? i['name'] ?? '').toString();
          return LookupItemEntity(code: code, label: label);
        })
        .whereType<LookupItemEntity>()
        .toList();
  }

  AppException _dioToApp(DioException e) {
    if (e.error is AppException) return e.error as AppException;
    final data = e.response?.data;
    return AppException.server(
      message: (data is Map ? data['message'] as String? : null) ?? e.message,
      statusCode: e.response?.statusCode,
      errorCode: data is Map ? (data['error_code'] ?? data['code']) as String? : null,
    );
  }
}
