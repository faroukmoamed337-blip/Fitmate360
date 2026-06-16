import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../shared/widgets/register_dropdown_field.dart';
import '../../../../../shared/widgets/register_nav_row.dart';
import '../../../../../shared/widgets/register_shared_widgets.dart';
import '../../../../../shared/widgets/unit_input_field.dart';
import '../providers/onboarding_provider.dart';
import '../../../../shared/presentation/providers/lookup_provider.dart';
import '../../../../../core/localization/app_localizations.dart';

class RegisterStep3PhysicalStats extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const RegisterStep3PhysicalStats({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<RegisterStep3PhysicalStats> createState() => _RegisterStep3State();
}

class _RegisterStep3State extends State<RegisterStep3PhysicalStats> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _cwCtrl;
  late final TextEditingController _twCtrl;
  late final TextEditingController _hCtrl;

  String _cwUnit = 'Kg';
  String _twUnit = 'Kg';
  String _hUnit = 'CM';
  int? _bodyTypeId;
  String _bmiDisplay = '';

  int _weightUnitId(String u) => u == 'Kg' ? 1 : 2;
  int _heightUnitId(String u) => u == 'CM' ? 3 : 4;

  @override
  void initState() {
    super.initState();
    final saved = context.read<OnboardingProvider>().formData;
    _cwCtrl =
        TextEditingController(text: saved.currentWeight?.toString() ?? '');
    _twCtrl = TextEditingController(text: saved.targetWeight?.toString() ?? '');
    _hCtrl = TextEditingController(text: saved.height?.toString() ?? '');
    _cwUnit = saved.currentWeightUnitId == 2 ? 'Lbs' : 'Kg';
    _twUnit = saved.targetWeightUnitId == 2 ? 'Lbs' : 'Kg';
    _hUnit = saved.heightUnitId == 4 ? 'Ft' : 'CM';
    _bodyTypeId = saved.bodyTypeId;
    if (saved.bmi != null) _bmiDisplay = saved.bmi!.toStringAsFixed(1);

    _cwCtrl.addListener(_updateBmi);
    _hCtrl.addListener(_updateBmi);
  }

  @override
  void dispose() {
    _cwCtrl.dispose();
    _twCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  void _updateBmi() {
    final cw = double.tryParse(_cwCtrl.text);
    final h = double.tryParse(_hCtrl.text);
    if (cw == null || h == null || h == 0) {
      setState(() => _bmiDisplay = '');
      return;
    }
    final weightKg = _cwUnit == 'Lbs' ? cw * 0.453592 : cw;
    final heightM = _hUnit == 'Ft' ? h * 0.3048 : h / 100.0;
    setState(() =>
        _bmiDisplay = (weightKg / (heightM * heightM)).toStringAsFixed(1));
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;

    // ✅ Save directly into OnboardingProvider (BMI re-computed inside saveStep3)
    context.read<OnboardingProvider>().saveStep3(
          currentWeight: double.tryParse(_cwCtrl.text),
          currentWeightUnitId: _weightUnitId(_cwUnit),
          targetWeight: double.tryParse(_twCtrl.text),
          targetWeightUnitId: _weightUnitId(_twUnit),
          height: double.tryParse(_hCtrl.text),
          heightUnitId: _heightUnitId(_hUnit),
          bodyTypeId: _bodyTypeId,
        );

    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const RegisterHeader(),
                const SizedBox(height: 40),

                const RegisterStepTitle(
                  iconpath: 'assets/icons/physical_icon.svg',
                  title: 'Physical\nStats',
                ),
                const SizedBox(height: 32),

                // ── Current Weight ─────────────────────────────────────────
                UnitInputField(
                  hintText: 'Current Weight',
                  controller: _cwCtrl,
                  unitValue: _cwUnit,
                  unitOptions: const ['Kg', 'Lbs'],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return context.tr('Current weight is required.');
                    if (double.tryParse(v) == null || double.parse(v) <= 0) {
                      return context.tr('Enter a valid weight.');
                    }
                    return null;
                  },
                  onUnitChanged: (v) => setState(() {
                    _cwUnit = v!;
                    _updateBmi();
                  }),
                ),
                const SizedBox(height: 12),

                // ── Target Weight ──────────────────────────────────────────
                UnitInputField(
                  hintText: 'Target Weight',
                  controller: _twCtrl,
                  unitValue: _twUnit,
                  unitOptions: const ['Kg', 'Lbs'],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return context.tr('Target weight is required.');
                    if (double.tryParse(v) == null || double.parse(v) <= 0) {
                      return context.tr('Enter a valid weight.');
                    }
                    return null;
                  },
                  onUnitChanged: (v) => setState(() => _twUnit = v!),
                ),
                const SizedBox(height: 12),

                // ── Height ─────────────────────────────────────────────────
                UnitInputField(
                  hintText: 'Height',
                  controller: _hCtrl,
                  unitValue: _hUnit,
                  unitOptions: const ['CM', 'Ft'],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return context.tr('Height is required.');
                    if (double.tryParse(v) == null || double.parse(v) <= 0) {
                      return context.tr('Enter a valid height.');
                    }
                    return null;
                  },
                  onUnitChanged: (v) => setState(() {
                    _hUnit = v!;
                    _updateBmi();
                  }),
                ),
                const SizedBox(height: 12),

                // ── Body Type ──────────────────────────────────────────────
                RegisterDropdownField<int>(
                  hintText: 'Body Type Selection',
                  value: _bodyTypeId,
                  items: context
                      .watch<LookupProvider>()
                      .getItems('bodyType')
                      .map((e) => DropdownMenuItem(
                            value: int.tryParse(e.code) ?? 0,
                            child: Text(context.tr(e.label)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _bodyTypeId = v),
                ),
                const SizedBox(height: 12),

                // ── BMI (read-only display) ────────────────────────────────
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _bmiDisplay.isEmpty ? context.tr('BMI') : '${context.tr('BMI')}  $_bmiDisplay',
                    style: _bmiDisplay.isEmpty
                        ? AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textPlaceholder)
                        : AppTextStyles.bodyMedium,
                  ),
                ),

                const SizedBox(height: 20),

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
      ),
    );
  }
}
