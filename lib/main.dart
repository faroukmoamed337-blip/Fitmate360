import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/constants/asset_constants.dart';
import 'core/localization/locale_provider.dart';
import 'core/localization/app_localizations.dart';
import 'core/network/dio_client.dart';
import 'core/services/token_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/providers/onboarding_provider.dart';
import 'features/home/data/repositories/home_repository_impl.dart';
import 'features/home/presentation/providers/home_provider.dart';
import 'features/workouts/data/repositories/workout_dashboard_repository_impl.dart';
import 'features/workouts/presentation/providers/workout_dashboard_provider.dart';
import 'features/workouts/data/repositories/programs_repository_impl.dart';
import 'features/workouts/presentation/providers/programs_provider.dart';
import 'features/workouts/data/repositories/workout_player_repository_impl.dart';
import 'features/workouts/presentation/providers/workout_player_provider.dart';
import 'features/workouts/data/repositories/workout_complete_repository_impl.dart';
import 'features/workouts/presentation/providers/workout_complete_provider.dart';
import 'features/workouts/presentation/providers/workout_history_provider.dart';
import 'shared/data/repositories/lookup_repository_impl.dart';
import 'shared/presentation/providers/lookup_provider.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  // ── 1. Locale (needed before Dio so the interceptor has a live getter) ────
  final localeProvider = LocaleProvider();
  await localeProvider.loadLocale();

  // ── 2. Dio client ─────────────────────────────────────────────────────────
  DioClient.instance.init(
    localeGetter: () => localeProvider.acceptLanguage,
  );

  // ── 3. Shared services ────────────────────────────────────────────────────
  final tokenService = TokenService();
  final authRepo = AuthRepositoryImpl(tokenService: tokenService);
  final homeRepo = HomeRepositoryImpl();

  runApp(
    MultiProvider(
      providers: [
        // ── Core ───────────────────────────────────────────────────────────
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        // ── Auth ───────────────────────────────────────────────────────────
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepo)..checkAuth(),
        ),

        // ── Onboarding (registration multi-step) ──────────────────────────
        ChangeNotifierProvider(
          create: (_) => OnboardingProvider(authRepo),
        ),

        // ── Home ───────────────────────────────────────────────────────────
        ChangeNotifierProvider(
          create: (_) => HomeProvider(homeRepo),
        ),

        // ── Workouts Dashboard ─────────────────────────────────────────────
        ChangeNotifierProvider(
          create: (_) => WorkoutDashboardProvider(WorkoutDashboardRepositoryImpl()),
        ),

        // ── Programs (list + details + enroll) ────────────────────────────
        ChangeNotifierProvider(
          create: (_) => ProgramsProvider(ProgramsRepositoryImpl()),
        ),

        // ── Workout Player ───────────────────────────────────────────────
        ChangeNotifierProvider(
          create: (_) => WorkoutPlayerProvider(WorkoutPlayerRepositoryImpl()),
        ),

        // ── Workout Complete ─────────────────────────────────────────────
        ChangeNotifierProvider(
          create: (_) => WorkoutCompleteProvider(WorkoutCompleteRepositoryImpl()),
        ),

        // ── Workout History ─────────────────────────────────────────────
        ChangeNotifierProvider(
          create: (_) => WorkoutHistoryProvider(repository: WorkoutDashboardRepositoryImpl()),
        ),

        // ── Global Lookups ───────────────────────────────────────────────
        ChangeNotifierProvider(
          create: (_) => LookupProvider(LookupRepositoryImpl())..loadDictionary(),
        ),
      ],
      child: const FitMateApp(),
    ),
  );
}

class FitMateApp extends StatelessWidget {
  const FitMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, child) {
        return MaterialApp.router(
          title: 'FitMate 360',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(isArabic: localeProvider.isArabic),
          darkTheme: AppTheme.darkTheme(isArabic: localeProvider.isArabic),
          themeMode: themeProvider.themeMode,
          locale: localeProvider.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [     
            Locale('en', 'US'),
            Locale('ar', 'KW'),
            Locale('en'),
            Locale('ar'),
          ],
          routerConfig: AppRouter.router,
          builder: (context, child) {
            return _AppBackground(child: child ?? const SizedBox.shrink());
          },
        );
      },
    );
  }
}

/// Paints the theme-aware full-screen background behind the entire app.
class _AppBackground extends StatelessWidget {
  const _AppBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    final backgroundImage = brightness == Brightness.dark
        ? AssetConstants.backgroundDark
        : AssetConstants.backgroundLight;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            backgroundImage,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: brightness == Brightness.dark
                    ? [
                        Colors.black.withValues(alpha: 0.10),
                        Colors.black.withValues(alpha: 0.40),
                      ]
                    : [
                        Colors.black.withValues(alpha: 0.02),
                        Colors.black.withValues(alpha: 0.12),
                      ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
