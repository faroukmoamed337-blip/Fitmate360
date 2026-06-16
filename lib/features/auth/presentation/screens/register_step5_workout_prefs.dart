import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../shared/widgets/register_dropdown_field.dart';
import '../../../../../shared/widgets/register_nav_row.dart';
import '../../../../../shared/widgets/register_shared_widgets.dart';
import '../providers/onboarding_provider.dart';
import '../../../../shared/presentation/providers/lookup_provider.dart';
import '../../../../../core/localization/app_localizations.dart';

class RegisterStep5WorkoutPreferences extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onFinish;

  const RegisterStep5WorkoutPreferences({
    super.key,
    required this.onBack,
    required this.onFinish,
  });

  @override
  State<RegisterStep5WorkoutPreferences> createState() => _RegisterStep5State();
}

class _RegisterStep5State extends State<RegisterStep5WorkoutPreferences> {
  int? _workoutTypeId;   // single selection → sent as List<int>
  int? _durationPrefId;
  int? _workoutTimeId;
  int? _equipmentId;     // single selection → sent as List<int>
  int? _locationId;
  bool _locationError = false;

  @override
  void initState() {
    super.initState();
    final saved = context.read<OnboardingProvider>().formData;
    _workoutTypeId  = saved.preferredWorkoutTypeIds.isNotEmpty
        ? saved.preferredWorkoutTypeIds.first
        : null;
    _durationPrefId = saved.workoutDurationPreferenceId;
    _workoutTimeId  = saved.preferredWorkoutTimeId;
    _equipmentId    = saved.availableEquipmentIds.isNotEmpty
        ? saved.availableEquipmentIds.first
        : null;
    _locationId     = saved.workoutLocationId;
  }

  Future<void> _onFinish() async {
    setState(() => _locationError = _locationId == null);
    if (_locationError) return;

    // ✅ Save directly into OnboardingProvider
    context.read<OnboardingProvider>().saveStep5(
      preferredWorkoutTypeIds:    _workoutTypeId  != null ? [_workoutTypeId!]  : [],
      workoutDurationPreferenceId: _durationPrefId,
      preferredWorkoutTimeId:      _workoutTimeId,
      availableEquipmentIds:       _equipmentId   != null ? [_equipmentId!]    : [],
      workoutLocationId:           _locationId,
    );

    // ✅ Trigger the finish callback which orchestrates the single API call
    widget.onFinish();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const RegisterHeader(),
              const SizedBox(height: 40),

              const RegisterStepTitle(
                iconpath: 'assets/icons/fitness_icon.svg',
                title: 'Workout\nPreferences',
              ),
              const SizedBox(height: 32),

              // ── Preferred Workout Types ────────────────────────────────
              const RegisterFieldLabel('Preferred Workout Types'),
              const SizedBox(height: 10),
              RegisterDropdownField<int>(
                hintText: 'Preferred Workout Types',
                value: _workoutTypeId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('workoutType')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _workoutTypeId = v),
              ),
              const SizedBox(height: 12),

              // ── Workout Duration ───────────────────────────────────────
              RegisterDropdownField<int>(
                hintText: 'Workout Duration Preference',
                value: _durationPrefId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('durationPref')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _durationPrefId = v),
              ),
              const SizedBox(height: 12),

              // ── Preferred Workout Time ─────────────────────────────────
              RegisterDropdownField<int>(
                hintText: 'Preferred Workout Time',
                value: _workoutTimeId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('workoutTime')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _workoutTimeId = v),
              ),
              const SizedBox(height: 12),

              // ── Available Equipment ────────────────────────────────────
              RegisterDropdownField<int>(
                hintText: 'Available Equipment',
                value: _equipmentId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('equipment')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _equipmentId = v),
              ),
              const SizedBox(height: 20),

              // ── Workout Location (required) ────────────────────────────
              const RegisterFieldLabel('Workout Location'),
              const SizedBox(height: 10),
              RegisterDropdownField<int>(
                hintText: 'Select Location',
                value: _locationId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('location')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() {
                  _locationId = v;
                  _locationError = false;
                }),
              ),
              if (_locationError)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    context.tr('Please select a workout location.'),
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.error),
                  ),
                ),

              const SizedBox(height: 60),

              RegisterNavRow(
                onBack: widget.onBack,
                onNext: _onFinish,
                nextLabel: 'Finish',
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
