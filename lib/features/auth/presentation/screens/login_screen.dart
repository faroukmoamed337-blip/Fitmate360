import 'package:fitmate360/shared/widgets/background_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart' as gsi;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_textfield.dart';
import '../../../../shared/widgets/social_login_button.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../providers/auth_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _rememberMe = false;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    
    // AuthProvider will automatically extract token, save it securely, and update state
    final success = await authProvider.login(
      email: _loginCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (!mounted) return;

    if (success) {
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr(authProvider.errorMessage ?? 'Login failed. Please check your credentials.')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleSocialLogin(String provider) async {
    final authProvider = context.read<AuthProvider>();
    bool success = false;

    try {
      if (provider == 'GOOGLE') {
        final gsi.GoogleSignIn googleSignIn = gsi.GoogleSignIn();
        final gsi.GoogleSignInAccount? account = await googleSignIn.signIn();
        if (account == null) return; // User canceled

        final gsi.GoogleSignInAuthentication auth = await account.authentication;
        if (auth.idToken != null) {
          success = await authProvider.loginWithGoogle(idToken: auth.idToken!);
        } else {
          throw Exception("Google ID token is null");
        }
      } else if (provider == 'FACEBOOK') {
        final LoginResult result = await FacebookAuth.instance.login();
        if (result.status == LoginStatus.success) {
          success = await authProvider.loginWithFacebook(accessToken: result.accessToken!.tokenString);
        } else if (result.status == LoginStatus.cancelled) {
          return; // User canceled
        } else {
          throw Exception(result.message ?? "Facebook login failed");
        }
      } else if (provider == 'X') {
        // X/Twitter login requires setting up twitter_login or a custom WebView OAuth flow.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr("X login configuration required."))),
        );
        return;
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${context.tr('Error')}: ${e.toString()}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    if (!mounted) return;

    if (success) {
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr(authProvider.errorMessage ?? '$provider login failed')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final iconColor = Theme.of(context).colorScheme.onSurface;

    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              final isLoading = authProvider.isLoading;

              return Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                         Flexible(
                           child: Image.asset(
                             Theme.of(context).brightness == Brightness.dark
                                 ? "assets/images/fitmate360.png"
                                 : "assets/images/logo_light.png",
                             height: 60,
                           ),
                         ),
                          Row(
                            children: [
                              const LanguageToggleButton(),
                              IconButton(
                                onPressed: () => themeProvider.toggleTheme(),
                                icon: Icon(
                                  themeProvider.isDarkMode
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                  color: iconColor,
                                ),
                              ),
                              // IconButton(
                              //   onPressed: () {},
                              //   icon: Icon(Icons.notifications_none, color: iconColor),
                              // ),
                            ],
                          )
                        ],
                      ),
                      const SizedBox(height: 40),
                      Text(context.tr('Sign In To'), style: AppTextStyles.h2),
                      Text(context.tr('Your Account'), style: AppTextStyles.h2),
                      const SizedBox(height: 40),

                      CustomTextField(
                        controller: _loginCtrl,
                        hintText: context.tr('Email/Phone login'),
                        // prefixIcon: Icons.email_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return context.tr('Email or phone is required');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _passwordCtrl,
                        hintText: context.tr('Password'),
                        isPassword: true,
                        // prefixIcon: Icons.lock_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return context.tr('Password is required');
                          }
                          if (value.length < 6) {
                            return context.tr('Password must be at least 6 characters');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => context.push('/forgot-password'),
                          child: Text(
                            context.tr('Forgot Password?'),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: themeProvider.isDarkMode
                                  ? Colors.white70
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: context.tr('login'),
                        isLoading: isLoading,
                        onPressed: isLoading ? () {} : _handleLogin,
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (v) => setState(() => _rememberMe = v ?? false),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4)),
                                ),
                                Expanded(
                                  child: Text(
                                    context.tr('Remember Me'),
                                    style: AppTextStyles.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => context.go('/register'),
                            icon: Text(
                              context.tr('Register Now'),
                              style: AppTextStyles.bodySmall.copyWith(
                                  color: themeProvider.isDarkMode
                                      ? Colors.white
                                      : Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600),
                            ),
                            label: Icon(Icons.arrow_forward,
                                size: 16,
                                color: themeProvider.isDarkMode
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.primary),
                            style: TextButton.styleFrom(
                              backgroundColor: themeProvider.isDarkMode
                                  ? AppColors.surface
                                  : Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 60),

                      // Row(
                      //   children: [
                      //     SocialLoginButton(
                      //       iconPath: "assets/icons/google.svg",
                      //       label: context.tr("Google"),
                      //       onTap: isLoading ? () {} : () => _handleSocialLogin('GOOGLE'),
                      //     ),
                      //     const SizedBox(width: 12),
                      //     SocialLoginButton(
                      //       iconPath: "assets/icons/facebook.svg",
                      //       label: context.tr("Facebook"),
                      //       onTap: isLoading ? () {} : () => _handleSocialLogin('FACEBOOK'),
                      //     ),
                      //     const SizedBox(width: 12),
                      //     SocialLoginButton(
                      //       iconPath: "assets/icons/x.svg",
                      //       label: context.tr("X"),
                      //       onTap: isLoading ? () {} : () => _handleSocialLogin('X'),
                      //     ),
                      //   ],
                      // ),
                      const SizedBox(height: 40),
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
