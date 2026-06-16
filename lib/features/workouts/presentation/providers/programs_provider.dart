import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/program_entities.dart';
import '../../domain/repositories/programs_repository.dart';

enum ProgramsState { initial, loading, loaded, error }

enum ProgramDetailsState { initial, loading, loaded, error }

class ProgramsProvider extends ChangeNotifier {
  final ProgramsRepository _repository;

  ProgramsProvider(this._repository);

  // ── Programs List State ────────────────────────────────────────────────────
  ProgramsState _state = ProgramsState.initial;
  String? _errorMessage;

  List<ProgramEntity> _allPrograms = [];
  List<ProgramEntity> _recommended = [];
  List<ProgramEntity> _active = [];
  Map<String, List<ProgramEntity>> _byCategory = {};
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoadingMore = false;

  // Active filters / search
  String _search = '';
  String _categoryFilter = '';
  String _difficultyFilter = '';

  // ── Program Details State ──────────────────────────────────────────────────
  ProgramDetailsState _detailsState = ProgramDetailsState.initial;
  String? _detailsError;
  ProgramDetailsEntity? _programDetails;

  // ── Enroll State ───────────────────────────────────────────────────────────
  bool _isEnrolling = false;
  String? _enrollError;

  // ── Lifecycle State ────────────────────────────────────────────────────────
  bool _isLifecycleLoading = false;
  String? _lifecycleError;

  // ── Getters ────────────────────────────────────────────────────────────────
  ProgramsState get state => _state;
  bool get isLoading => _state == ProgramsState.loading;
  bool get isLoaded => _state == ProgramsState.loaded;
  bool get hasError => _state == ProgramsState.error;
  String? get errorMessage => _errorMessage;

  List<ProgramEntity> get allPrograms => _allPrograms;
  List<ProgramEntity> get recommended => _recommended;
  List<ProgramEntity> get active => _active;
  Map<String, List<ProgramEntity>> get byCategory => _byCategory;
  bool get hasMore => _currentPage < _totalPages;
  bool get isLoadingMore => _isLoadingMore;

  String get search => _search;
  String get categoryFilter => _categoryFilter;
  String get difficultyFilter => _difficultyFilter;

  ProgramDetailsState get detailsState => _detailsState;
  bool get isDetailsLoading => _detailsState == ProgramDetailsState.loading;
  String? get detailsError => _detailsError;
  ProgramDetailsEntity? get programDetails => _programDetails;

  bool get isEnrolling => _isEnrolling;
  String? get enrollError => _enrollError;
  bool get isLifecycleLoading => _isLifecycleLoading;
  String? get lifecycleError => _lifecycleError;

  // ── Load Programs ──────────────────────────────────────────────────────────

  Future<void> loadPrograms({bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _allPrograms = [];
      _recommended = [];
      _active = [];
      _byCategory = {};
    }

    if (_state == ProgramsState.loading) return;

    _state = ProgramsState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getPrograms(
      page: _currentPage,
      categoryCode: _categoryFilter.isNotEmpty ? _categoryFilter : null,
      difficultyCode: _difficultyFilter.isNotEmpty ? _difficultyFilter : null,
      search: _search.isNotEmpty ? _search : null,
    );

    result.when(
      success: (data) {
        _allPrograms = [..._allPrograms, ...data.programs];
        _recommended = data.recommended.isNotEmpty ? data.recommended : _allPrograms;
        _active = data.active;
        _byCategory = data.byCategory;
        _currentPage = data.currentPage;
        _totalPages = data.totalPages;
        _state = ProgramsState.loaded;
      },
      failure: (e) {
        _errorMessage = _messageFrom(e);
        _state = ProgramsState.error;
      },
    );

    notifyListeners();
  }

  // ── Load More (pagination) ─────────────────────────────────────────────────

