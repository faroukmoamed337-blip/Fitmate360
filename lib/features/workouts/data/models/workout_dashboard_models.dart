import '../../domain/entities/workout_dashboard_entities.dart';

Map<String, dynamic>? _asMap(dynamic v) => v is Map<String, dynamic> ? v : null;

int _asInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

int? _asNullableInt(dynamic v) {
  if (v == null) return null;
  int? val;
  if (v is int) val = v;
  else if (v is double) val = v.toInt();
  else if (v is String) val = int.tryParse(v);
  
  if (val == null || val == 0) return null;
  return val;
}

double _asDouble(dynamic v, [double fallback = 0.0]) {
  if (v == null) return fallback;
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

class WorkoutsDataModel extends WorkoutsDataEntity {
  const WorkoutsDataModel({
    required super.currentPrograms,
    super.todaysWorkout,
    super.workoutStreak,
    super.selectedDaySummary,
    super.bodyProgress,
    super.dailyTip,
    required super.completedWorkouts,
  });

  factory WorkoutsDataModel.fromJson(Map<String, dynamic> j) {
    final data = _asMap(j['data']) ?? j;

    final programsList = _asMap(data['current_programs'])?['items'] as List<dynamic>? ?? [];
    final currentPrograms = programsList.map((e) => CurrentProgramModel.fromJson(_asMap(e) ?? {})).toList();

    final todaysWorkoutJson = _asMap(_asMap(data['todays_workout'])?['data']);
    final streakJson = _asMap(data['workout_streak']);
    final summaryJson = _asMap(data['selected_day_summary']);
    final progressJson = _asMap(_asMap(_asMap(data['body_progress'])?['data'])?['latest']);
    final tipJson = _asMap(_asMap(data['daily_tip'])?['data']);

    final completedList = _asMap(data['workouts_completed'])?['items'] as List<dynamic>? ?? [];
    final completedWorkouts = completedList.map((e) => CompletedWorkoutModel.fromJson(_asMap(e) ?? {})).toList();

    return WorkoutsDataModel(
      currentPrograms: currentPrograms,
      todaysWorkout: todaysWorkoutJson != null ? TodaysWorkoutModel.fromJson(todaysWorkoutJson) : null,
      workoutStreak: streakJson != null ? WorkoutStreakModel.fromJson(streakJson) : null,
      selectedDaySummary: summaryJson != null ? SelectedDaySummaryModel.fromJson(summaryJson) : null,
      bodyProgress: progressJson != null ? BodyProgressModel.fromJson(progressJson) : null,
      dailyTip: tipJson != null ? WorkoutDailyTipModel.fromJson(tipJson) : null,
      completedWorkouts: completedWorkouts,
    );
  }
}

class CurrentProgramModel extends CurrentProgramEntity {
  const CurrentProgramModel({
    required super.userProgramId,
    required super.programId,
    required super.title,
    required super.description,
    required super.categoryLabel,
    required super.difficultyLabel,
    required super.progressPercentage,
    required super.completedWorkouts,
    required super.totalWorkouts,
    required super.imageUrl,
    required super.currentDayStatus,
    required super.durationMinsAvg,
    required super.caloriesPerWorkoutAvg,
    super.userProgramDayId,
  });

  factory CurrentProgramModel.fromJson(Map<String, dynamic> j) {
    final dayMap = _asMap(j['current_day']);
    final dayId = dayMap != null ? (_asNullableInt(dayMap['id']) ?? _asNullableInt(dayMap['user_program_day_id'])) : null;
    return CurrentProgramModel(
      userProgramId: _asInt(j['user_program_id']),
      programId: _asInt(j['program_id']),
      title: j['title'] as String? ?? '',
      description: j['description'] as String? ?? '',
      categoryLabel: j['category_label'] as String? ?? '',
      difficultyLabel: j['difficulty_label'] as String? ?? '',
      progressPercentage: _asInt(j['progress_percentage']),
      completedWorkouts: _asInt(j['completed_workouts']),
      totalWorkouts: _asInt(j['total_workouts']),
      imageUrl: j['image_url'] as String? ?? '',
      currentDayStatus: dayMap?['status'] as String? ?? '',
      durationMinsAvg: _asInt(j['duration_mins_avg']),
      caloriesPerWorkoutAvg: _asInt(j['calories_per_workout_avg']),
      userProgramDayId: dayId,
    );
  }
}

class TodaysWorkoutModel extends TodaysWorkoutEntity {
  const TodaysWorkoutModel({
    required super.userWorkoutId,
    required super.title,
    required super.description,
    required super.difficultyLabel,
    required super.durationMins,
    required super.calories,
    required super.totalExercises,
    required super.completedExercises,
    required super.completionPercentage,
    required super.imageUrl,
    required super.status,
    super.userProgramDayId,
    super.workoutId,
  });

  factory TodaysWorkoutModel.fromJson(Map<String, dynamic> j) {
    return TodaysWorkoutModel(
      userWorkoutId: _asInt(j['user_workout_id']),
      title: j['title'] as String? ?? '',
      description: j['description'] as String? ?? '',
      difficultyLabel: j['difficulty_label'] as String? ?? '',
      durationMins: _asInt(j['duration_mins']),
      calories: _asInt(j['calories']),
      totalExercises: _asInt(j['total_exercises']),
      completedExercises: _asInt(j['completed_exercises']),
      completionPercentage: _asInt(j['completion_percentage']),
      imageUrl: j['image_url'] as String? ?? '',
      status: j['status'] as String? ?? '',
      userProgramDayId: _asNullableInt(j['user_program_day_id']),
      workoutId: _asNullableInt(j['workout_id']),
    );
  }
}

class WorkoutStreakModel extends WorkoutStreakEntity {
  const WorkoutStreakModel({
    required super.currentStreakDays,
    required super.longestStreakDays,
    required super.lastWorkoutDate,
  });

  factory WorkoutStreakModel.fromJson(Map<String, dynamic> j) {
    return WorkoutStreakModel(
      currentStreakDays: _asInt(j['current_streak_days']),
      longestStreakDays: _asInt(j['longest_streak_days']),
      lastWorkoutDate: j['last_workout_date'] as String? ?? '',
    );
  }
}

class SelectedDaySummaryModel extends SelectedDaySummaryEntity {
  const SelectedDaySummaryModel({
    required super.workoutCount,
    required super.completedCount,
    required super.caloriesBurned,
    required super.pointsEarned,
    required super.durationSpentMins,
  });

  factory SelectedDaySummaryModel.fromJson(Map<String, dynamic> j) {
    return SelectedDaySummaryModel(
      workoutCount: _asInt(j['workout_count']),
      completedCount: _asInt(j['completed_count']),
      caloriesBurned: _asDouble(j['calories_burned']),
      pointsEarned: _asInt(j['points_earned']),
      durationSpentMins: _asInt(j['duration_spent_mins']),
    );
  }
}

class BodyProgressModel extends BodyProgressEntity {
  const BodyProgressModel({
    required super.weight,
    required super.weightUnit,
    required super.bmi,
    required super.progressDate,
  });

  factory BodyProgressModel.fromJson(Map<String, dynamic> j) {
    return BodyProgressModel(
      weight: _asDouble(j['weight']),
      weightUnit: j['weight_unit'] as String? ?? '',
      bmi: _asDouble(j['bmi']),
      progressDate: j['progress_date'] as String? ?? '',
    );
  }
}

class WorkoutDailyTipModel extends WorkoutDailyTipEntity {
  const WorkoutDailyTipModel({
    required super.id,
    required super.title,
    required super.content,
    super.imageUrl,
  });

  factory WorkoutDailyTipModel.fromJson(Map<String, dynamic> j) {
    return WorkoutDailyTipModel(
      id: _asInt(j['id']),
      title: j['title'] as String? ?? '',
      content: j['content'] as String? ?? '',
      imageUrl: j['image_url'] as String?,
    );
  }
}

class CompletedWorkoutModel extends CompletedWorkoutEntity {
  const CompletedWorkoutModel({
    required super.userWorkoutId,
    required super.title,
    required super.durationMins,
    required super.calories,
    required super.completedAt,
    required super.imageUrl,
  });

  factory CompletedWorkoutModel.fromJson(Map<String, dynamic> j) {
    return CompletedWorkoutModel(
      userWorkoutId: _asInt(j['user_workout_id']),
      title: j['title'] as String? ?? '',
      durationMins: _asInt(j['duration_mins']),
      calories: _asInt(j['calories']),
      completedAt: j['completed_at'] as String? ?? '',
      imageUrl: j['image_url'] as String? ?? '',
    );
  }
}
