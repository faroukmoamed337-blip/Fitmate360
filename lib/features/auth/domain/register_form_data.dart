/// Accumulated registration data across all steps.
/// Passed by reference through the PageView controller.
class RegisterFormData {
  // ── Step 1: Basic Info ───────────────────────────────────────────────────
  String fullName = '';
  String email = '';
  String dobMM = '';
  String dobDD = '';
  String dobYYYY = '';
  int? genderId;         // 1=Male, 2=Female
  bool preferNotToSay = false;

  // ── Step 2: Account Setup ────────────────────────────────────────────────
  String password = '';
  String confirmPassword = '';
  String phoneCountryCode = '+965';
  String phoneNumber = '';
  int? primaryFitnessGoalId;
  bool agreedToTerms = false;

  // ── Step 3: Physical Stats ───────────────────────────────────────────────
  double? currentWeight;
  int currentWeightUnitId = 1;   // 1=Kg, 2=Lbs
  double? targetWeight;
  int targetWeightUnitId = 1;
  double? height;
  int heightUnitId = 3;          // 3=CM, 4=Ft
  int? bodyTypeId;
  double? bmi;                   // computed

  // ── Step 4: Fitness Level ────────────────────────────────────────────────
  int? experienceLevelId;
  int? currentActivityLevelId;
  int? injuriesLimitationsId;

  // ── Step 5: Workout Preferences ─────────────────────────────────────────
  List<int> preferredWorkoutTypeIds = [];
  int? workoutDurationPreferenceId;
  int? preferredWorkoutTimeId;
  List<int> availableEquipmentIds = [];
  int? workoutLocationId;

  /// Computes BMI from current weight (kg) and height (cm).
  void computeBmi() {
    if (currentWeight == null || height == null || height == 0) return;
    final weightKg = currentWeightUnitId == 2
        ? currentWeight! * 0.453592
        : currentWeight!;
    final heightM = heightUnitId == 4
        ? height! * 0.3048
        : height! / 100.0;
    final computed = weightKg / (heightM * heightM);
    if (computed.isFinite && !computed.isNaN) {
      bmi = computed;
    } else {
      bmi = null;
    }
  }

  Map<String, dynamic> toJson() => {
        'fullname': fullName,
        'username': email.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), ''),
        'email': email,
        'date_of_birth': '$dobYYYY-${dobMM.padLeft(2, '0')}-${dobDD.padLeft(2, '0')}',
        'gender_id': preferNotToSay ? null : genderId,
        'prefer_not_to_say': preferNotToSay,
        'password': password,
        'phone': '$phoneCountryCode$phoneNumber',
        'primary_fitness_goal_id': primaryFitnessGoalId,
        'agreed_to_terms': agreedToTerms,
        'current_weight': currentWeight,
        'current_weight_unit_id': currentWeightUnitId,
        'target_weight': targetWeight,
        'target_weight_unit_id': targetWeightUnitId,
        'height': height,
        'height_unit_id': heightUnitId,
        'body_type_id': bodyTypeId,
        'bmi': bmi != null ? double.parse(bmi!.toStringAsFixed(1)) : null,
        'experience_level_id': experienceLevelId,
        'current_activity_level_id': currentActivityLevelId,
        'injuries_limitations_id': injuriesLimitationsId ?? 0,
        'preferred_workout_type_ids': preferredWorkoutTypeIds,
        'workout_duration_preference_id': workoutDurationPreferenceId,
        'preferred_workout_time_id': preferredWorkoutTimeId,
        'available_equipment_ids': availableEquipmentIds,
        'workout_location_id': workoutLocationId,
      };
}
