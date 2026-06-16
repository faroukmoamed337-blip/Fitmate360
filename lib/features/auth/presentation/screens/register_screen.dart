import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_localizations.dart';
import '../providers/onboarding_provider.dart';
import 'register_step1_basic_info.dart';
import 'register_step2_account_setup.dart';
import 'register_step3_physical_stats.dart';
import 'register_step4_fitness_level.dart';
import 'register_step5_workout_prefs.dart';

/// Orchestrates all 5 registration steps via a [PageView].
///
/// Each step widget reads/writes directly to [OnboardingProvider] — no
/// [RegisterFormData] is passed between screens. The [PageView] controls
/// navigation; steps call [onNext] / [onBack] callbacks to advance/retreat.
///
/// On step 5 finish → [OnboardingProvider.submitRegistration] fires the
/// single POST to `auth/register.php`.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  static const int _totalSteps = 5;

  // ── Navigation ─────────────────────────────────────────────────────────────

  void _next() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    }
  }

  void _back() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    } else {
      context.go(AppConstants.loginRoute);
    }
  }

  // ── API Call (step 5) ───────────────────────────────────────────────────────

  /// Step 5 calls this after saving its own data into [OnboardingProvider].
  Future<void> _submitRegistration() async {
    final provider = context.read<OnboardingProvider>();

    final success = await provider.submitRegistration();

    if (!mounted) return;

    if (success) {
      provider.reset(); // clean up form data for any future registration

      // Navigate to LoginScreen, clearing the entire back-stack
      context.go(AppConstants.loginRoute);

      // Show a styled success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Registration completed successfully. Please login.'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: const Color(0xFF2E7D32), // Material green[800]
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          duration: const Duration(seconds: 4),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage != null
                ? context.tr(provider.errorMessage!)
                : context.tr('Registration failed. Please try again.'),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFC62828), // Material red[800]
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Steps PageView ────────────────────────────────────────────────
          PageView(
            controller: _pageController,
            // Swipe disabled — all navigation goes through validated buttons
            physics: const NeverScrollableScrollPhysics(),
            children: [
              RegisterStep1BasicInfo(onNext: _next,  onBack: _back),
              RegisterStep2AccountSetup(onNext: _next,  onBack: _back),
              RegisterStep3PhysicalStats(onNext: _next,  onBack: _back),
              RegisterStep4FitnessLevel(onNext: _next,  onBack: _back),
              RegisterStep5WorkoutPreferences(
                onBack: _back,
                onFinish: _submitRegistration,
              ),
            ],
          ),

          // ── Loading overlay (shown while API call is in-flight) ────────────
          Selector<OnboardingProvider, bool>(
            selector: (_, p) => p.isLoading,
            builder: (_, isLoading, __) => isLoading
                ? const Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black45,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
