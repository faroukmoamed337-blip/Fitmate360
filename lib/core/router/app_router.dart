import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/workouts/presentation/pages/workouts_screen.dart';
import '../../features/workouts/presentation/pages/workout_detail_page.dart';
import '../../features/workouts/presentation/pages/workout_programs_screen.dart';
import '../../features/workouts/presentation/pages/program_details_screen.dart';
import '../../features/workouts/presentation/pages/workout_player_screen.dart';
import '../../features/workouts/presentation/pages/workout_complete_page.dart';
import '../../features/workouts/presentation/pages/workout_history_screen.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/meal/presentation/pages/meal_screen.dart';
import '../../features/ai_coach/presentation/pages/ai_coach_screen.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/splash/presentation/health_tips_page.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../shared/widgets/main_shell.dart';

/// App-wide GoRouter configuration with redirect guards.
/// This is the ONLY router file in the project — do NOT create another one.
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: AppConstants.splashRoute,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final auth = context.read<AuthProvider>();
      final isLoggedIn = auth.isAuthenticated;
      final isOnSplash = state.matchedLocation == AppConstants.splashRoute;
      final isOnAuth = [
        AppConstants.loginRoute,
        AppConstants.registerRoute,
        '/HealthTipsPage',
        AppConstants.onboardingRoute,
        '/forgot-password',
        '/verify-otp',
        '/reset-password',
      ].contains(state.matchedLocation);

      if (isOnSplash) return null; // Let splash decide
      if (!isLoggedIn && !isOnAuth) return AppConstants.loginRoute;
      if (isLoggedIn && isOnAuth) return AppConstants.homeRoute;
      return null;
    },
    routes: [
      // ── Splash ────────────────────────────────────────────────────────────
      GoRoute(
        path: AppConstants.splashRoute,
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: '/HealthTipsPage',
        builder: (_, __) => const HealthTipsPage(),
      ),
      GoRoute(
        path: AppConstants.onboardingRoute,
        builder: (_, __) => const OnboardingScreen(),
      ),

      // ── Auth routes (outside shell — no bottom nav) ───────────────────────
      GoRoute(
        path: AppConstants.loginRoute,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.registerRoute,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (_, state) => OtpVerificationScreen(email: state.extra as String),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          return ResetPasswordScreen(email: extra['email'] as String, otp: extra['otp'] as String);
        },
      ),

      // ── Main app shell (with CustomBottomNavBar) ──────────────────────────
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // index 0 – Home
          GoRoute(
            path: AppConstants.homeRoute,
            builder: (_, __) => const HomePage(),
          ),
          // index 1 – Workouts
          GoRoute(
            path: AppConstants.workoutsRoute,
            builder: (_, __) => const WorkoutsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    WorkoutDetailPage(id: state.pathParameters['id']!),
              ),
            ],
          ),
          // index 2 – Meal
          GoRoute(
            path: AppConstants.mealRoute,
            builder: (_, __) => const MealScreen(),
          ),
          // index 3 – AI Coach
          GoRoute(
            path: AppConstants.aiCoachRoute,
            builder: (_, __) => const AiCoachScreen(),
          ),
          // index 4 – Profile
          GoRoute(
            path: AppConstants.profileRoute,
            builder: (_, __) => const ProfilePage(),
          ),
          // Subscription (no nav-bar tab, still inside shell)
          GoRoute(
            path: AppConstants.subscriptionRoute,
            builder: (_, __) => const SubscriptionPage(),
          ),
          // Programs list
          GoRoute(
            path: AppConstants.programsRoute,
            builder: (_, __) => const WorkoutProgramsScreen(),
          ),
          // Program details
          GoRoute(
            path: '/programs/:id',
            builder: (_, state) => ProgramDetailsScreen(
              programId: int.tryParse(state.pathParameters['id'] ?? '0') ?? 0,
            ),
          ),
          // Workout Player
          GoRoute(
            path: '/workout-player',
            builder: (_, state) {
              return const WorkoutPlayerScreen();
            },
          ),
          // Workout Complete
          GoRoute(
            path: '/workout-complete',
            builder: (_, state) {
              final extra = state.extra as Map<String, dynamic>? ?? {};
              return WorkoutCompletePage(
                userWorkoutId: extra['userWorkoutId'] as int?,
                totalDurationSpentSec: extra['totalDurationSpentSec'] as int?,
                finishMode: extra['finishMode'] as String?,
                nextProgramDayId: extra['nextProgramDayId'] as int?,
              );
            },
          ),
          // Workout History
          GoRoute(
            path: '/workout-history',
            builder: (_, __) => const WorkoutHistoryScreen(),
          ),
        ],
      ),
    ],
  );
}
