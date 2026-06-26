import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/theme_provider.dart';
import '../providers/workout_player_provider.dart';
import '../../domain/entities/workout_session_entities.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutPlayerScreen extends StatefulWidget {
  const WorkoutPlayerScreen({super.key});

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen>
    with WidgetsBindingObserver {
  VideoPlayerController? _videoCtrl;
  bool _videoInitialized = false;
  String? _lastVideoUrl;

  static const _cyan = Color(0xFF1BC7F2);


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initVideoForCurrentExercise());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final provider = context.read<WorkoutPlayerProvider>();
    if (state == AppLifecycleState.paused) {
      provider.pauseWorkout();
      _videoCtrl?.pause();
    } else if (state == AppLifecycleState.resumed) {
      provider.resumeWorkout();
      _videoCtrl?.play();
    }
  }

  void _initVideoForCurrentExercise() {
    final provider = context.read<WorkoutPlayerProvider>();
    final exercise = provider.currentExercise;
    final videoUrl = exercise?.videoUrl;

    if (videoUrl == _lastVideoUrl) return;
    _lastVideoUrl = videoUrl;

    _videoCtrl?.dispose();
    _videoCtrl = null;
    _videoInitialized = false;

    if (videoUrl != null && videoUrl.isNotEmpty) {
      final ctrl = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      _videoCtrl = ctrl;
      ctrl.initialize().then((_) {
        if (mounted) {
          setState(() => _videoInitialized = true);
          ctrl.setLooping(true);
          ctrl.play();
        }
      });
    } else {
      setState(() => _videoInitialized = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _videoCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutPlayerProvider>(
      builder: (context, provider, _) {
        // Navigate to complete screen ONLY after complete.php succeeded
        if (provider.isCompleted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.pushReplacement(
                '/workout-complete',
                extra: {
                  'userWorkoutId': provider.completion?.userWorkoutId
                      ?? provider.session?.userWorkoutId,
                  'totalDurationSpentSec': provider.totalDurationSpentSec,
                  'finishMode': provider.finishMode,
                  'nextProgramDayId': provider.completion?.nextProgramDayId,
                },
              );
            }
          });
        }

        // Update video when exercise changes
        final currentVideoUrl = provider.currentExercise?.videoUrl;
        if (currentVideoUrl != _lastVideoUrl) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _initVideoForCurrentExercise();
          });
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: _buildBody(context, provider),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WorkoutPlayerProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: _cyan));
    }

    if (provider.hasError) {
      if (provider.errorMessage == 'Workout has unfinished exercises' ||
          provider.errorMessage == 'WORKOUT_EXERCISES_STILL_OPEN') {
        return _UnfinishedWorkoutView(provider: provider);
      }

      return _ErrorView(
        message: provider.errorMessage != null ? context.tr(provider.errorMessage!) : context.tr('Failed to start workout'),
        onRetry: () {
          if (context.canPop()) {
            context.pop();
          }
        },
      );
    }

    if (provider.isResting) {
      return _RestTimerView(provider: provider);
    }

    final exercise = provider.currentExercise;
    if (exercise == null) return const SizedBox.shrink();

    return Column(
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        _Header(
          title: provider.session?.programTitle != null ? context.tr(provider.session!.programTitle) : context.tr('Workout'),
          provider: provider,
        ),

        // ── Video / Image Panel ──────────────────────────────────────────────
        _MediaPanel(
          exercise: exercise,
          videoCtrl: _videoInitialized ? _videoCtrl : null,
          provider: provider,
        ),

        // ── Timer + Controls ─────────────────────────────────────────────────
        _TimerBar(provider: provider),

        // ── Mark As Complete ─────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: provider.isPaused
                  ? null
                  : () => provider.completeExercise(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _cyan,
                disabledBackgroundColor: _cyan.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                context.tr('Mark As Complete'),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
            ),
          ),
        ),

        // ── Alternatives ─────────────────────────────────────────────────────
        _AlternativesSection(provider: provider),

        const Spacer(),

        // ── Prev / Next ──────────────────────────────────────────────────────
        _NavigationBar(provider: provider),

        const SizedBox(height: 12),
      ],
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final String title;
  final WorkoutPlayerProvider provider;
  const _Header({required this.title, required this.provider});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              provider.pauseWorkout();
              _showExitDialog(context, provider);
            },
            child:
                const Icon(Icons.chevron_left, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(context.tr(title),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
          ),
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: Colors.white),
            onPressed: themeProvider.toggleTheme,
          ),
          // IconButton(
          //   icon: const Icon(Icons.notifications_none_rounded,
          //       color: Colors.white),
          //   onPressed: () {},
          // ),
        ],
      ),
    );
  }

  void _showExitDialog(
      BuildContext context, WorkoutPlayerProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0D1F2D),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(context.tr('Pause Workout?'),
            style: const TextStyle(color: Colors.white)),
        content: Text(context.tr('Your progress is saved. Exit?'),
            style: const TextStyle(color: Colors.white70)),
        actions: [
         TextButton(
  onPressed: () {
    Navigator.of(context, rootNavigator: true).pop();
    provider.resumeWorkout();
  },
  child: Text(
    context.tr('Continue'),
    style: const TextStyle(color: Color(0xFF1BC7F2)),
  ),
),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: Text(context.tr('Exit'),
                style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

// ── Media Panel (video or image) ──────────────────────────────────────────────

class _MediaPanel extends StatelessWidget {
  final SessionExerciseEntity exercise;
  final VideoPlayerController? videoCtrl;
  final WorkoutPlayerProvider provider;

  const _MediaPanel({
    required this.exercise,
    required this.videoCtrl,
    required this.provider,
  });

  static const _lime = Color(0xFFB8F94A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      clipBehavior: Clip.antiAlias,
      decoration:
          BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Media + Play/Pause ──────────────────────────────────────────
          Stack(
            children: [
              SizedBox(
                height: 250,
                width: double.infinity,
                child: videoCtrl != null
                    ? GestureDetector(
                        onTap: () {
                          if (videoCtrl!.value.isPlaying) {
                            videoCtrl!.pause();
                          } else {
                            videoCtrl!.play();
                          }
                        },
                        child: VideoPlayer(videoCtrl!),
                      )
                    : exercise.imageUrl != null && exercise.imageUrl!.isNotEmpty
                        ? Image.network(exercise.imageUrl!,
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder())
                        : _placeholder(),
              ),

              // ── Play/Pause overlay ─────────────────────────────────────────────
              if (videoCtrl != null)
                Positioned.fill(
                  child: ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: videoCtrl!,
                    builder: (_, val, __) => val.isPlaying
                        ? const SizedBox.shrink()
                        : const Center(
                            child: Icon(Icons.play_circle_fill_rounded,
                                color: Colors.white54, size: 56)),
                  ),
                ),
            ],
          ),

          // ── Exercise info label (below video) ─────────────────────────────
          Container(
            color: _lime,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.title,
                        style: const TextStyle(
                            color: Color(0xFF021426),
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    if (exercise.isTimerBased)
                      Text('${exercise.plannedDurationSec ?? 0}s',
                          style: const TextStyle(
                              color: Color(0xFF021426), fontSize: 14))
                    else
                      Text('${exercise.plannedReps ?? 0}x',
                          style: const TextStyle(
                              color: Color(0xFF021426), fontSize: 14)),
                  ],
                ),
                Text(
                  '${context.tr('set')} ${exercise.currentSet}/${exercise.plannedSets}',
                  style: const TextStyle(
                      color: Color(0xFF021426),
                      fontSize: 14,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
        height: 250,
        width: double.infinity,
        color: const Color(0xFF0D1F2D),
        child: const Center(
          child: Icon(Icons.fitness_center_rounded,
              color: Colors.white24, size: 64),
        ),
      );
}

// ── Timer Bar ─────────────────────────────────────────────────────────────────

class _TimerBar extends StatelessWidget {
  final WorkoutPlayerProvider provider;
  const _TimerBar({required this.provider});

  static const _cardBg = Color(0xFF021426);

  @override
  Widget build(BuildContext context) {
    final exercise = provider.currentExercise;
    final isTimer = exercise?.isTimerBased ?? false;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2C4155)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Skip button
          GestureDetector(
            onTap: () => provider.skipExercise(),
            child: Text(context.tr('Skip'),
                style: const TextStyle(color: Colors.white70, fontSize: 15)),
          ),

          // Timer or reps display
          if (isTimer)
            Text(provider.formattedTimer,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold))
          else
            Text(
              '${exercise?.plannedReps ?? 0} ${context.tr('Reps')}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold),
            ),

          // Rest / Pause button
          GestureDetector(
            onTap: provider.isPaused
                ? provider.resumeWorkout
                : provider.pauseWorkout,
            child: Text(
              provider.isPaused ? context.tr('Resume') : context.tr('Rest'),
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Rest Timer View ───────────────────────────────────────────────────────────

class _RestTimerView extends StatelessWidget {
  final WorkoutPlayerProvider provider;
  const _RestTimerView({required this.provider});

  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.self_improvement_rounded,
            color: Colors.white54, size: 80),
        const SizedBox(height: 24),
        Text(context.tr('Rest Time'),
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 22,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        Text(provider.formattedTimer,
            style: const TextStyle(
                color: _cyan,
                fontSize: 72,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: provider.skipRest,
          style: ElevatedButton.styleFrom(
            backgroundColor: _cyan,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
          ),
          child: Text(context.tr('Skip Rest'),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ),
      ],
    );
  }
}

// ── Alternatives Section ──────────────────────────────────────────────────────

class _AlternativesSection extends StatelessWidget {
  final WorkoutPlayerProvider provider;
  const _AlternativesSection({required this.provider});

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Alternative Exercises'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
              ],
          ),
          const SizedBox(height: 8),
          if ((provider.session?.alternatives ?? []).isNotEmpty)
            SizedBox(
              height: 70,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: provider.session!.alternatives.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final alt = provider.session!.alternatives[i];
                  return _AlternativeCard(
                    alt: alt,
                    onTap: () => provider.swapExercise(
                        alternativeExerciseId: alt.exerciseId),
                  );
                },
              ),
            )
          else
            Container(
              height: 70,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2C4155)),
              ),
              child: Center(
                child: Text(context.tr('No alternatives available'),
                    style: const TextStyle(color: Colors.white38, fontSize: 12)),
              ),
            ),
        ],
      ),
    );
  }
}

