import 'package:flutter/material.dart';
import '../../domain/entities/workout_history_entity.dart';

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

int? _asIntNullable(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

class WorkoutHistoryModel extends WorkoutHistoryEntity {
  const WorkoutHistoryModel({
    required super.items,
    super.currentPage,
    super.totalPages,
    super.totalItems,
  });

  factory WorkoutHistoryModel.fromJson(Map<String, dynamic> j) {
    final data = j['data'];
    Map<String, dynamic> pagination = {};
    List<dynamic> itemsRaw = [];

    if (data is Map<String, dynamic>) {
      if (data.containsKey('workouts')) {
        itemsRaw = data['workouts'] as List<dynamic>? ?? [];
        pagination = (data['pagination'] as Map<String, dynamic>?) ?? {};
      } else if (data.containsKey('items')) {
        itemsRaw = data['items'] as List<dynamic>? ?? [];
        pagination = (data['pagination'] as Map<String, dynamic>?) ?? {};
      } else {
        // Fallback: don't cast data if it's a Map. Try to find any list or default empty
        itemsRaw = [];
      }
    } else if (data is List) {
      itemsRaw = data;
    }

    final items = itemsRaw
        .whereType<Map<String, dynamic>>()
        .map((e) => WorkoutHistoryItemModel.fromJson(e))
        .toList();

    return WorkoutHistoryModel(
      items: items,
      currentPage: _asInt(pagination['current_page'], 1),
      totalPages: _asInt(pagination['total_pages'], 1),
      totalItems: _asInt(pagination['total_items'], items.length),
    );
  }
}

class WorkoutHistoryItemModel extends WorkoutHistoryItemEntity {
  const WorkoutHistoryItemModel({
    required super.id,
    required super.workoutTitle,
    required super.programTitle,
    required super.completionDate,
    required super.durationMins,
    required super.calories,
    required super.completedExercises,
    required super.totalExercises,
    required super.status,
    required super.difficultyLabel,
    super.imageUrl,
    super.userRating,
    super.originalUserWorkoutId,
    super.completedAt,
    super.partialCompletedAt,
    super.skippedAt,
    super.abandonedAt,
  });

  factory WorkoutHistoryItemModel.fromJson(Map<String, dynamic> j) {
    final durationMins = _asInt(j['duration_spent_mins'] ?? j['duration_mins'] ?? j['duration']);
    final completionDate = (j['completed_at'] ?? j['completion_date'] ?? j['date'] ?? j['created_at'] ?? '') as String;

    debugPrint(
      'History Item [fromJson]: '
      'id=${j['id'] ?? j['user_workout_id']}, '
      'durationSpentMins=${j['duration_spent_mins']}, '
      'completedAt=${j['completed_at']}, '
      'mappedDurationMins=$durationMins, '
      'mappedCompletionDate=$completionDate'
    );

    return WorkoutHistoryItemModel(
      id: _asInt(j['id'] ?? j['user_workout_id']),
      workoutTitle: (j['workout_title'] ?? j['title'] ?? '') as String,
      programTitle: (j['program_title'] ?? '') as String,
      completionDate: completionDate,
      durationMins: durationMins,
      calories: _asInt(j['calories'] ?? j['calories_burned']),
      completedExercises: _asInt(j['completed_exercises']),
      totalExercises: _asInt(j['total_exercises']),
      status: (j['status'] ?? '') as String,
      difficultyLabel: (j['difficulty_label'] ?? j['difficulty'] ?? '') as String,
      imageUrl: j['image_url'] as String?,
      userRating: _asIntNullable(j['user_rating']),
      originalUserWorkoutId: _asIntNullable(j['original_user_workout_id']),
      completedAt: j['completed_at'] as String?,
      partialCompletedAt: j['partial_completed_at'] as String?,
      skippedAt: j['skipped_at'] as String?,
      abandonedAt: j['abandoned_at'] as String?,
    );
  }
}
