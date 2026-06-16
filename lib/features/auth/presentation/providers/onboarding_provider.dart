import 'package:flutter/foundation.dart';
import '../../domain/register_form_data.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../../../../core/errors/result.dart';

enum OnboardingStatus { idle, loading, success, error }

/// Manages the mutable [RegisterFormData] across all 5 registration screens
/// and owns the single [submitRegistration] call on screen 5.
///
/// Screens read / write the [formData] object directly (passed by reference).
/// State changes (status, error) trigger rebuilds via [notifyListeners].
class OnboardingProvider extends ChangeNotifier {
  final AuthRepository _repository;

  OnboardingProvider(this._repository);

  // ── State ──────────────────────────────────────────────────────────────────
  final RegisterFormData formData = RegisterFormData();

  OnboardingStatus _status = OnboardingStatus.idle;
  UserEntity? _registeredUser;
  String? _errorMessage;

  OnboardingStatus get status => _status;
  UserEntity? get registeredUser => _registeredUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == OnboardingStatus.loading;
  bool get isSuccess => _status == OnboardingStatus.success;

  // ── Step helpers (called by each step's _save + onNext) ───────────────────

  void saveStep1({
    required String fullName,
    required String email,
    required String dobMM,
    required String dobDD,
    required String dobYYYY,
    int? genderId,
    bool preferNotToSay = false,
  }) {
    formData
      ..fullName = fullName
      ..email = email
      ..dobMM = dobMM
      ..dobDD = dobDD
      ..dobYYYY = dobYYYY
      ..genderId = genderId
      ..preferNotToSay = preferNotToSay;
  }

  void saveStep2({
    required String password,
    required String confirmPassword,
    required String phoneCountryCode,
    required String phoneNumber,
    int? primaryFitnessGoalId,
    required bool agreedToTerms,
  }) {
    formData
      ..password = password
      ..confirmPassword = confirmPassword
      ..phoneCountryCode = phoneCountryCode
      ..phoneNumber = phoneNumber
      ..primaryFitnessGoalId = primaryFitnessGoalId
      ..agreedToTerms = agreedToTerms;
  }

  void saveStep3({
    double? currentWeight,
    int currentWeightUnitId = 1,
    double? targetWeight,
    int targetWeightUnitId = 1,
    double? height,
    int heightUnitId = 3,
    int? bodyTypeId,
  }) {
    formData
      ..currentWeight = currentWeight
      ..currentWeightUnitId = currentWeightUnitId
      ..targetWeight = targetWeight
      ..targetWeightUnitId = targetWeightUnitId
      ..height = height
      ..heightUnitId = heightUnitId
      ..bodyTypeId = bodyTypeId;
    formData.computeBmi(); // auto-compute whenever step 3 is saved
  }

  void saveStep4({
    int? experienceLevelId,
    int? currentActivityLevelId,
    int? injuriesLimitationsId,
  }) {
    formData
      ..experienceLevelId = experienceLevelId
      ..currentActivityLevelId = currentActivityLevelId
      ..injuriesLimitationsId = injuriesLimitationsId;
  }

  void saveStep5({
    required List<int> preferredWorkoutTypeIds,
    int? workoutDurationPreferenceId,
    int? preferredWorkoutTimeId,
    required List<int> availableEquipmentIds,
    int? workoutLocationId,
  }) {
    formData
      ..preferredWorkoutTypeIds = preferredWorkoutTypeIds
      ..workoutDurationPreferenceId = workoutDurationPreferenceId
      ..preferredWorkoutTimeId = preferredWorkoutTimeId
      ..availableEquipmentIds = availableEquipmentIds
      ..workoutLocationId = workoutLocationId;
  }

  // ── Final Submission ───────────────────────────────────────────────────────

  /// Called on step 5 completion. Merges all accumulated data and sends ONE
  /// POST request to `auth/register.php`.
  ///
  /// Returns `true` on success so the screen can navigate to the next route.
  Future<bool> submitRegistration() async {
    _setStatus(OnboardingStatus.loading);

    final Result<UserEntity> result = await _repository.register(formData);

    return result.when(
      success: (user) {
        _registeredUser = user;
        _setStatus(OnboardingStatus.success);
        return true;
      },
    failure: (e) {
  _errorMessage = _extractErrorMessage(e);
  _setStatus(OnboardingStatus.error);
  return false;
},

    );
  }
  String _extractErrorMessage(dynamic e) {
  try {
    if (e is Exception && e.toString().contains('DioException')) {
      final response = (e as dynamic).response;
      final data = response?.data;

      if (data != null && data['message'] != null) {
        return data['message'];
      }
    }

    // لو ResultError فيه message
    if (e is dynamic && e.message != null) {
      return e.message;
    }

    return e.toString();
  } catch (_) {
    return "Something went wrong";
  }
}

  // ── Reset ──────────────────────────────────────────────────────────────────
  void reset() {
    _status = OnboardingStatus.idle;
    _registeredUser = null;
    _errorMessage = null;
    // Re-initialise all form data
    formData
      ..fullName = ''
      ..email = ''
      ..dobMM = ''
      ..dobDD = ''
      ..dobYYYY = ''
      ..genderId = null
      ..preferNotToSay = false
      ..password = ''
      ..confirmPassword = ''
      ..phoneCountryCode = '+965'
      ..phoneNumber = ''
      ..primaryFitnessGoalId = null
      ..agreedToTerms = false
      ..currentWeight = null
      ..targetWeight = null
      ..height = null
      ..bodyTypeId = null
      ..bmi = null
      ..experienceLevelId = null
      ..currentActivityLevelId = null
      ..injuriesLimitationsId = null
      ..preferredWorkoutTypeIds = []
      ..workoutDurationPreferenceId = null
      ..preferredWorkoutTimeId = null
      ..availableEquipmentIds = []
      ..workoutLocationId = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    if (_status == OnboardingStatus.error) {
      _status = OnboardingStatus.idle;
    }
    notifyListeners();
  }

  // ── Private ────────────────────────────────────────────────────────────────
  void _setStatus(OnboardingStatus s) {
    _status = s;
    notifyListeners();
  }
}
