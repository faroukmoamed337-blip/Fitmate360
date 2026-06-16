import 'package:equatable/equatable.dart';

// ── Single lookup item (code + label) ────────────────────────────────────────

class LookupItemEntity extends Equatable {
  final String code;
  final String label;

  const LookupItemEntity({
    required this.code,
    required this.label,
  });

  @override
  List<Object?> get props => [code, label];
}

// ── Full dictionary returned by POST /lookup/dictionary.php ──────────────────
// The backend accepts {"group_name": "<group>"} or {"def_code": "<code>"}.
// group_name values used in Sprint-1: all, onboarding, auth, measurement,
//   program, workout, home.

class DictionaryEntity extends Equatable {
  // ── Onboarding / Auth ───────────────────────────────────────────────────
  final List<LookupItemEntity> categories;
  final List<LookupItemEntity> difficulties;
  final List<LookupItemEntity> goals;
  final List<LookupItemEntity> fitnessLevels;
  final List<LookupItemEntity> activityLevels;
  final List<LookupItemEntity> bodyTypes;
  final List<LookupItemEntity> injuries;
  final List<LookupItemEntity> genders;
  final List<LookupItemEntity> workoutTypes;

  // ── Measurement ──────────────────────────────────────────────────────────
  final List<LookupItemEntity> weightUnits;
  final List<LookupItemEntity> heightUnits;
  final List<LookupItemEntity> durations;
  final List<LookupItemEntity> times;
  final List<LookupItemEntity> equipment;
  final List<LookupItemEntity> locations;

  // ── Program lifecycle ────────────────────────────────────────────────────
  final List<LookupItemEntity> programSources;
  final List<LookupItemEntity> programPauseReasons;
  final List<LookupItemEntity> programUnenrollReasons;

  // ── Workout player ───────────────────────────────────────────────────────
  final List<LookupItemEntity> workoutPlayerActions;
  final List<LookupItemEntity> programDetailsPrimaryActions;
  final List<LookupItemEntity> generatedProgramActions;
  final List<LookupItemEntity> workoutDifficultyFeedbacks;
  final List<LookupItemEntity> skipReasons;

  const DictionaryEntity({
    this.categories = const [],
    this.difficulties = const [],
    this.goals = const [],
    this.fitnessLevels = const [],
    this.activityLevels = const [],
    this.bodyTypes = const [],
    this.injuries = const [],
    this.genders = const [],
    this.workoutTypes = const [],
    this.weightUnits = const [],
    this.heightUnits = const [],
    this.durations = const [],
    this.times = const [],
    this.equipment = const [],
    this.locations = const [],
    this.programSources = const [],
    this.programPauseReasons = const [],
    this.programUnenrollReasons = const [],
    this.workoutPlayerActions = const [],
    this.programDetailsPrimaryActions = const [],
    this.generatedProgramActions = const [],
    this.workoutDifficultyFeedbacks = const [],
    this.skipReasons = const [],
  });

  /// Returns a copy of this entity with the lists from [other] merged in
  /// (non-empty lists in [other] overwrite the existing lists here).
  DictionaryEntity mergeWith(DictionaryEntity other) {
    return DictionaryEntity(
      categories: other.categories.isNotEmpty ? other.categories : categories,
      difficulties: other.difficulties.isNotEmpty ? other.difficulties : difficulties,
      goals: other.goals.isNotEmpty ? other.goals : goals,
      fitnessLevels: other.fitnessLevels.isNotEmpty ? other.fitnessLevels : fitnessLevels,
      activityLevels: other.activityLevels.isNotEmpty ? other.activityLevels : activityLevels,
      bodyTypes: other.bodyTypes.isNotEmpty ? other.bodyTypes : bodyTypes,
      injuries: other.injuries.isNotEmpty ? other.injuries : injuries,
      genders: other.genders.isNotEmpty ? other.genders : genders,
      workoutTypes: other.workoutTypes.isNotEmpty ? other.workoutTypes : workoutTypes,
      weightUnits: other.weightUnits.isNotEmpty ? other.weightUnits : weightUnits,
      heightUnits: other.heightUnits.isNotEmpty ? other.heightUnits : heightUnits,
      durations: other.durations.isNotEmpty ? other.durations : durations,
      times: other.times.isNotEmpty ? other.times : times,
      equipment: other.equipment.isNotEmpty ? other.equipment : equipment,
      locations: other.locations.isNotEmpty ? other.locations : locations,
      programSources: other.programSources.isNotEmpty ? other.programSources : programSources,
      programPauseReasons: other.programPauseReasons.isNotEmpty ? other.programPauseReasons : programPauseReasons,
      programUnenrollReasons: other.programUnenrollReasons.isNotEmpty ? other.programUnenrollReasons : programUnenrollReasons,
      workoutPlayerActions: other.workoutPlayerActions.isNotEmpty ? other.workoutPlayerActions : workoutPlayerActions,
      programDetailsPrimaryActions: other.programDetailsPrimaryActions.isNotEmpty ? other.programDetailsPrimaryActions : programDetailsPrimaryActions,
      generatedProgramActions: other.generatedProgramActions.isNotEmpty ? other.generatedProgramActions : generatedProgramActions,
      workoutDifficultyFeedbacks: other.workoutDifficultyFeedbacks.isNotEmpty ? other.workoutDifficultyFeedbacks : workoutDifficultyFeedbacks,
      skipReasons: other.skipReasons.isNotEmpty ? other.skipReasons : skipReasons,
    );
  }

  @override
  List<Object?> get props => [
        categories, difficulties, goals, fitnessLevels, activityLevels,
        bodyTypes, injuries, genders, workoutTypes,
        weightUnits, heightUnits, durations, times, equipment, locations,
        programSources, programPauseReasons, programUnenrollReasons,
        workoutPlayerActions, programDetailsPrimaryActions,
        generatedProgramActions, workoutDifficultyFeedbacks, skipReasons,
      ];
}
