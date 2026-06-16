import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/workout_complete_provider.dart';
import '../../domain/entities/workout_session_entities.dart';
import '../../../../features/home/presentation/providers/home_provider.dart';
import '../../../../features/workouts/presentation/providers/workout_dashboard_provider.dart';
import '../../../../features/workouts/presentation/providers/programs_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutCompletePage extends StatefulWidget {
  final int? userWorkoutId;
  final int? totalDurationSpentSec;
  final String? finishMode;
  final int? nextProgramDayId;
  const WorkoutCompletePage({
    super.key,
    this.userWorkoutId,
    this.totalDurationSpentSec,
    this.finishMode,
    this.nextProgramDayId,
  });

  @override
  State<WorkoutCompletePage> createState() => _WorkoutCompletePageState();
}

class _WorkoutCompletePageState extends State<WorkoutCompletePage> {
  static const _cyan = Color(0xFF1BC7F2);
  static const _lime = Color(0xFFB8F94A);

  @override
  void initState() {
    super.initState();
    debugPrint('📱 WorkoutCompletePage.initState() called with userWorkoutId=${widget.userWorkoutId}');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final completeProvider = context.read<WorkoutCompleteProvider>();
      debugPrint('📱 WorkoutCompletePage PostFrameCallback: completeProvider.summary is ${completeProvider.summary}');
      // Only call the WorkoutCompleteProvider (which fetches the summary from
      // workouts/summary.php for display purposes) — complete.php has already
      // been called by WorkoutPlayerProvider._finish() before this page opened.
      if (widget.userWorkoutId != null && completeProvider.summary == null) {
        debugPrint('📱 WorkoutCompletePage: calling loadSummary(${widget.userWorkoutId})');
        completeProvider.loadSummary(widget.userWorkoutId!);
      }
    });
  }

  void _onDone() {
    // Refresh dashboards before popping
    context.read<HomeProvider>().fetchHomeData();
    context.read<WorkoutDashboardProvider>().loadWorkoutDashboard();
    context.read<ProgramsProvider>().loadPrograms(reset: true);

    context.read<WorkoutCompleteProvider>().reset();
    context.go('/workouts');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutCompleteProvider>();
    final summary = provider.summary;

    if (summary != null) {
      debugPrint(
        'Workout Complete UI: '
        'durationMins=${summary.totalDurationMinutes}'
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) {
        _onDone();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top bar ─────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 48),
                    const SizedBox.shrink(),
                    IconButton(
                      icon: const Icon(Icons.notifications_none_rounded,
                          color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Success icon ─────────────────────────────────────────────
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _lime, width: 3),
                    ),
                    child: const Center(
                      child: Icon(Icons.check_rounded,
                          color: _lime, size: 48),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Congratulations text ─────────────────────────────────────
                Center(
                  child: Text(
                    context.tr('Congratulations'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    context.tr('You Completed Your Workout'),
                    style: TextStyle(color: _lime, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Loading / Error / Content ───────────────────────────────
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator(color: _cyan)),
                  )
                else if (provider.hasError)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        context.tr(provider.errorMessage ?? 'Failed to load summary'),
                        style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                      ),
                    ),
                  )
                else ...[
                  // ── Stats Card ───────────────────────────────────────────────
                  if (summary != null) _StatsCard(summary: summary),
                  const SizedBox(height: 16),

                  // ── Points Banner ─────────────────────────────────────────────
                  if (summary != null && summary.pointsEarned > 0)
                    _PointsBanner(points: summary.pointsEarned),
                  const SizedBox(height: 20),

                  // ── Rate Difficulty ───────────────────────────────────────────
                  _RateDifficulty(
                    userWorkoutId: widget.userWorkoutId,
                    totalDurationSpentSec: widget.totalDurationSpentSec,
                  ),
                  const SizedBox(height: 24),

                  // ── Cooldown Exercises ─────────────────────────────────────────
                  if (summary != null && summary.completedExercises.isNotEmpty)
                    _CooldownSection(exercises: summary.completedExercises),
                ],
                const SizedBox(height: 32),

                // ── Done Button ──────────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _onDone,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _cyan,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      context.tr('Done'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Stats Card ────────────────────────────────────────────────────────────────

class _StatsCard extends StatelessWidget {
  final WorkoutCompleteSummaryEntity summary;
  const _StatsCard({required this.summary});

  static const _cardBg = Color(0xFF021426);
  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C4155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Duration + Calories
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: context.tr('Workout Duration'),
                  value: '${summary.totalDurationMinutes}',
                  unit: context.tr('Mins'),
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: context.tr('Calories'),
                  value: '${summary.totalCalories}',
                  unit: context.tr('kcal'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined,
                    color: Colors.white54, size: 20),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(context.tr('Exercise Completed'),
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 10),

          // Exercise chips
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: summary.completedExercises.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final ex = summary.completedExercises[i];
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1F2D),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF2C4155)),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(ex.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold)),
                          Text('${ex.reps}x',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.check_circle_outline_rounded,
                          color: _cyan, size: 18),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const _StatItem(
      {required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 2),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                  text: value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold)),
              TextSpan(
                  text: ' $unit',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Points Banner ─────────────────────────────────────────────────────────────

class _PointsBanner extends StatelessWidget {
  final int points;
  const _PointsBanner({required this.points});

  static const _lime = Color(0xFFB8F94A);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _lime,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 16,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF021426), width: 2),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('XP',
                      style: TextStyle(
                          color: Color(0xFF021426),
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
                const SizedBox(height: 6),
                Text(context.tr('Points Earned'),
                    style: const TextStyle(
                        color: Color(0xFF021426),
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                          text: '$points',
                          style: const TextStyle(
                              color: Color(0xFF021426),
                              fontSize: 36,
                              fontWeight: FontWeight.bold)),
                      TextSpan(
                          text: ' ${context.tr('Pts')}',
                          style: const TextStyle(
                              color: Color(0xFF021426), fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Image.asset(
              'assets/images/physical-activity-stats-around-person.png',
              height: 120,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox(
                width: 100,
                child: Icon(Icons.fitness_center_rounded,
                    color: Color(0xFF021426), size: 60),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Rate Difficulty ───────────────────────────────────────────────────────────

class _RateDifficulty extends StatefulWidget {
  final int? userWorkoutId;
  final int? totalDurationSpentSec;
  const _RateDifficulty({this.userWorkoutId, this.totalDurationSpentSec});

  @override
  State<_RateDifficulty> createState() => _RateDifficultyState();
}

class _RateDifficultyState extends State<_RateDifficulty> {
  String _selected = 'Medium';
  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  void _submitFeedback(String diff) {
    setState(() => _selected = diff);
    // Feedback (difficulty_feedback) is part of the complete.php call.
    // We re-call completeWorkout with the feedback so the backend records it.
    if (widget.userWorkoutId != null) {
      context.read<WorkoutCompleteProvider>().completeWorkout(
            userWorkoutId: widget.userWorkoutId!,
            totalDurationSpentSec: widget.totalDurationSpentSec,
            difficultyFeedback: diff.toLowerCase(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Rate Difficulty'),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2C4155)),
          ),
          child: Row(
            children: [
              _RateChip(
                label: context.tr('Easy'),
                selected: _selected == 'Easy',
                onTap: () => _submitFeedback('Easy'),
              ),
              _RateChip(
                label: context.tr('Medium'),
                selected: _selected == 'Medium',
                onTap: () => _submitFeedback('Medium'),
              ),
              _RateChip(
                label: context.tr('Hard'),
                selected: _selected == 'Hard',
                onTap: () => _submitFeedback('Hard'),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _cyan,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.speed_rounded,
                    color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RateChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RateChip(
      {required this.label, required this.selected, required this.onTap});

  static const _lime = Color(0xFFB8F94A);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            if (selected)
              const Icon(Icons.check_circle_rounded, color: _lime, size: 16),
            if (selected) const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    color: selected ? Colors.white : Colors.white54,
                    fontSize: 13,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

// ── Cooldown Section ──────────────────────────────────────────────────────────

class _CooldownSection extends StatelessWidget {
  final List<CompletedExerciseSummary> exercises;
  const _CooldownSection({required this.exercises});

  static const _cardBg = Color(0xFF021426);
  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Cooldown Exercises'),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...exercises.take(3).map((ex) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2C4155)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ex.imageUrl != null && ex.imageUrl!.isNotEmpty
                        ? Image.network(ex.imageUrl!,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imgPlaceholder())
                        : _imgPlaceholder(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ex.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold)),
                        Text('${ex.reps}x',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 13)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _cyan,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                    ),
                    child: Text(context.tr('Start'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _imgPlaceholder() => Container(
        width: 56,
        height: 56,
        color: const Color(0xFF0D1F2D),
        child: const Icon(Icons.fitness_center_rounded,
            color: Colors.white24, size: 24),
      );
}
