import '../../../../core/errors/result.dart';
import '../entities/workout_entity.dart';

abstract interface class WorkoutRepository {
  Future<Result<List<WorkoutEntity>>> getWorkouts({
    int page = 1,
    String? category,
    String? difficulty,
    String? searchQuery,
  });

  Future<Result<WorkoutEntity>> getWorkoutById(String id);

  Future<Result<List<WorkoutEntity>>> getFavorites();

  Future<Result<void>> toggleFavorite(String workoutId);

  Future<Result<List<String>>> getCategories();
}
