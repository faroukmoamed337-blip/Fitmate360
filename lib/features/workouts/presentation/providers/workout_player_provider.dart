import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/workout_session_entities.dart';
import '../../domain/repositories/workout_player_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Status enum
// ─────────────────────────────────────────────────────────────────────────────

enum WorkoutPlayerStatus {
  idle,
  loading,
  active,
  resting,
  paused,
  /// complete.php was called successfully — safe to navigate to complete screen.
  completed,
  error,
}

// ─────────────────────────────────────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutPlayerProvider extends ChangeNotifier {
  final WorkoutPlayerRepository _repository;

  WorkoutPlayerProvider(this._repository);

  // ── State ──────────────────────────────────────────────────────────────────

  WorkoutPlayerStatus _status = WorkoutPlayerStatus.idle;
  String? _errorMessage;

  // Full play.php session (current exercise + actions + progress + …)
  WorkoutPlaySessionEntity? _session;

  // Completion data (from complete.php)
  WorkoutCompletionEntity? _completion;

  // Timer
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _isResting = false;

  // Tracking
  DateTime? _workoutStartTime;
  String? _finishMode;

  // ── Getters ────────────────────────────────────────────────────────────────

  WorkoutPlayerStatus get status  => _status;
  bool get isLoading  => _status == WorkoutPlayerStatus.loading;
  bool get isActive   => _status == WorkoutPlayerStatus.active;
  bool get isPaused   => _status == WorkoutPlayerStatus.paused;
  bool get isResting  => _status == WorkoutPlayerStatus.resting;
  bool get hasError   => _status == WorkoutPlayerStatus.error;
  String? get errorMessage => _errorMessage;

  /// True only AFTER complete.php returned successfully.
  bool get isCompleted => _status == WorkoutPlayerStatus.completed;

  WorkoutPlaySessionEntity? get session    => _session;
  WorkoutCompletionEntity?  get completion => _completion;

  SessionExerciseEntity? get currentExercise  => _session?.currentExercise;
  SessionExerciseEntity? get nextExercise     => _session?.nextExercise;
  SessionExerciseEntity? get previousExercise => _session?.previousExercise;
  WorkoutActionsEntity?  get actions          => _session?.actions;
  WorkoutProgressEntity? get progress         => _session?.progress;

  int get remainingSeconds => _remainingSeconds;
  String get formattedTimer {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get totalDurationSpentSec {
    if (_workoutStartTime == null) return 0;
    return DateTime.now().difference(_workoutStartTime!).inSeconds;
  }

  String? get finishMode => _finishMode;

  // ── 1. Start Workout ───────────────────────────────────────────────────────
  // POST /workouts/start.php  { user_program_day_id }
  // → read next_api + next_payload → immediately call play.php

  Future<void> startWorkout({int? userProgramDayId, int? workoutId}) async {
    _status = WorkoutPlayerStatus.loading;
    _errorMessage = null;
    _session = null;
    _completion = null;
    _finishMode = null;
    notifyListeners();

    debugPrint('\n=== START WORKOUT FLOW ===');
    debugPrint('Calling startWorkout');
    debugPrint('➡️ start.php request: userProgramDayId=$userProgramDayId, workoutId=$workoutId');
    final result = await _repository.startWorkout(
      userProgramDayId: userProgramDayId,
      workoutId: workoutId,
    );

    if (result is Success<WorkoutStartEntity>) {
      final startEntity = result.data;
      debugPrint('⬅️ start.php response: SUCCESS');
      debugPrint('   next_api=${startEntity.nextApi}');
      debugPrint('   next_payload=${startEntity.nextPayload}');
      
      // Use the exact next_payload and next_api returned by start.php
      if (startEntity.nextApi != null && startEntity.nextPayload != null) {
        await _play(startEntity.nextPayload!, api: startEntity.nextApi!);
      } else {
        _errorMessage = "Missing next api or payload from server";
        _status = WorkoutPlayerStatus.error;
        notifyListeners();
      }
    } else if (result is Failure<WorkoutStartEntity>) {
      debugPrint('⬅️ start.php response: FAILURE (${result.exception})');
      _errorMessage = _errorMsg(result.exception);
      _status = WorkoutPlayerStatus.error;
      notifyListeners();
    }
  }

  // ── 2. Play (internal) ─────────────────────────────────────────────────────
  // Calls play.php with the exact payload provided by the backend.
  // Used after start, after complete-exercise, and for prev/next navigation.

  Future<void> _play(Map<String, dynamic> payload, {required String api}) async {
    _status = WorkoutPlayerStatus.loading;
    notifyListeners();

    debugPrint('➡️ play.php request: api=$api payload=$payload');
    final result = await _repository.playWorkout(api: api, payload: payload);

    if (result is Success<WorkoutPlaySessionEntity>) {
      final session = result.data;
      _session = session;
      _workoutStartTime ??= DateTime.now();

      debugPrint('⬅️ play.php response: SUCCESS');
      debugPrint(
        'Final Exercise Action => '
        'code=${session.primaryAction.code}, '
        'api=${session.primaryAction.api}, '
        'payload=${session.primaryAction.payload}'
      );
      debugPrint(
        'Verify Data => '
        'user_workout_exercise_id=${session.currentExercise.userWorkoutExerciseId}, '
        'completed_exercises=${session.progress.completedExercises}, '
        'total_exercises=${session.progress.totalExercises}, '
        'primary_action.code=${session.primaryAction.code}, '
        'primary_action.api=${session.primaryAction.api}'
      );

      _status = WorkoutPlayerStatus.active;
      _isResting = false;
      _startExerciseTimer();
      _persistSession();
    } else if (result is Failure<WorkoutPlaySessionEntity>) {
      debugPrint('⬅️ play.php response: FAILURE (${result.exception})');
      _errorMessage = _errorMsg(result.exception);
      _status = WorkoutPlayerStatus.error;
    }

    notifyListeners();
  }

  // ── 3. Mark As Complete ────────────────────────────────────────────────────
  // Sends primary_action.payload to complete-exercise.php.
  // Uses actions.next_exercise.payload to navigate to the next exercise.
  // When is_workout_ready_to_finish == true → calls complete.php.

  Future<void> completeExercise({
    int? setsCompleted,
    int? actualReps,
    int? actualDurationSec,
  }) async {
    final session = _session;
    if (session == null) return;

    final primaryAction = session.primaryAction;
    final ex = session.currentExercise;

    debugPrint(
      'Completion Action: '
      'code=${primaryAction.code}, '
      'api=${primaryAction.api}, '
      'payload=${primaryAction.payload}'
    );

    final api = primaryAction.api;
    if (api == null || api.isEmpty) {
      debugPrint('⚠️ primaryAction.api is missing — cannot execute action.');
      return;
    }

    // Compute elapsed time for timer-based exercises
    final elapsed = ex.isTimerBased
        ? (ex.plannedDurationSec ?? 0) - _remainingSeconds
        : 0;
    _stopTimer();

    _status = WorkoutPlayerStatus.loading;
    notifyListeners();

    final result = await _repository.completeExercise(
      api: api,
      primaryActionPayload: primaryAction.payload,
      setsCompleted: setsCompleted ?? ex.plannedSets,
      actualReps: ex.isTimerBased ? null : (actualReps ?? ex.plannedReps),
      actualDurationSec: ex.isTimerBased ? elapsed : null,
    );

    await _handleTransitionalResult(result, 'complete-exercise (api: $api)');
  }

  Future<void> _handleTransitionalResult(
      Result<WorkoutTransitionalEntity> result, String actionName) async {
    if (result is Success<WorkoutTransitionalEntity>) {
      final transitional = result.data;
      debugPrint(
        '✅ $actionName → '
        'is_ready_to_finish=${transitional.isWorkoutReadyToFinish} '
        'next_api=${transitional.nextApi}',
      );

      if (transitional.isWorkoutReadyToFinish &&
          transitional.nextPayload != null &&
          transitional.nextApi != null &&
          transitional.nextApi!.contains('complete.php')) {
        debugPrint(
          '🏁 is_workout_ready_to_finish=true → calling complete.php '
          'with payload=${transitional.nextPayload}',
        );
        await _finish(transitional.nextPayload!, api: transitional.nextApi!);
        return;
      }

      final nextPayload =
          transitional.actions.nextExercise?.payload ?? transitional.nextPayload;
      final nextApi =
          transitional.actions.nextExercise?.api ?? transitional.nextApi;
          
      if (nextPayload != null && nextPayload.isNotEmpty && nextApi != null) {
        debugPrint('➡ calling play.php with nextPayload=$nextPayload');
        await _play(nextPayload, api: nextApi);
      } else {
        _errorMessage = "Missing next payload from server";
        _status = WorkoutPlayerStatus.error;
        notifyListeners();
      }
    } else if (result is Failure<WorkoutTransitionalEntity>) {
      _errorMessage = _errorMsg(result.exception);
      _status = WorkoutPlayerStatus.error;
      debugPrint('❌ $actionName failed: $_errorMessage');
      notifyListeners();
    }
  }

  // ── 4. Finish Workout (complete.php) ───────────────────────────────────────
  // Called ONLY when is_workout_ready_to_finish == true
  // OR when the user explicitly presses "Finish Early".

  Future<void> _finish(Map<String, dynamic> payload, {required String api}) async {
    _status = WorkoutPlayerStatus.loading;
    notifyListeners();

    final finalPayload = Map<String, dynamic>.from(payload);
    if (_finishMode != null) finalPayload['finish_mode'] = _finishMode;
    finalPayload['total_duration_spent_sec'] = totalDurationSpentSec;

    final result = await _repository.finishWorkout(api: api, payload: finalPayload);

    if (result is Success<WorkoutCompletionEntity>) {
      final completion = result.data;
      _completion = completion;
      _stopTimer();
      _clearPersistedSession();
      _status = WorkoutPlayerStatus.completed;

      debugPrint(
        '🏆 complete.php → status=${completion.status} '
        'calories=${completion.caloriesBurned} '
        'points=${completion.pointsEarned} '
        'next_program_day_id=${completion.nextProgramDayId}',
      );
    } else if (result is Failure<WorkoutCompletionEntity>) {
      _errorMessage = _errorMsg(result.exception);
      _status = WorkoutPlayerStatus.error;
      debugPrint('❌ complete.php failed: $_errorMessage');
    }

    notifyListeners();
  }

  // ── Finish Early (partial) ─────────────────────────────────────────────────

  Future<void> finishWorkoutEarly() async {
    final session = _session;
    if (session == null) return;

    final finishPartial = session.actions.finishPartial;
    final api = finishPartial?.api;
    if (finishPartial == null || api == null) {
      debugPrint('⚠️  actions.finish_partial or api not available');
      return;
    }

    _finishMode = 'partial';
    await _finish(finishPartial.payload, api: api);
  }

  // ── Skip Exercise ──────────────────────────────────────────────────────────
  // Uses actions.skip.payload

  Future<void> skipExercise({String? skipReason}) async {
    final session = _session;
    if (session == null) return;

    final skipAction = session.actions.skip;
    final api = skipAction?.api;
    if (skipAction == null || api == null) {
      debugPrint('⚠️  actions.skip or api not available — cannot skip');
      return;
    }

    _stopTimer();
    _status = WorkoutPlayerStatus.loading;
    notifyListeners();

    debugPrint(
      '⏭ skipExercise — payload=${skipAction.payload} reason=$skipReason',
    );

    final result = await _repository.skipExercise(
      api: api,
      skipPayload: skipAction.payload,
      skipReason: skipReason,
    );

    await _handleTransitionalResult(result, 'skip-exercise.php');
  }

  // ── Swap Exercise ──────────────────────────────────────────────────────────

  Future<void> swapExercise({required int alternativeExerciseId}) async {
    final session = _session;
    if (session == null) return;

    final swapAction = session.actions.swapExercise;
    final api = swapAction?.api;
    if (swapAction == null || api == null) {
      debugPrint('⚠️  actions.swap_exercise or api not available');
      return;
    }

    _stopTimer();
    _status = WorkoutPlayerStatus.loading;
    notifyListeners();

    debugPrint(
      '🔄 swapExercise — payload=${swapAction.payload} '
      'alternativeExerciseId=$alternativeExerciseId',
    );

    final result = await _repository.swapExercise(
      api: api,
      swapPayload: swapAction.payload,
      alternativeExerciseId: alternativeExerciseId,
    );

    await _handleTransitionalResult(result, 'swap-exercise.php');
  }

  // ── Navigate Previous / Next ───────────────────────────────────────────────

  Future<void> goToPreviousExercise() async {
    final prevAction = _session?.actions.previousExercise;
    final prevPayload = prevAction?.payload;
    final prevApi = prevAction?.api;
    if (prevPayload == null || prevApi == null) {
      debugPrint('⚠️  actions.previous_exercise or api not available');
      return;
    }
    debugPrint('⬅ goToPreviousExercise payload=$prevPayload');
    await _play(prevPayload, api: prevApi);
  }

  Future<void> goToNextExercise() async {
    final nextAction = _session?.actions.nextExercise;
    final nextPayload = nextAction?.payload;
    final nextApi = nextAction?.api;
    if (nextPayload == null || nextApi == null) {
      debugPrint('⚠️  actions.next_exercise or api not available');
      return;
    }
    debugPrint('➡ goToNextExercise payload=$nextPayload');
    await _play(nextPayload, api: nextApi);
  }

  // ── Skip Day ───────────────────────────────────────────────────────────────

  Future<bool> skipDay({
    required int userProgramDayId,
    required String skipReason,
    String? notes,
  }) async {
    final result = await _repository.skipDay(
      userProgramDayId: userProgramDayId,
      skipReason: skipReason,
      notes: notes,
    );
    if (result is Success<void>) return true;
    if (result is Failure<void>) {
      _errorMessage = _errorMsg(result.exception);
      notifyListeners();
    }
    return false;
  }

  // ── Pause / Resume ─────────────────────────────────────────────────────────

  void clearError() {
    if (_status == WorkoutPlayerStatus.error) {
      _errorMessage = null;
      _status = WorkoutPlayerStatus.active;
      notifyListeners();
    }
  }

  void pauseWorkout() {
    if (_status != WorkoutPlayerStatus.active &&
        _status != WorkoutPlayerStatus.resting) return;
    _stopTimer();
    _status = WorkoutPlayerStatus.paused;
    notifyListeners();
  }

  void resumeWorkout() {
    if (_status != WorkoutPlayerStatus.paused) return;
    if (_isResting) {
      _status = WorkoutPlayerStatus.resting;
      _resumeTimer(_onRestTick);
    } else {
      _status = WorkoutPlayerStatus.active;
      _resumeTimer(_onExerciseTick);
    }
    notifyListeners();
  }

  // ── Skip Rest Period ───────────────────────────────────────────────────────

  void skipRest() {
    if (!_isResting) return;
    _stopTimer();
    _isResting = false;
    _status = WorkoutPlayerStatus.active;
    notifyListeners();
  }

  // ── Reset ──────────────────────────────────────────────────────────────────

  void resetSession() {
    _stopTimer();
    _session = null;
    _completion = null;
    _isResting = false;
    _remainingSeconds = 0;
    _finishMode = null;
    _errorMessage = null;
    _workoutStartTime = null;
    _status = WorkoutPlayerStatus.idle;
    notifyListeners();
  }

  // ── Session Restore ────────────────────────────────────────────────────────

  static const _kSessionKey = 'workout_session_v2';

  Future<bool> tryRestoreSession(int targetUserProgramDayId) async {
    debugPrint('Trying to restore session');
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kSessionKey);
      if (raw == null) return false;

      final map = jsonDecode(raw) as Map<String, dynamic>;
      final savedVersion = map['version'] as int? ?? 0;
      // Invalidate caches from old schema
      if (savedVersion < 2) {
        await prefs.remove(_kSessionKey);
        return false;
      }

      final replayPayload = map['replayPayload'] as Map<String, dynamic>?;
      final replayApi = map['replayApi'] as String?;
      debugPrint('Cached replay payload: $replayPayload');
      if (replayPayload != null) {
        debugPrint('Restored user_workout_id: ${replayPayload['user_workout_id']}');
      }
      if (replayPayload == null || replayApi == null) return false;

      // Validate that the cached session is for the same userProgramDayId we are trying to launch
      final cachedDayIdValue = replayPayload['user_program_day_id'];
      final cachedDayId = cachedDayIdValue != null ? int.tryParse(cachedDayIdValue.toString()) : null;
      debugPrint('Restoring session: targetUserProgramDayId=$targetUserProgramDayId, cachedDayId=$cachedDayId');
      if (cachedDayId != null && cachedDayId != targetUserProgramDayId) {
        return false;
      }

      await _play(replayPayload, api: replayApi);
      return _status == WorkoutPlayerStatus.active;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persistSession() async {
    final session = _session;
    if (session == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      // Persist minimal payload to re-play current exercise on restore
      final p = session.primaryAction.payload;
      final api = '/api/v1/workouts/play.php';
      
      final replayPayload = {
        'user_workout_id': p['user_workout_id'],
        'user_workout_exercise_id': p['user_workout_exercise_id'],
        'user_program_day_id': p['user_program_day_id'],
      };
      debugPrint('Persisting session for user_program_day_id=${p['user_program_day_id']}');
      await prefs.setString(
        _kSessionKey,
        jsonEncode({
          'version': 3, // Bumped version to include api
          'replayPayload': replayPayload,
          'replayApi': api,
        }),
      );
    } catch (_) {}
  }

  Future<void> _clearPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kSessionKey);
    } catch (_) {}
  }

  // ── Timer ──────────────────────────────────────────────────────────────────

  void _startExerciseTimer() {
    final ex = currentExercise;
    if (ex == null || !ex.isTimerBased) {
      _remainingSeconds = 0;
      return;
    }
    _remainingSeconds = ex.plannedDurationSec ?? 0;
    _resumeTimer(_onExerciseTick);
  }

  void _resumeTimer(void Function(Timer) cb) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), cb);
  }

  void _onExerciseTick(Timer t) {
    if (_remainingSeconds <= 0) {
      t.cancel();
      // Auto-complete timer exercises
      completeExercise(
        actualDurationSec: currentExercise?.plannedDurationSec ?? 0,
      );
      return;
    }
    _remainingSeconds--;
    notifyListeners();
  }

  void _onRestTick(Timer t) {
    if (_remainingSeconds <= 0) {
      t.cancel();
      _isResting = false;
      _status = WorkoutPlayerStatus.active;
      _startExerciseTimer();
      notifyListeners();
      return;
    }
    _remainingSeconds--;
    notifyListeners();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  // ── Error Formatting ───────────────────────────────────────────────────────

  String _errorMsg(Exception e) {
    if (e is AppException) return e.message;
    return 'An error occurred. Please try again.';
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
