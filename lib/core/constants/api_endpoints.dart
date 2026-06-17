/// All API endpoint paths. Append to [AppConstants.baseUrl].
/// All POST unless otherwise noted. Verified against Postman collection.
class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth ─────────────────────────────────────────────────────────────────────
  static const String login          = 'auth/login.php';         // POST
  static const String register       = 'auth/register.php';      // POST
  static const String socialLogin    = 'auth/social-login.php';  // POST
  static const String logout         = 'auth/logout.php';        // POST
  static const String refreshToken   = 'auth/refresh.php';       // POST
  static const String sendOtp        = 'auth/otp/send.php';      // POST
  static const String verifyOtp      = 'auth/verify-otp.php';    // POST
  static const String forgotPassword = 'auth/forgot-password.php'; // POST
  static const String resetPassword  = 'auth/reset-password.php';  // POST
  static const String updateOnboarding = 'auth/update-onboarding.php'; // POST (OAuth users)

  // ── User / Profile ────────────────────────────────────────────────────────────
  static const String profile        = 'user/profile';
  static const String updateProfile  = 'user/profile';
  static const String uploadAvatar   = 'user/avatar';
  static const String changePassword = 'user/change-password';

  // ── Home ──────────────────────────────────────────────────────────────────────
  static const String homePage         = 'home/home.php';           // POST {date}
  static const String homeSummary      = 'home/summary.php';        // POST {date}
  static const String homeActivePrograms = 'home/active-programs.php'; // POST {limit}
  static const String homeTodayWorkout = 'home/todays-workout.php'; // POST {date}

  // ── Programs ──────────────────────────────────────────────────────────────────
  static const String programsList   = 'programs/list.php';    // POST {category_code,difficulty_code,search,page,limit}
  static const String programDetails = 'programs/details.php'; // POST {program_id}
  static const String programEnroll  = 'programs/enroll.php';  // POST {program_id[,make_primary]}
  static const String programPause   = 'programs/pause.php';   // POST {user_program_id,pause_reason,pause_until}
  static const String programResume  = 'programs/resume.php';  // POST {user_program_id}
  static const String programUnenroll = 'programs/unenroll.php'; // POST {user_program_id,unenroll_reason[,notes]}

  // ── Workouts ──────────────────────────────────────────────────────────────────
  // Sprint-1 workflow: start → play → complete-exercise → play → complete
  static const String workoutStart   = 'workouts/start.php';             // POST {user_program_day_id[,repeat_workout]}
  static const String workoutPlay    = 'workouts/play.php';              // POST {user_workout_id,user_workout_exercise_id,user_program_day_id}
  static const String workoutCompleteExercise = 'workouts/complete-exercise.php'; // POST {user_workout_id,user_workout_exercise_id[,sets_completed,actual_reps|actual_duration_sec]}
  static const String workoutComplete = 'workouts/complete.php';         // POST {user_workout_id[,user_program_day_id,finish_mode,total_duration_spent_sec,difficulty_feedback,user_rating,notes]}
  static const String workoutSummary = 'workouts/summary.php';           // POST {user_workout_id}
  static const String workoutHistory = 'workouts/history.php';           // POST {date_from,date_to,status,page,limit}
  static const String workoutCalendar = 'workouts/calendar.php';         // POST {month,year}
  static const String workoutSkipDay = 'workouts/skip-day.php';          // POST {user_program_day_id,skip_reason[,notes]}
  static const String workoutSkipExercise = 'workouts/skip-exercise.php'; // POST {user_workout_id,user_workout_exercise_id,skip_reason}
  static const String workoutUndoSkipExercise = 'workouts/undo-skip-exercise.php'; // POST {user_workout_id,user_workout_exercise_id}
  static const String workoutSwapExercise = 'workouts/swap-exercise.php'; // POST {user_workout_id,user_workout_exercise_id,alternative_exercise_id[,swap_reason]}
  static const String workoutModifyExercise = 'workouts/modify-exercise.php'; // POST {user_workout_id,user_workout_exercise_id,...}
  static const String workoutAdaptExercise = 'workouts/adapt-exercise.php'; // POST {user_workout_id,user_workout_exercise_id,reason,...}
  static const String workoutInjuries = 'workouts/injuries.php';         // POST
  static const String workoutInjuriesStatus = 'workouts/injuries-status.php'; // POST
  static const String workoutInjuriesResolve = 'workouts/injuries-resolve.php'; // POST

  // ── Sprint-1 Screen Aggregates ────────────────────────────────────────────────
  static const String workoutsScreen    = 'workouts/workouts.php';          // POST {date}
  static const String workoutProgramsScreen = 'workouts/workout-programs.php'; // POST {date}

  // ── Legacy / Existing Endpoints ──────────────────────────────────────────────
  static const String workouts          = 'workouts';
  static const String workoutDetail     = 'workouts/{id}';
  static const String favoriteWorkouts  = 'workouts/favorites';
  static const String workoutCategories = 'workouts/categories';

  // ── Tips ──────────────────────────────────────────────────────────────────────
  static const String dailyTip = 'tips/daily.php'; // POST {date}

  // ── Body Progress ─────────────────────────────────────────────────────────────
  static const String bodyProgress     = 'users/body-progess.php';      // POST {limit}  (typo in API as-is)
  static const String bodyProgressSave = 'users/body-progress-save.php'; // POST

  // ── Dictionary ───────────────────────────────────────────────────────────────
  // POST with {"group_name": "<group>"} or {"def_code": "<code>"}
  static const String dictionary = 'lookup/dictionary.php';
}

