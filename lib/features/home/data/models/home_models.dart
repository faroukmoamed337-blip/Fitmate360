import '../../domain/entities/home_entities.dart';

Map<String, dynamic>? _asMap(dynamic v) => v is Map<String, dynamic> ? v : null;

int _asInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

double _asDouble(dynamic v, [double fallback = 0.0]) {
  if (v == null) return fallback;
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

class HomeDataModel extends HomeDataEntity {
  const HomeDataModel({
    required super.user,
    required super.progressOverview,
    required super.todaySummary,
    super.todayWorkout,
    super.dailyChallenge,
    required super.activePrograms,
    required super.activityFeed,
    super.dailyTip,
  });

  factory HomeDataModel.fromJson(Map<String, dynamic> j) {
    final data = _asMap(j['data']) ?? j;

    final userJson = _asMap(data['user']) ?? {};
    final progressJson = _asMap(data['progress_overview']) ?? {};
    final summaryJson = _asMap(data['today_summary']) ?? {};
    final workoutJson = _asMap(data['todays_workout']);
    final challengeJson = _asMap(data['daily_challenge']);
    
    final programsList = data['active_programs'] as List<dynamic>? ?? [];
    final activePrograms = programsList
        .map((e) => ActiveProgramModel.fromJson(_asMap(e) ?? {}))
        .toList();

    final feedList = data['activity_feed'] as List<dynamic>? ?? [];
    final activityFeed = feedList
        .map((e) => ActivityFeedModel.fromJson(_asMap(e) ?? {}))
        .toList();

    final tipJson = _asMap(data['daily_tip']);

    return HomeDataModel(
      user: HomeUserModel.fromJson(userJson),
      progressOverview: ProgressOverviewModel.fromJson(progressJson),
      todaySummary: TodaySummaryModel.fromJson(summaryJson),
      todayWorkout: workoutJson != null ? HomeWorkoutModel.fromJson(workoutJson) : null,
      dailyChallenge: challengeJson != null ? DailyChallengeModel.fromJson(challengeJson) : null,
      activePrograms: activePrograms,
      activityFeed: activityFeed,
      dailyTip: tipJson != null ? DailyTipModel.fromJson(tipJson) : null,
    );
  }
}

class HomeUserModel extends HomeUserEntity {
  const HomeUserModel({
    required super.fullName,
    required super.welcomeName,
    super.profilePhotoUrl,
  });

  factory HomeUserModel.fromJson(Map<String, dynamic> json) {
    return HomeUserModel(
      fullName: json['fullname'] as String? ?? 'User',
      welcomeName: json['welcome_name'] as String? ?? 'User',
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }
}

class ProgressOverviewModel extends ProgressOverviewEntity {
  const ProgressOverviewModel({
    required super.streakDays,
    required super.currentWeight,
    required super.targetWeight,
    super.bmi,
  });

  factory ProgressOverviewModel.fromJson(Map<String, dynamic> json) {
    return ProgressOverviewModel(
      streakDays: _asInt(json['streak_days']),
      currentWeight: _asDouble(json['current_weight']),
      targetWeight: _asDouble(json['target_weight']),
      bmi: json['bmi'] != null ? _asDouble(json['bmi']) : null,
    );
  }
}

class MetricModel extends MetricEntity {
  const MetricModel({required super.value, required super.target});

  factory MetricModel.fromJson(Map<String, dynamic> json) {
    return MetricModel(
      value: _asDouble(json['value']),
      target: _asDouble(json['target']),
    );
  }
}

class TodaySummaryModel extends TodaySummaryEntity {
  const TodaySummaryModel({
    required super.steps,
    required super.calories,
    required super.water,
    required super.sleep,
    required super.minutesTracked,
    required super.workoutsCompleted,
    required super.pointsEarned,
  });

  factory TodaySummaryModel.fromJson(Map<String, dynamic> json) {
    return TodaySummaryModel(
      steps: MetricModel.fromJson(_asMap(json['steps']) ?? {}),
      calories: MetricModel.fromJson(_asMap(json['calories']) ?? {}),
      water: MetricModel.fromJson(_asMap(json['water']) ?? {}),
      sleep: MetricModel(
        value: _asDouble(_asMap(json['sleep'])?['value_mins']),
        target: _asDouble(_asMap(json['sleep'])?['target_mins']),
      ),
      minutesTracked: MetricModel.fromJson(_asMap(json['minutes_tracked']) ?? {}),
      workoutsCompleted: _asInt(json['workouts_completed']),
      pointsEarned: _asInt(json['points_earned']),
    );
  }
}

class HomeWorkoutModel extends HomeWorkoutEntity {
  const HomeWorkoutModel({
    required super.id,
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
  });

  factory HomeWorkoutModel.fromJson(Map<String, dynamic> json) {
    return HomeWorkoutModel(
      id: _asInt(json['id']),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      difficultyLabel: json['difficulty_label'] as String? ?? '',
      durationMins: _asInt(json['duration_mins']),
      calories: _asInt(json['calories']),
      totalExercises: _asInt(json['total_exercises']),
      completedExercises: _asInt(json['completed_exercises']),
      completionPercentage: _asInt(json['completion_percentage']),
      imageUrl: json['image_url'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      userProgramDayId: _asInt(json['user_program_day_id']),
    );
  }
}

class DailyChallengeModel extends DailyChallengeEntity {
  const DailyChallengeModel({
    required super.title,
    required super.description,
    required super.currentValue,
    required super.targetValue,
    required super.progressPercentage,
    required super.pointsReward,
    required super.actionLabel,
    required super.status,
  });

  factory DailyChallengeModel.fromJson(Map<String, dynamic> json) {
    return DailyChallengeModel(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      currentValue: _asDouble(json['current_value']),
      targetValue: _asDouble(json['target_value']),
      progressPercentage: _asInt(json['progress_percentage']),
      pointsReward: _asInt(json['points_reward']),
      actionLabel: json['action_label'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );
  }
}

class ActiveProgramModel extends ActiveProgramEntity {
  const ActiveProgramModel({
    required super.id,
    required super.title,
    required super.description,
    required super.categoryLabel,
    required super.difficultyLabel,
    required super.progressPercentage,
    required super.completedWorkouts,
    required super.totalWorkouts,
    required super.currentDayStatus,
    required super.imageUrl,
    super.userProgramDayId,
  });

  factory ActiveProgramModel.fromJson(Map<String, dynamic> json) {
    return ActiveProgramModel(
      id: _asInt(json['id']),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      categoryLabel: json['category_label'] as String? ?? '',
      difficultyLabel: json['difficulty_label'] as String? ?? '',
      progressPercentage: _asInt(json['progress_percentage']),
      completedWorkouts: _asInt(json['completed_workouts']),
      totalWorkouts: _asInt(json['total_workouts']),
      currentDayStatus: _asMap(json['current_day'])?['status'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      userProgramDayId: _asInt(_asMap(json['current_day'])?['id']) > 0 
          ? _asInt(_asMap(json['current_day'])?['id']) 
          : _asInt(_asMap(json['current_day'])?['user_program_day_id']),
    );
  }
}

class ActivityFeedModel extends ActivityFeedEntity {
  const ActivityFeedModel({
    required super.title,
    required super.subtitle,
    required super.createdAt,
    super.imageUrl,
    required super.valueObject,
  });

  factory ActivityFeedModel.fromJson(Map<String, dynamic> json) {
    return ActivityFeedModel(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      valueObject: _asMap(json['value']) ?? {},
    );
  }
}

class DailyTipModel extends DailyTipEntity {
  const DailyTipModel({
    required super.id,
    required super.title,
    required super.content,
    super.imageUrl,
  });

  factory DailyTipModel.fromJson(Map<String, dynamic> json) {
    return DailyTipModel(
      id: _asInt(json['id']),
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
    );
  }
}
