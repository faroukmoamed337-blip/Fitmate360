/// App-wide constants. Keep all magic strings and numbers here.
class AppConstants {
  AppConstants._();

  // ── App Info ────────────────────────────────────────────────────────────────
  static const String appName = 'FitMate360';
  static const String appVersion = '1.0.0';

  // ── API ─────────────────────────────────────────────────────────────────────
  static const String baseUrl = 'https://api.fitmate360.com/v1';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ── Secure Storage Keys ──────────────────────────────────────────────────────
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';

  // ── SharedPreferences Keys ───────────────────────────────────────────────────
  static const String themeKey = 'theme_mode';
  static const String localeKey = 'locale';
  static const String onboardingKey = 'onboarding_done';

  // ── Supported Locales ────────────────────────────────────────────────────────
  static const List<String> supportedLocales = ['en', 'ar'];
  static const String defaultLocale = 'en';

  // ── Pagination ───────────────────────────────────────────────────────────────
  static const int pageSize = 20;

  // ── Animation Durations ───────────────────────────────────────────────────────
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // ── Routes ────────────────────────────────────────────────────────────────────
  static const String splashRoute = '/splash';
  static const String onboardingRoute = '/onboarding';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String otpRoute = '/otp';
  static const String homeRoute = '/home';
  static const String workoutsRoute = '/workouts';
  static const String workoutDetailRoute = '/workouts/:id';
  static const String subscriptionRoute = '/subscription';
  static const String profileRoute = '/profile';
}
