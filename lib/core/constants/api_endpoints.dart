/// All API endpoint paths. Append to [AppConstants.baseUrl].
class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth ─────────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/otp/verify';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // ── User / Profile ────────────────────────────────────────────────────────────
  static const String profile = '/user/profile';
  static const String updateProfile = '/user/profile';
  static const String uploadAvatar = '/user/avatar';
  static const String changePassword = '/user/change-password';

  // ── Workouts ──────────────────────────────────────────────────────────────────
  static const String workouts = '/workouts';
  static const String workoutDetail = '/workouts/{id}';
  static const String exercises = '/exercises';
  static const String exerciseDetail = '/exercises/{id}';
  static const String workoutCategories = '/workouts/categories';
  static const String favoriteWorkouts = '/workouts/favorites';

  // ── Subscription / Plans ──────────────────────────────────────────────────────
  static const String plans = '/plans';
  static const String subscribe = '/plans/subscribe';
  static const String userSubscription = '/plans/my-subscription';
  static const String cancelSubscription = '/plans/cancel';

  // ── Home / Dashboard ─────────────────────────────────────────────────────────
  static const String dashboard = '/dashboard';
  static const String todayWorkout = '/dashboard/today';
  static const String progress = '/dashboard/progress';
}
