import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/repositories/workout_repository.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  final Dio _dio;

  WorkoutRepositoryImpl({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  @override
  Future<Result<List<WorkoutEntity>>> getWorkouts({
    int page = 1,
    String? category,
    String? difficulty,
    String? searchQuery,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.workouts,
        queryParameters: {
          'page': page,
          if (category != null) 'category': category,
          if (difficulty != null) 'difficulty': difficulty,
          if (searchQuery != null) 'q': searchQuery,
        },
      );
      final list = (response.data['data'] as List)
          .map((e) => _workoutFromJson(e as Map<String, dynamic>))
          .toList();
      return Success(list);
    } on DioException catch (e) {
      return Failure(e.error is AppException
          ? e.error as AppException
          : AppException.server(message: e.message));
    }
  }

  @override
  Future<Result<WorkoutEntity>> getWorkoutById(String id) async {
    try {
      final response = await _dio
          .get(ApiEndpoints.workoutDetail.replaceFirst('{id}', id));
      return Success(_workoutFromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Failure(AppException.server(message: e.message));
    }
  }

  @override
  Future<Result<List<WorkoutEntity>>> getFavorites() async {
    try {
      final response = await _dio.get(ApiEndpoints.favoriteWorkouts);
      final list = (response.data['data'] as List)
          .map((e) => _workoutFromJson(e as Map<String, dynamic>))
          .toList();
      return Success(list);
    } on DioException catch (e) {
      return Failure(AppException.server(message: e.message));
    }
  }

  @override
  Future<Result<void>> toggleFavorite(String workoutId) async {
    try {
      await _dio.post('${ApiEndpoints.favoriteWorkouts}/$workoutId');
      return const Success(null);
    } on DioException catch (e) {
      return Failure(AppException.server(message: e.message));
    }
  }

  @override
  Future<Result<List<String>>> getCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.workoutCategories);
      final cats = (response.data['data'] as List)
          .map((e) => e.toString())
          .toList();
      return Success(cats);
    } on DioException catch (e) {
      return Failure(AppException.server(message: e.message));
    }
  }

  // ── Mapper ────────────────────────────────────────────────────────────────────
  WorkoutEntity _workoutFromJson(Map<String, dynamic> j) => WorkoutEntity(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String? ?? '',
        category: j['category'] as String,
        durationMinutes: j['duration_minutes'] as int,
        estimatedCalories: j['estimated_calories'] as int,
        difficulty: j['difficulty'] as String,
        thumbnailUrl: j['thumbnail_url'] as String?,
        isFavorite: j['is_favorite'] as bool? ?? false,
        exercises: ((j['exercises'] ?? []) as List)
            .map((e) => _exerciseFromJson(e as Map<String, dynamic>))
            .toList(),
      );

  ExerciseEntity _exerciseFromJson(Map<String, dynamic> j) => ExerciseEntity(
        id: j['id'] as String,
        name: j['name'] as String,
        muscleGroup: j['muscle_group'] as String,
        sets: j['sets'] as int,
        reps: j['reps'] as int,
        durationSeconds: j['duration_seconds'] as int?,
        videoUrl: j['video_url'] as String?,
        instructions: j['instructions'] as String?,
      );
}
