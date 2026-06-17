import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/background_wrapper.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../providers/auth_provider.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;
  
  const ResetPasswordScreen({super.key, required this.email, required this.otp});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  double _pwStrength = 0.0;

  @override
  void initState() {
    super.initState();
    _passwordCtrl.addListener(() {
      setState(() => _pwStrength = _calcStrength(_passwordCtrl.text));
    });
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

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    
    final success = await authProvider.resetPassword(
      email: widget.email, 
      otp: widget.otp, 
      newPassword: _passwordCtrl.text
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Password reset successfully')),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/login');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr(authProvider.errorMessage ?? 'Failed to reset password')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const BackButton(),
        ),
        body: SafeArea(
          child: Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Text(context.tr('Reset Password'), style: AppTextStyles.h2),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('Create a new password for your account.'),
                        style: AppTextStyles.bodyMedium,
                      ),
                      const SizedBox(height: 40),
                      CustomTextField(
                        controller: _passwordCtrl,
                        hintText: context.tr('New Password'),
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return context.tr('Password is required.');
                          }
                          if (value.length < 8) {
                            return context.tr('At least 8 characters.');
                          }
                          if (!RegExp(r'[A-Z]').hasMatch(value)) {
                            return context.tr('Add an uppercase letter.');
                          }
                          if (!RegExp(r'[a-z]').hasMatch(value)) {
                            return context.tr('Add a lowercase letter.');
                          }
                          if (!RegExp(r'\d').hasMatch(value)) {
                            return context.tr('Add a number.');
                          }
                          if (!RegExp(r'[@$!%*?&]').hasMatch(value)) {
                            return context.tr('Add a special character (@\$!%*?&).');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 6),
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
                      CustomTextField(
                        controller: _confirmCtrl,
                        hintText: context.tr('Confirm Password'),
                        isPassword: true,
                        validator: (value) {
                          if (value != _passwordCtrl.text) {
                            return context.tr('Passwords do not match');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),
                      CustomButton(
                        text: context.tr('Reset Password'),
                        isLoading: authProvider.isLoading,
                        onPressed: authProvider.isLoading ? () {} : _handleReset,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
