import '../../../../core/errors/result.dart';
import '../entities/workout_dashboard_entities.dart';
import '../entities/workout_history_entity.dart';

/// Dashboard-specific contract. The legacy [WorkoutRepository] is kept
/// unchanged; this one covers all dashboard APIs.
abstract interface class WorkoutDashboardRepository {
  Future<Result<WorkoutsDataEntity>> getWorkoutsDashboard([String? date]);
  Future<Result<WorkoutHistoryEntity>> getWorkoutHistory({int page = 1, int limit = 15});
}
