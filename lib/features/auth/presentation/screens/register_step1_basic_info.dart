import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../shared/widgets/custom_textfield.dart';
import '../../../../../shared/widgets/dob_input_field.dart';
import '../../../../../shared/widgets/register_dropdown_field.dart';
import '../../../../../shared/widgets/register_nav_row.dart';
import '../../../../../shared/widgets/register_shared_widgets.dart';
import '../providers/onboarding_provider.dart';
import '../../../../shared/presentation/providers/lookup_provider.dart';
import '../../../../../core/localization/app_localizations.dart';

class RegisterStep1BasicInfo extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const RegisterStep1BasicInfo({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<RegisterStep1BasicInfo> createState() => _RegisterStep1State();
}

class _RegisterStep1State extends State<RegisterStep1BasicInfo> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _mmCtrl;
  late final TextEditingController _ddCtrl;
  late final TextEditingController _yyyyCtrl;

  int? _genderId;
  bool _preferNotToSay = false;
  bool _genderError = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill from provider so back-navigation restores data
    final saved = context.read<OnboardingProvider>().formData;
    _nameCtrl  = TextEditingController(text: saved.fullName);
    _emailCtrl = TextEditingController(text: saved.email);
    _mmCtrl    = TextEditingController(text: saved.dobMM);
    _ddCtrl    = TextEditingController(text: saved.dobDD);
    _yyyyCtrl  = TextEditingController(text: saved.dobYYYY);
    _genderId      = saved.genderId;
    _preferNotToSay = saved.preferNotToSay;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _mmCtrl.dispose();
    _ddCtrl.dispose();
    _yyyyCtrl.dispose();
    super.dispose();
  }

  void _onNext() {
    // Gender validation (outside Form)
    setState(() => _genderError = !_preferNotToSay && _genderId == null);

    if (!_formKey.currentState!.validate()) return;
    if (_genderError) return;

    // DOB validation
    final y = int.tryParse(_yyyyCtrl.text.trim()) ?? 0;
    final m = int.tryParse(_mmCtrl.text.trim()) ?? 0;
    final d = int.tryParse(_ddCtrl.text.trim()) ?? 0;
    if (y < 1900 || y > DateTime.now().year || m < 1 || m > 12 || d < 1 || d > 31) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Please enter a valid Date of Birth.')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    // ✅ Save directly into OnboardingProvider
    context.read<OnboardingProvider>().saveStep1(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      dobMM: _mmCtrl.text.trim(),
      dobDD: _ddCtrl.text.trim(),
      dobYYYY: _yyyyCtrl.text.trim(),
      genderId: _preferNotToSay ? null : _genderId,
      preferNotToSay: _preferNotToSay,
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

                Text(context.tr('Sign Up To'), style: AppTextStyles.h2),
                Text(context.tr('Your Account'), style: AppTextStyles.h2),
                const SizedBox(height: 40),

                // ── Full Name ──────────────────────────────────────────────
                CustomTextField(
                  hintText: context.tr('Full Name'),
                  controller: _nameCtrl,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? context.tr('Full name is required.') : null,
                ),
                const SizedBox(height: 12),

                // ── Email ──────────────────────────────────────────────────
                CustomTextField(
                  hintText: context.tr('Email'),
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return context.tr('Email is required.');
                    final re = RegExp(
                        r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
                    if (!re.hasMatch(v.trim())) return context.tr('Enter a valid email.');
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // ── Date Of Birth ──────────────────────────────────────────
                RegisterFieldLabel(context.tr('Date Of Birth')),
                const SizedBox(height: 10),
                DobInputField(
                  mmController: _mmCtrl,
                  ddController: _ddCtrl,
                  yyyyController: _yyyyCtrl,
                ),
                const SizedBox(height: 20),

                // ── Gender ─────────────────────────────────────────────────
                RegisterFieldLabel(context.tr('Gender')),
                const SizedBox(height: 10),
                RegisterDropdownField<int>(
                  hintText: context.tr('Select Gender'),
                  value: _preferNotToSay ? null : _genderId,
                  items: context
                      .watch<LookupProvider>()
                      .getItems('gender')
                      .map((e) => DropdownMenuItem(
                            value: int.tryParse(e.code) ?? 0,
                            child: Text(context.tr(e.label)),
                          ))
                      .toList(),
                  onChanged: _preferNotToSay
                      ? (_) {}
                      : (v) => setState(() {
                            _genderId = v;
                            _genderError = false;
                          }),
                ),
                if (_genderError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      context.tr('Please select a gender.'),
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                const SizedBox(height: 12),

                // ── Prefer Not To Say ──────────────────────────────────────
                Row(
                  children: [
                    Checkbox(
                      value: _preferNotToSay,
                      onChanged: (v) => setState(() {
                        _preferNotToSay = v ?? false;
                        if (_preferNotToSay) {
                          _genderId = null;
                          _genderError = false;
                        }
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
                    Text(context.tr('Prefer Not To Say'),
                        style: AppTextStyles.bodyMedium),
                  ],
                ),

                const SizedBox(height: 10),
              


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
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
