import 'package:flutter_dotenv/flutter_dotenv.dart';

/// App-wide constants. Keep all magic strings and numbers here.
class AppConstants {
  AppConstants._();

  // ── App Info ────────────────────────────────────────────────────────────────
  static String get appName => dotenv.env['APP_NAME'] ?? 'FitMate360';
  static const String appVersion = '1.0.0';

  // ── API ─────────────────────────────────────────────────────────────────────
  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'https://maakpay.com/fitmate360-backend/api/v1/';
  static const Duration connectTimeout = Duration(seconds: 90);
  static const Duration receiveTimeout = Duration(seconds: 90);

  // ── Secure Storage Keys ──────────────────────────────────────────────────────
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String userFullnameKey = 'user_fullname';
  static const String userEmailKey = 'user_email';
  static const String userPhoneKey = 'user_phone';
  static const String userPhoneCountryCodeKey = 'user_phone_country_code';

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
  static const String mealRoute = '/meal';
  static const String aiCoachRoute = '/ai_coach';
  static const String programsRoute = '/programs';
  static const String programDetailsRoute = '/programs/:id';
}
