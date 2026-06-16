import 'package:equatable/equatable.dart';

class WorkoutsDataEntity extends Equatable {
  final List<CurrentProgramEntity> currentPrograms;
  final TodaysWorkoutEntity? todaysWorkout;
  final WorkoutStreakEntity? workoutStreak;
  final SelectedDaySummaryEntity? selectedDaySummary;
  final BodyProgressEntity? bodyProgress;
  final WorkoutDailyTipEntity? dailyTip;
  final List<CompletedWorkoutEntity> completedWorkouts;

  const WorkoutsDataEntity({
    required this.currentPrograms,
    this.todaysWorkout,
    this.workoutStreak,
    this.selectedDaySummary,
    this.bodyProgress,
    this.dailyTip,
    required this.completedWorkouts,
  });

  @override
  List<Object?> get props => [
        currentPrograms,
        todaysWorkout,
        workoutStreak,
        selectedDaySummary,
        bodyProgress,
        dailyTip,
        completedWorkouts,
      ];
}

class CurrentProgramEntity extends Equatable {
  final int userProgramId;
  final int programId;
  final String title;
  final String description;
  final String categoryLabel;
  final String difficultyLabel;
  final int progressPercentage;
  final int completedWorkouts;
  final int totalWorkouts;
  final String imageUrl;
  final String currentDayStatus;
  final int durationMinsAvg;
  final int caloriesPerWorkoutAvg;
  final int? userProgramDayId;

  const CurrentProgramEntity({
    required this.userProgramId,
    required this.programId,
    required this.title,
    required this.description,
    required this.categoryLabel,
    required this.difficultyLabel,
    required this.progressPercentage,
    required this.completedWorkouts,
    required this.totalWorkouts,
    required this.imageUrl,
    required this.currentDayStatus,
    required this.durationMinsAvg,
    required this.caloriesPerWorkoutAvg,
    this.userProgramDayId,
  });

  @override
  List<Object?> get props => [
        userProgramId,
        programId,
        title,
        description,
        categoryLabel,
        difficultyLabel,
        progressPercentage,
        completedWorkouts,
        totalWorkouts,
        imageUrl,
        currentDayStatus,
        durationMinsAvg,
        caloriesPerWorkoutAvg,
        userProgramDayId,
      ];
}

class TodaysWorkoutEntity extends Equatable {
  final int userWorkoutId;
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
  final int? workoutId;

  const TodaysWorkoutEntity({
    required this.userWorkoutId,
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
    this.workoutId,
  });

  @override
  List<Object?> get props => [
        userWorkoutId,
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
        workoutId,
      ];
}

class WorkoutStreakEntity extends Equatable {
  final int currentStreakDays;
  final int longestStreakDays;
  final String lastWorkoutDate;

  const WorkoutStreakEntity({
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.lastWorkoutDate,
  });

  @override
  List<Object?> get props => [currentStreakDays, longestStreakDays, lastWorkoutDate];
}

class SelectedDaySummaryEntity extends Equatable {
  final int workoutCount;
  final int completedCount;
  final double caloriesBurned;
  final int pointsEarned;
  final int durationSpentMins;

  const SelectedDaySummaryEntity({
    required this.workoutCount,
    required this.completedCount,
    required this.caloriesBurned,
    required this.pointsEarned,
    required this.durationSpentMins,
  });

  @override
  List<Object?> get props => [workoutCount, completedCount, caloriesBurned, pointsEarned, durationSpentMins];
}

class BodyProgressEntity extends Equatable {
  final double weight;
  final String weightUnit;
  final double bmi;
  final String progressDate;

  const BodyProgressEntity({
    required this.weight,
    required this.weightUnit,
    required this.bmi,
    required this.progressDate,
  });

  @override
  List<Object?> get props => [weight, weightUnit, bmi, progressDate];
}

class WorkoutDailyTipEntity extends Equatable {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;

  const WorkoutDailyTipEntity({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, title, content, imageUrl];
}

class CompletedWorkoutEntity extends Equatable {
  final int userWorkoutId;
  final String title;
  final int durationMins;
  final int calories;
  final String completedAt;
  final String imageUrl;

  const CompletedWorkoutEntity({
    required this.userWorkoutId,
    required this.title,
    required this.durationMins,
    required this.calories,
    required this.completedAt,
    required this.imageUrl,
  });

  @override
  List<Object?> get props => [userWorkoutId, title, durationMins, calories, completedAt, imageUrl];
}

class CalendarDayEntity extends Equatable {
  final String date;
  final bool isCompleted;

  const CalendarDayEntity({
    required this.date,
    required this.isCompleted,
  });

  @override
  List<Object?> get props => [date, isCompleted];
}
