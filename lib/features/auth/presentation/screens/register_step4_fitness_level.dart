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

class RegisterStep4FitnessLevel extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const RegisterStep4FitnessLevel({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<RegisterStep4FitnessLevel> createState() => _RegisterStep4State();
}

class _RegisterStep4State extends State<RegisterStep4FitnessLevel> {
  int? _expLevelId;
  int? _activityLevelId;
  int? _injuriesId;
  bool _expError = false;

  @override
  void initState() {
    super.initState();
    final saved = context.read<OnboardingProvider>().formData;
    _expLevelId = saved.experienceLevelId;
    _activityLevelId = saved.currentActivityLevelId;
    _injuriesId = saved.injuriesLimitationsId;
  }

  void _onNext() {
    setState(() => _expError = _expLevelId == null);
    if (_expError) return;

    // ✅ Save directly into OnboardingProvider
    context.read<OnboardingProvider>().saveStep4(
          experienceLevelId: _expLevelId,
          currentActivityLevelId: _activityLevelId,
          injuriesLimitationsId: _injuriesId,
        );

    widget.onNext();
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
                title: 'Fitness\nLevel',
              ),
              const SizedBox(height: 32),

              // ── Experience Level (required) ────────────────────────────
              const RegisterFieldLabel('Experience Level'),
              const SizedBox(height: 10),
              RegisterDropdownField<int>(
                hintText: 'Experience Level',
                value: _expLevelId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('fitnessLevel')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() {
                  _expLevelId = v;
                  _expError = false;
                }),
              ),
              if (_expError)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    context.tr('Please select your experience level.'),
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.error),
                  ),
                ),
              const SizedBox(height: 12),

              // ── Current Activity Level (optional) ──────────────────────
              RegisterDropdownField<int>(
                hintText: 'Current Activity Level',
                value: _activityLevelId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('activityLevel')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _activityLevelId = v),
              ),
              const SizedBox(height: 12),

              // ── Injuries / Limitations (optional) ─────────────────────
              RegisterDropdownField<int>(
                hintText: 'Any Injuries Or Limitations',
                value: _injuriesId,
                items: context
                    .watch<LookupProvider>()
                    .getItems('injury')
                    .map((e) => DropdownMenuItem(
                          value: int.tryParse(e.code) ?? 0,
                          child: Text(context.tr(e.label)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _injuriesId = v),
              ),

              const SizedBox(height: 80),

              RegisterNavRow(
                onBack: widget.onBack,
                onNext: _onNext,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('Your information will be securely saved and submitted in the final onboarding step.'),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