  Future<void> loadMore() async {
    if (_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();

    final result = await _repository.getPrograms(
      page: _currentPage,
      categoryCode: _categoryFilter.isNotEmpty ? _categoryFilter : null,
      difficultyCode: _difficultyFilter.isNotEmpty ? _difficultyFilter : null,
      search: _search.isNotEmpty ? _search : null,
    );

    result.when(
      success: (data) {
        _allPrograms = [..._allPrograms, ...data.programs];
        _totalPages = data.totalPages;
      },
      failure: (_) => _currentPage--, // rollback page on failure
    );

    _isLoadingMore = false;
    notifyListeners();
  }

  // ── Search ─────────────────────────────────────────────────────────────────

  Future<void> searchPrograms(String query) async {
    _search = query;
    await loadPrograms(reset: true);
  }

  // ── Filter ─────────────────────────────────────────────────────────────────

  Future<void> filterPrograms({
    String categoryCode = '',
    String difficultyCode = '',
  }) async {
    _categoryFilter = categoryCode;
    _difficultyFilter = difficultyCode;
    await loadPrograms(reset: true);
  }

  void clearFilters() {
    _search = '';
    _categoryFilter = '';
    _difficultyFilter = '';
    loadPrograms(reset: true);
  }

  // ── Program Details ────────────────────────────────────────────────────────

  Future<void> loadProgramDetails(int programId) async {
    _detailsState = ProgramDetailsState.loading;
    _detailsError = null;
    _programDetails = null;
    notifyListeners();

    final result = await _repository.getProgramDetails(programId);

    result.when(
      success: (data) {
        _programDetails = data;
        _detailsState = ProgramDetailsState.loaded;
      },
      failure: (e) {
        _detailsError = _messageFrom(e);
        _detailsState = ProgramDetailsState.error;
      },
    );

    notifyListeners();
  }

  // ── Enroll ─────────────────────────────────────────────────────────────────
  // Returns the enrolled ProgramDetailsEntity so callers can read
  // userProgramId and userProgramDayId as separate fields.

  Future<ProgramDetailsEntity?> enrollProgram(
    int programId, {
    bool makePrimary = false,
  }) async {
    _isEnrolling = true;
    _enrollError = null;
    notifyListeners();

    ProgramDetailsEntity? enrolled;

    final result = await _repository.enrollProgram(
      programId,
      makePrimary: makePrimary,
    );
    result.when(
      success: (details) {
        enrolled = details;
        // Update the displayed details to reflect the enrolled state
        _programDetails = details;
      },
      failure: (e) {
        _enrollError = _messageFrom(e);
      },
    );

    _isEnrolling = false;
    notifyListeners();
    return enrolled;
  }

  // ── Program Lifecycle ──────────────────────────────────────────────────────

  /// Pause a program.
  /// POST programs/pause.php  {user_program_id, pause_reason, pause_until}
  Future<bool> pauseProgram(
    int userProgramId, {
    String? pauseReason,
    String? pauseUntil,
  }) async {
    _lifecycleError = null;
    _isLifecycleLoading = true;
    notifyListeners();

    bool success = false;
    final result = await _repository.pauseProgram(
      userProgramId,
      pauseReason: pauseReason,
      pauseUntil: pauseUntil,
    );
    result.when(
      success: (_) => success = true,
      failure: (e) {
        _lifecycleError = _messageFrom(e);
        if (e is AppException && e.isProgramPaused) {
          _lifecycleError = 'Program is already paused.';
        }
      },
    );

    _isLifecycleLoading = false;
    notifyListeners();
    return success;
  }

  /// Resume a paused program.
  /// POST programs/resume.php  {user_program_id}
  Future<bool> resumeProgram(int userProgramId) async {
    _lifecycleError = null;
    _isLifecycleLoading = true;
    notifyListeners();

    bool success = false;
    final result = await _repository.resumeProgram(userProgramId);
    result.when(
      success: (_) => success = true,
      failure: (e) => _lifecycleError = _messageFrom(e),
    );

    _isLifecycleLoading = false;
    notifyListeners();
    return success;
  }

  /// Unenroll from a program.
  /// POST programs/unenroll.php  {user_program_id, unenroll_reason[, notes]}
  Future<bool> unenrollProgram(
    int userProgramId, {
    String? unenrollReason,
    String? notes,
  }) async {
    _lifecycleError = null;
    _isLifecycleLoading = true;
    notifyListeners();

    bool success = false;
    final result = await _repository.unenrollProgram(
      userProgramId,
      unenrollReason: unenrollReason,
      notes: notes,
    );
    result.when(
      success: (_) {
        success = true;
        // Clear local program details since the user is no longer enrolled
        if (_programDetails?.userProgramId == userProgramId) {
          _programDetails = null;
          _detailsState = ProgramDetailsState.initial;
        }
      },
      failure: (e) {
        _lifecycleError = _messageFrom(e);
        if (e is AppException && e.isUnenrollBlockedByActiveWorkout) {
          _lifecycleError = 'Cannot unenroll while a workout is in progress.';
        }
      },
    );

    _isLifecycleLoading = false;
    notifyListeners();
    return success;
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String _messageFrom(Exception e) {
    if (e is AppException) {
      if (e.isProgramPaused) return 'Program is currently paused.';
      if (e.isExercisesStillOpen) return 'Please complete all exercises first.';
      if (e.isUnenrollBlockedByActiveWorkout) {
        return 'Cannot unenroll while a workout is in progress.';
      }
      return e.message;
    }
    return 'An unexpected error occurred.';
  }
}
