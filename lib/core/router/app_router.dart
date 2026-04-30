import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/workouts/presentation/pages/workouts_page.dart';
import '../../features/workouts/presentation/pages/workout_detail_page.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../shared/widgets/main_shell.dart';

/// App-wide GoRouter configuration with redirect guards.
class AppRouter {
  AppRouter._();

  static GoRouter router(BuildContext context) => GoRouter(
        initialLocation: AppConstants.splashRoute,
        debugLogDiagnostics: true,
        redirect: (context, state) {
          final auth = context.read<AuthProvider>();
          final isLoggedIn = auth.isAuthenticated;
          final isOnSplash = state.matchedLocation == AppConstants.splashRoute;
          final isOnAuth = [
            AppConstants.loginRoute,
            AppConstants.registerRoute,
            AppConstants.otpRoute,
          ].contains(state.matchedLocation);

          if (isOnSplash) return null; // Let splash decide
          if (!isLoggedIn && !isOnAuth) return AppConstants.loginRoute;
          if (isLoggedIn && isOnAuth) return AppConstants.homeRoute;
          return null;
        },
        routes: [
          // Splash
          GoRoute(
            path: AppConstants.splashRoute,
            builder: (_, __) => const SplashPage(),
          ),

          // Auth routes (no shell)
          GoRoute(
            path: AppConstants.loginRoute,
            builder: (_, __) => const LoginPage(),
          ),
          GoRoute(
            path: AppConstants.registerRoute,
            builder: (_, __) => const RegisterPage(),
          ),
          GoRoute(
            path: AppConstants.otpRoute,
            builder: (context, state) {
              final email = state.extra as String? ?? '';
              return OtpPage(email: email);
            },
          ),

          // Main app shell (bottom nav)
          ShellRoute(
            builder: (context, state, child) => MainShell(child: child),
            routes: [
              GoRoute(
                path: AppConstants.homeRoute,
                builder: (_, __) => const HomePage(),
              ),
              GoRoute(
                path: AppConstants.workoutsRoute,
                builder: (_, __) => const WorkoutsPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        WorkoutDetailPage(id: state.pathParameters['id']!),
                  ),
                ],
              ),
              GoRoute(
                path: AppConstants.subscriptionRoute,
                builder: (_, __) => const SubscriptionPage(),
              ),
              GoRoute(
                path: AppConstants.profileRoute,
                builder: (_, __) => const ProfilePage(),
              ),
            ],
          ),
        ],
      );
}
