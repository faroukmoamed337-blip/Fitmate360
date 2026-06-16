import 'package:equatable/equatable.dart';

class WorkoutHistoryEntity extends Equatable {
  final List<WorkoutHistoryItemEntity> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;

  const WorkoutHistoryEntity({
    required this.items,
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalItems = 0,
  });

  @override
  List<Object?> get props => [items, currentPage, totalPages, totalItems];
}

class WorkoutHistoryItemEntity extends Equatable {
  final int id;
  final String workoutTitle;
  final String programTitle;
  final String completionDate;
  final int durationMins;
  final int calories;
  final int completedExercises;
  final int totalExercises;
  final String status;
  final String difficultyLabel;
  final String? imageUrl;
  final int? userRating;
  final int? originalUserWorkoutId;
  final String? completedAt;
  final String? partialCompletedAt;
  final String? skippedAt;
  final String? abandonedAt;

  const WorkoutHistoryItemEntity({
    required this.id,
    required this.workoutTitle,
    required this.programTitle,
    required this.completionDate,
    required this.durationMins,
    required this.calories,
    required this.completedExercises,
    required this.totalExercises,
    required this.status,
    required this.difficultyLabel,
    this.imageUrl,
    this.userRating,
    this.originalUserWorkoutId,
    this.completedAt,
    this.partialCompletedAt,
    this.skippedAt,
    this.abandonedAt,
  });

  @override
  List<Object?> get props => [
        id,
        workoutTitle,
        programTitle,
        completionDate,
        durationMins,
        calories,
        completedExercises,
        totalExercises,
        status,
        difficultyLabel,
        imageUrl,
        userRating,
        originalUserWorkoutId,
        completedAt,
        partialCompletedAt,
        skippedAt,
        abandonedAt,
      ];
}
