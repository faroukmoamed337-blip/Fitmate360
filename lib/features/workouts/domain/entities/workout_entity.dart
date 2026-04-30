import 'package:equatable/equatable.dart';

class WorkoutEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final int durationMinutes;
  final int estimatedCalories;
  final String difficulty; // beginner | intermediate | advanced
  final String? thumbnailUrl;
  final List<ExerciseEntity> exercises;
  final bool isFavorite;

  const WorkoutEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.difficulty,
    this.thumbnailUrl,
    required this.exercises,
    this.isFavorite = false,
  });

  @override
  List<Object?> get props => [id, title, category, difficulty];
}

class ExerciseEntity extends Equatable {
  final String id;
  final String name;
  final String muscleGroup;
  final int sets;
  final int reps;
  final int? durationSeconds;
  final String? videoUrl;
  final String? instructions;

  const ExerciseEntity({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.sets,
    required this.reps,
    this.durationSeconds,
    this.videoUrl,
    this.instructions,
  });

  @override
  List<Object?> get props => [id, name, muscleGroup];
}
