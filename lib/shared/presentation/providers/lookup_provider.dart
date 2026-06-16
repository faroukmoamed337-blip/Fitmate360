import 'package:flutter/foundation.dart';
import '../../domain/entities/lookup_entities.dart';
import '../../domain/repositories/lookup_repository.dart';
import '../../../../core/errors/result.dart';

class LookupProvider extends ChangeNotifier {
  final LookupRepository _repository;

  LookupProvider(this._repository);

  DictionaryEntity? _dictionary;
  bool _isLoading = false;
  String? _error;

  DictionaryEntity? get dictionary => _dictionary;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Loading ─────────────────────────────────────────────────────────────────

  Future<void> loadDictionary() async {
    if (_dictionary != null) return; // Already loaded

    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getDictionary();

    result.when(
      success: (data) {
        _dictionary = data;
        _isLoading = false;
      },
      failure: (e) {
        _error = e.toString();
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Force-reload a specific group (e.g. after locale change).
  Future<void> loadGroup(String groupName) async {
    _isLoading = true;
    notifyListeners();

    final result = await _repository.getDictionaryGroup(groupName);
    result.when(
      success: (data) {
        _dictionary = _dictionary != null
            ? _dictionary!.mergeWith(data)
            : data;
        _isLoading = false;
      },
      failure: (e) {
        _error = e.toString();
        _isLoading = false;
      },
    );
    notifyListeners();
  }

  // ── Label Helpers ───────────────────────────────────────────────────────────

  String getLabel(String type, String code) {
    final list = getItems(type);
    return list
        .firstWhere(
          (i) => i.code == code,
          orElse: () => LookupItemEntity(code: code, label: code),
        )
        .label;
  }

  // ── Item Lists ──────────────────────────────────────────────────────────────

  List<LookupItemEntity> getItems(String type) {
    List<LookupItemEntity> list = [];
    if (_dictionary != null) {
      switch (type) {
        case 'category':         list = _dictionary!.categories; break;
        case 'difficulty':       list = _dictionary!.difficulties; break;
        case 'goal':             list = _dictionary!.goals; break;
        case 'fitnessLevel':     list = _dictionary!.fitnessLevels; break;
        case 'activityLevel':    list = _dictionary!.activityLevels; break;
        case 'bodyType':         list = _dictionary!.bodyTypes; break;
        case 'injury':           list = _dictionary!.injuries; break;
        case 'gender':           list = _dictionary!.genders; break;
        case 'workoutType':      list = _dictionary!.workoutTypes; break;
        case 'weightUnit':       list = _dictionary!.weightUnits; break;
        case 'heightUnit':       list = _dictionary!.heightUnits; break;
        case 'durationPref':     list = _dictionary!.durations; break;
        case 'workoutTime':      list = _dictionary!.times; break;
        case 'equipment':        list = _dictionary!.equipment; break;
        case 'location':         list = _dictionary!.locations; break;
        // Program lifecycle
        case 'programSource':         list = _dictionary!.programSources; break;
        case 'programPauseReason':    list = _dictionary!.programPauseReasons; break;
        case 'programUnenrollReason': list = _dictionary!.programUnenrollReasons; break;
        // Workout player
        case 'workoutPlayerAction':          list = _dictionary!.workoutPlayerActions; break;
        case 'programDetailsPrimaryAction':  list = _dictionary!.programDetailsPrimaryActions; break;
        case 'generatedProgramAction':       list = _dictionary!.generatedProgramActions; break;
        case 'workoutDifficultyFeedback':    list = _dictionary!.workoutDifficultyFeedbacks; break;
        case 'skipReason':                   list = _dictionary!.skipReasons; break;
      }
    }
    
    if (list.isNotEmpty) return list;
    return _getFallbackItems(type);
  }

  // ── Fallbacks ───────────────────────────────────────────────────────────────
  // Used when the API hasn't responded yet or has not returned a given group.

  List<LookupItemEntity> _getFallbackItems(String type) {
    switch (type) {
      case 'gender':
        return const [
          LookupItemEntity(code: '1', label: 'Male'),
          LookupItemEntity(code: '2', label: 'Female'),
          LookupItemEntity(code: '3', label: 'Other'),
        ];
      case 'goal':
        return const [
          LookupItemEntity(code: '1', label: 'Lose Weight'),
          LookupItemEntity(code: '2', label: 'Build Muscle'),
          LookupItemEntity(code: '3', label: 'Improve Endurance'),
          LookupItemEntity(code: '4', label: 'Stay Active'),
          LookupItemEntity(code: '5', label: 'Increase Flexibility'),
        ];
      case 'fitnessLevel':
        return const [
          LookupItemEntity(code: '1', label: 'Beginner'),
          LookupItemEntity(code: '2', label: 'Intermediate'),
          LookupItemEntity(code: '3', label: 'Advanced'),
        ];
      case 'activityLevel':
        return const [
          LookupItemEntity(code: '1', label: 'Sedentary'),
          LookupItemEntity(code: '2', label: 'Lightly Active'),
          LookupItemEntity(code: '3', label: 'Moderately Active'),
          LookupItemEntity(code: '4', label: 'Very Active'),
        ];
      case 'bodyType':
        return const [
          LookupItemEntity(code: '1', label: 'Ectomorph'),
          LookupItemEntity(code: '2', label: 'Mesomorph'),
          LookupItemEntity(code: '3', label: 'Endomorph'),
        ];
      case 'injury':
        return const [
          LookupItemEntity(code: '0', label: 'None'),
          LookupItemEntity(code: '1', label: 'Back Pain'),
          LookupItemEntity(code: '2', label: 'Knee Issues'),
          LookupItemEntity(code: '3', label: 'Shoulder Injury'),
          LookupItemEntity(code: '4', label: 'Other'),
        ];
      case 'workoutType':
        return const [
          LookupItemEntity(code: '1', label: 'Strength'),
          LookupItemEntity(code: '2', label: 'Cardio'),
          LookupItemEntity(code: '3', label: 'HIIT'),
          LookupItemEntity(code: '4', label: 'Yoga'),
          LookupItemEntity(code: '5', label: 'Pilates'),
          LookupItemEntity(code: '6', label: 'Cycling'),
        ];
      case 'weightUnit':
        return const [
          LookupItemEntity(code: '1', label: 'Kg'),
          LookupItemEntity(code: '2', label: 'Lbs'),
        ];
      case 'heightUnit':
        return const [
          LookupItemEntity(code: '3', label: 'CM'),
          LookupItemEntity(code: '4', label: 'Ft'),
        ];
      case 'durationPref':
        return const [
          LookupItemEntity(code: '1', label: '< 30 min'),
          LookupItemEntity(code: '2', label: '30–45 min'),
          LookupItemEntity(code: '3', label: '45–60 min'),
          LookupItemEntity(code: '4', label: '> 60 min'),
        ];
      case 'workoutTime':
        return const [
          LookupItemEntity(code: '1', label: 'Early Morning'),
          LookupItemEntity(code: '2', label: 'Morning'),
          LookupItemEntity(code: '3', label: 'Afternoon'),
          LookupItemEntity(code: '4', label: 'Evening'),
          LookupItemEntity(code: '5', label: 'Night'),
        ];
      case 'equipment':
        return const [
          LookupItemEntity(code: '1', label: 'None (Bodyweight)'),
          LookupItemEntity(code: '2', label: 'Dumbbells'),
          LookupItemEntity(code: '3', label: 'Barbell'),
          LookupItemEntity(code: '4', label: 'Resistance Bands'),
          LookupItemEntity(code: '5', label: 'Full Gym'),
        ];
      case 'location':
        return const [
          LookupItemEntity(code: '1', label: 'Home'),
          LookupItemEntity(code: '2', label: 'Gym'),
          LookupItemEntity(code: '3', label: 'Outdoors'),
        ];
      case 'workoutDifficultyFeedback':
        return const [
          LookupItemEntity(code: 'easy',   label: 'Easy'),
          LookupItemEntity(code: 'medium', label: 'Medium'),
          LookupItemEntity(code: 'hard',   label: 'Hard'),
        ];
      case 'skipReason':
        return const [
          LookupItemEntity(code: 'no_time',       label: 'No Time'),
          LookupItemEntity(code: 'too_difficult', label: 'Too Difficult'),
          LookupItemEntity(code: 'injury',        label: 'Injury'),
          LookupItemEntity(code: 'other',         label: 'Other'),
        ];
      case 'programPauseReason':
        return const [
          LookupItemEntity(code: 'travel',    label: 'Travel'),
          LookupItemEntity(code: 'injury',    label: 'Injury'),
          LookupItemEntity(code: 'busy',      label: 'Too Busy'),
          LookupItemEntity(code: 'other',     label: 'Other'),
        ];
      case 'programUnenrollReason':
        return const [
          LookupItemEntity(code: 'switching_program', label: 'Switching Program'),
          LookupItemEntity(code: 'completed',         label: 'Completed'),
          LookupItemEntity(code: 'too_difficult',     label: 'Too Difficult'),
          LookupItemEntity(code: 'other',             label: 'Other'),
        ];
      default:
        return [];
    }
  }
}
