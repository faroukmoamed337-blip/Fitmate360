import 'package:equatable/equatable.dart';

class HomeDataEntity extends Equatable {
  final HomeUserEntity user;
  final ProgressOverviewEntity progressOverview;
  final TodaySummaryEntity todaySummary;
  final HomeWorkoutEntity? todayWorkout;
  final DailyChallengeEntity? dailyChallenge;
  final List<ActiveProgramEntity> activePrograms;
  final List<ActivityFeedEntity> activityFeed;
  final DailyTipEntity? dailyTip;

  const HomeDataEntity({
    required this.user,
    required this.progressOverview,
    required this.todaySummary,
    this.todayWorkout,
    this.dailyChallenge,
    required this.activePrograms,
    required this.activityFeed,
    this.dailyTip,
  });

  @override
  List<Object?> get props => [
        user,
        progressOverview,
        todaySummary,
        todayWorkout,
        dailyChallenge,
        activePrograms,
        activityFeed,
        dailyTip,
      ];
}

class HomeUserEntity extends Equatable {
  final String fullName;
  final String welcomeName;
  final String? profilePhotoUrl;

  const HomeUserEntity({
    required this.fullName,
    required this.welcomeName,
    this.profilePhotoUrl,
  });

  @override
  List<Object?> get props => [fullName, welcomeName, profilePhotoUrl];
}

class ProgressOverviewEntity extends Equatable {
  final int streakDays;
  final double currentWeight;
  final double targetWeight;
  final double? bmi;

  const ProgressOverviewEntity({
    required this.streakDays,
    required this.currentWeight,
    required this.targetWeight,
    this.bmi,
  });

  @override
  List<Object?> get props => [streakDays, currentWeight, targetWeight, bmi];
}

class MetricEntity extends Equatable {
  final double value;
  final double target;

  const MetricEntity({required this.value, required this.target});

  @override
  List<Object?> get props => [value, target];
}

class TodaySummaryEntity extends Equatable {
  final MetricEntity steps;
  final MetricEntity calories;
  final MetricEntity water;
  final MetricEntity sleep;
  final MetricEntity minutesTracked;
  final int workoutsCompleted;
  final int pointsEarned;

  const TodaySummaryEntity({
    required this.steps,
    required this.calories,
    required this.water,
    required this.sleep,
    required this.minutesTracked,
    required this.workoutsCompleted,
    required this.pointsEarned,
  });

  @override
  List<Object?> get props => [
        steps,
        calories,
        water,
        sleep,
        minutesTracked,
        workoutsCompleted,
        pointsEarned,
      ];
}

class HomeWorkoutEntity extends Equatable {
  final int id;
  final String title;
  final String description;
  final String difficultyLabel;
  final int durationMins;
  final int calories;
  final int totalExercises;
  final int completedExercises;
  final int completionPercentage;
  final String imageUrl;
  final String status;
  final int? userProgramDayId;

  const HomeWorkoutEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.difficultyLabel,
    required this.durationMins,
    required this.calories,
    required this.totalExercises,
    required this.completedExercises,
    required this.completionPercentage,
    required this.imageUrl,
    required this.status,
    this.userProgramDayId,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        difficultyLabel,
        durationMins,
        calories,
        totalExercises,
        completedExercises,
        completionPercentage,
        imageUrl,
        status,
        userProgramDayId,
      ];
}

class DailyChallengeEntity extends Equatable {
  final String title;
  final String description;
  final double currentValue;
  final double targetValue;
  final int progressPercentage;
  final int pointsReward;
  final String actionLabel;
  final String status;

  const DailyChallengeEntity({
    required this.title,
    required this.description,
    required this.currentValue,
    required this.targetValue,
    required this.progressPercentage,
    required this.pointsReward,
    required this.actionLabel,
    required this.status,
  });

  @override
  List<Object?> get props => [
        title,
        description,
        currentValue,
        targetValue,
        progressPercentage,
        pointsReward,
        actionLabel,
        status,
      ];
}

class ActiveProgramEntity extends Equatable {
  final int id;
  final String title;
  final String description;
  final String categoryLabel;
  final String difficultyLabel;
  final int progressPercentage;
  final int completedWorkouts;
  final int totalWorkouts;
  final String currentDayStatus;
  final String imageUrl;
  final int? userProgramDayId;

  const ActiveProgramEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryLabel,
    required this.difficultyLabel,
    required this.progressPercentage,
    required this.completedWorkouts,
    required this.totalWorkouts,
    required this.currentDayStatus,
    required this.imageUrl,
    this.userProgramDayId,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        categoryLabel,
        difficultyLabel,
        progressPercentage,
        completedWorkouts,
        totalWorkouts,
        currentDayStatus,
        imageUrl,
        userProgramDayId,
      ];
}

class ActivityFeedEntity extends Equatable {
  final String title;
  final String subtitle;
  final String createdAt;
  final String? imageUrl;
  final Map<String, dynamic> valueObject;

  const ActivityFeedEntity({
    required this.title,
    required this.subtitle,
    required this.createdAt,
    this.imageUrl,
    required this.valueObject,
  });

  @override
  List<Object?> get props => [title, subtitle, createdAt, imageUrl, valueObject];
}

class DailyTipEntity extends Equatable {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;

  const DailyTipEntity({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, title, content, imageUrl];
}
