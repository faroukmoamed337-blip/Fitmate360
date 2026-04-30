import 'package:fitmate360/core/errors/result.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/repositories/workout_repository.dart';

enum WorkoutsStatus { initial, loading, loaded, error }

class WorkoutsProvider extends ChangeNotifier {
  final WorkoutRepository _repository;

  WorkoutsProvider(this._repository);

  // ── State ──────────────────────────────────────────────────────────────────────
  WorkoutsStatus _status = WorkoutsStatus.initial;
  List<WorkoutEntity> _workouts = [];
  WorkoutEntity? _selected;
  List<String> _categories = [];
  String? _selectedCategory;
  String? _errorMessage;
  int _page = 1;
  bool _hasMore = true;

  // ── Getters ───────────────────────────────────────────────────────────────────
  WorkoutsStatus get status => _status;
  List<WorkoutEntity> get workouts => _workouts;
  WorkoutEntity? get selected => _selected;
  List<String> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == WorkoutsStatus.loading;
  bool get hasMore => _hasMore;

  // ── Actions ───────────────────────────────────────────────────────────────────
  Future<void> loadWorkouts({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _workouts = [];
    }
    if (!_hasMore) return;

    _status = WorkoutsStatus.loading;
    notifyListeners();

    final result = await _repository.getWorkouts(
      page: _page,
      category: _selectedCategory,
    );

    result.when(
      success: (list) {
        _workouts = refresh ? list : [..._workouts, ...list];
        _page++;
        _hasMore = list.isNotEmpty;
        _status = WorkoutsStatus.loaded;
      },
      failure: (e) {
        _errorMessage = e.toString();
        _status = WorkoutsStatus.error;
      },
    );
    notifyListeners();
  }

  Future<void> loadDetail(String id) async {
    _status = WorkoutsStatus.loading;
    notifyListeners();
    final result = await _repository.getWorkoutById(id);
    result.when(
      success: (w) {
        _selected = w;
        _status = WorkoutsStatus.loaded;
      },
      failure: (e) {
        _errorMessage = e.toString();
        _status = WorkoutsStatus.error;
      },
    );
    notifyListeners();
  }

  Future<void> loadCategories() async {
    final result = await _repository.getCategories();
    result.when(
      success: (cats) {
        _categories = ['All', ...cats];
        notifyListeners();
      },
      failure: (_) {},
    );
  }

  void selectCategory(String? cat) {
    _selectedCategory = (cat == 'All') ? null : cat;
    loadWorkouts(refresh: true);
  }

  Future<void> toggleFavorite(String id) async {
    await _repository.toggleFavorite(id);
    _workouts = _workouts.map((w) {
      if (w.id == id) {
        // Return updated entity — would rebuild from model in real impl
        return WorkoutEntity(
          id: w.id,
          title: w.title,
          description: w.description,
          category: w.category,
          durationMinutes: w.durationMinutes,
          estimatedCalories: w.estimatedCalories,
          difficulty: w.difficulty,
          thumbnailUrl: w.thumbnailUrl,
          exercises: w.exercises,
          isFavorite: !w.isFavorite,
        );
      }
      return w;
    }).toList();
    notifyListeners();
  }
}
