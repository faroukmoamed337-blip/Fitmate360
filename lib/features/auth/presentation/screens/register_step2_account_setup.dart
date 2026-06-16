import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../shared/widgets/custom_textfield.dart';
import '../../../../../shared/widgets/register_dropdown_field.dart';
import '../../../../../shared/widgets/register_nav_row.dart';
import '../../../../../shared/widgets/register_shared_widgets.dart';
import '../providers/onboarding_provider.dart';
import '../../../../shared/presentation/providers/lookup_provider.dart';
import '../../../../../core/localization/app_localizations.dart';

class RegisterStep2AccountSetup extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const RegisterStep2AccountSetup({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<RegisterStep2AccountSetup> createState() => _RegisterStep2State();
}

class _RegisterStep2State extends State<RegisterStep2AccountSetup> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _pwCtrl;
  late final TextEditingController _confirmPwCtrl;
  late final TextEditingController _phoneCtrl;

  String _countryCode = '+965';
  int? _goalId;
  bool _agreed = false;
  bool _goalError = false;
  bool _termsError = false;
  double _pwStrength = 0.0;

  @override
  void initState() {
    super.initState();
    final saved = context.read<OnboardingProvider>().formData;
    _pwCtrl = TextEditingController(text: saved.password);
    _confirmPwCtrl = TextEditingController(text: saved.confirmPassword);
    _phoneCtrl = TextEditingController(text: saved.phoneNumber);
    _countryCode = saved.phoneCountryCode;
    _goalId = saved.primaryFitnessGoalId;
    _agreed = saved.agreedToTerms;
    _pwStrength = _calcStrength(saved.password);

    _pwCtrl.addListener(() {
      setState(() => _pwStrength = _calcStrength(_pwCtrl.text));
    });
  }

  @override
  void dispose() {
    _pwCtrl.dispose();
    _confirmPwCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  double _calcStrength(String v) {
    double s = 0;
    if (v.length >= 8) s += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(v)) s += 0.25;
    if (RegExp(r'[0-9]').hasMatch(v)) s += 0.25;
    if (RegExp(r'[@$!%*?&]').hasMatch(v)) s += 0.25;
    return s;
  }

  Color get _strengthColor {
    if (_pwStrength <= 0.25) return AppColors.error;
    if (_pwStrength <= 0.5) return Colors.orange;
    if (_pwStrength <= 0.75) return Colors.yellow;
    return AppColors.success;
  }

  void _onNext() {
    setState(() {
      _goalError = _goalId == null;
      _termsError = !_agreed;
    });

    if (!_formKey.currentState!.validate()) return;
    if (_goalError || _termsError) return;

    // ✅ Save directly into OnboardingProvider
    context.read<OnboardingProvider>().saveStep2(
          password: _pwCtrl.text,
          confirmPassword: _confirmPwCtrl.text,
          phoneCountryCode: _countryCode,
          phoneNumber: _phoneCtrl.text.trim(),
          primaryFitnessGoalId: _goalId,
          agreedToTerms: _agreed,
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

                Text(context.tr('Set Up Your'), style: AppTextStyles.h2),
                Text(context.tr('Account'), style: AppTextStyles.h2),
                const SizedBox(height: 40),

                // ── Password ───────────────────────────────────────────────
                CustomTextField(
                  hintText: context.tr('Password'),
                  isPassword: true,
                  controller: _pwCtrl,
                  validator: (v) {
                    if (v == null || v.isEmpty) return context.tr('Password is required.');
                    if (v.length < 8) return context.tr('At least 8 characters.');
                    if (!RegExp(r'[A-Z]').hasMatch(v))
                      return context.tr('Add an uppercase letter.');
                    if (!RegExp(r'[a-z]').hasMatch(v))
                      return context.tr('Add a lowercase letter.');
                    if (!RegExp(r'\d').hasMatch(v)) return context.tr('Add a number.');
                    if (!RegExp(r'[@$!%*?&]').hasMatch(v))
                      return context.tr('Add a special character (@\$!%*?&).');
                    return null;
                  },
                ),
                const SizedBox(height: 6),

                // ── Password Strength Bar ──────────────────────────────────
                Row(
                  children: [
                    Text(context.tr('Password Strength'),
                        style: AppTextStyles.bodySmall),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _pwStrength,
                          backgroundColor: AppColors.border,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(_strengthColor),
                          minHeight: 4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Confirm Password ───────────────────────────────────────
                CustomTextField(
                  hintText: context.tr('Re-Enter Password'),
                  isPassword: true,
                  controller: _confirmPwCtrl,
                  validator: (v) {
                    if (v == null || v.isEmpty)
                      return context.tr('Please confirm your password.');
                    if (v != _pwCtrl.text) return context.tr('passwordMismatch');
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // ── Phone Number ───────────────────────────────────────────
                Row(
                  children: [
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.surface
                            : Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child:
                          Text(_countryCode, style: AppTextStyles.bodyMedium),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomTextField(
                        hintText: context.tr('Phone Number'),
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return context.tr('Phone number is required.');
                          }
                          if (!RegExp(r'^\+?[0-9]{5,15}$').hasMatch(v.trim())) {
                            return context.tr('Enter a valid phone number.');
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Primary Fitness Goal ───────────────────────────────────
                RegisterFieldLabel(context.tr('Primary Fitness Goal')),
                const SizedBox(height: 10),
                RegisterDropdownField<int>(
                  hintText: context.tr('Select Goal'),
                  value: _goalId,
                  items: context
                      .watch<LookupProvider>()
                      .getItems('goal')
                      .map((e) => DropdownMenuItem(
                            value: int.tryParse(e.code) ?? 0,
                            child: Text(context.tr(e.label)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() {
                    _goalId = v;
                    _goalError = false;
                  }),
                ),
                if (_goalError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      context.tr('Please select your primary fitness goal.'),
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                const SizedBox(height: 16),

                // ── Terms Checkbox ─────────────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _agreed,
                      onChanged: (v) => setState(() {
                        _agreed = v ?? false;
                        _termsError = false;
                      }),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                      fillColor: WidgetStateProperty.resolveWith((states) =>
                          states.contains(WidgetState.selected)
                              ? AppColors.primary
                              : Colors.transparent),
                      side: BorderSide(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.border
                              : AppColors.border,
                          width: 1.5),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          context.tr('I Agree & Accept On The Terms & Conditions Of Fit Mate 360'),
                          style: AppTextStyles.bodySmall,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_termsError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      context.tr('You must agree to the Terms & Conditions.'),
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.error),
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