class _AlternativeCard extends StatelessWidget {
  final AlternativeExerciseEntity alt;
  final VoidCallback onTap;
  const _AlternativeCard({required this.alt, required this.onTap});

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C4155)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: alt.imageUrl != null && alt.imageUrl!.isNotEmpty
                ? Image.network(alt.imageUrl!,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imgPlaceholder())
                : _imgPlaceholder(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(alt.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
                Text(alt.trackingTypeCode ?? '',
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 11)),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _cyan,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.swap_horiz_rounded,
                color: Colors.white, size: 18),
          ),
        ],
      ),
    ));
  }

  Widget _imgPlaceholder() => Container(
        width: 46,
        height: 46,
        color: const Color(0xFF1A2E3F),
        child: const Icon(Icons.fitness_center_rounded,
            color: Colors.white24, size: 20),
      );
}

// ── Navigation Bar ────────────────────────────────────────────────────────────

class _NavigationBar extends StatelessWidget {
  final WorkoutPlayerProvider provider;
  const _NavigationBar({required this.provider});

  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: provider.actions?.previousExercise != null
                  ? provider.goToPreviousExercise
                  : null,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white38),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white24,
              ),
              child: Text(context.tr('Previous Exercise'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: provider.actions?.nextExercise != null
                  ? provider.goToNextExercise
                  : provider.finishWorkoutEarly,
              style: ElevatedButton.styleFrom(
                backgroundColor: _cyan,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                provider.actions?.nextExercise != null
                    ? context.tr('Next Exercise')
                    : context.tr('Finish'),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error View ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.white38, size: 56),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1BC7F2)),
              child: Text(context.tr('Retry'),
                  style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Unfinished Workout View ───────────────────────────────────────────────────

class _UnfinishedWorkoutView extends StatelessWidget {
  final WorkoutPlayerProvider provider;
  const _UnfinishedWorkoutView({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline_rounded,
                color: Colors.white70, size: 64),
            const SizedBox(height: 16),
            Text(context.tr('Workout has unfinished exercises'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
                context.tr(
                    'You can finish the remaining exercises, force complete it now, or go back to home.'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  provider.clearError();
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1BC7F2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text(context.tr('Resume Exercises'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white38),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text(context.tr('Homepage'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

