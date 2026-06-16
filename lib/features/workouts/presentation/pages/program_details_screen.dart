import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../providers/programs_provider.dart';
import '../../domain/entities/program_entities.dart';
import '../../../../core/localization/app_localizations.dart';
import '../utils/workout_launcher.dart';

class ProgramDetailsScreen extends StatefulWidget {
  final int programId;

  const ProgramDetailsScreen({super.key, required this.programId});

  @override
  State<ProgramDetailsScreen> createState() => _ProgramDetailsScreenState();
}

class _ProgramDetailsScreenState extends State<ProgramDetailsScreen> {
  static const _cyan = Color(0xFF1BC7F2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<ProgramsProvider>()
          .loadProgramDetails(widget.programId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Consumer<ProgramsProvider>(
          builder: (context, provider, _) {
            // ── Loading ──────────────────────────────────────────────────────
            if (provider.isDetailsLoading) {
              return const Center(
                  child: CircularProgressIndicator(color: _cyan));
            }

            // ── Error ────────────────────────────────────────────────────────
            if (provider.detailsState == ProgramDetailsState.error) {
              return _ErrorView(
                message: provider.detailsError != null ? context.tr(provider.detailsError!) : context.tr('Failed to load program'),
                onRetry: () =>
                    provider.loadProgramDetails(widget.programId),
              );
            }

            final program = provider.programDetails;
            if (program == null) return const SizedBox.shrink();

            return Column(
              children: [
                // ── Header ──────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: const Icon(Icons.chevron_left,
                            color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          program.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          themeProvider.isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          color: Colors.white,
                        ),
                        onPressed: themeProvider.toggleTheme,
                      ),
                      // IconButton(
                      //   icon: const Icon(Icons.notifications_none_rounded,
                      //       color: Colors.white),
                      //   onPressed: () {},
                      // ),
                    ],
                  ),
                ),

                // ── Body ────────────────────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats card
                        _StatsCard(program: program),
                        const SizedBox(height: 20),

                        // Progress card
                        _ProgressCard(program: program),
                        const SizedBox(height: 24),

                        // Exercises list
                        Text(
                          context.tr('Program Exercises'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),

                        if (program.exercises.isEmpty)
                          const _EmptyExercises()
                        else
                          ...program.exercises
                              .map((e) => _ExerciseRow(exercise: e)),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),

                // ── Bottom Action Button ─────────────────────────────────────
                _BottomActionButton(
                  program: program,
                  onTap: () => _handlePrimaryAction(context, provider, program, widget.programId),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Primary action: enroll (if not enrolled) or resume ─────────────────────

  Future<void> _handlePrimaryAction(
    BuildContext ctx,
    ProgramsProvider provider,
    ProgramDetailsEntity program,
    int routeProgramId,
  ) async {
    final currentDay = program.currentDay ?? {};
    debugPrint(
      'Program Details Action:\n'
      '  current_day.status = ${currentDay['status']}\n'
      '  current_day.completion_percentage = ${currentDay['completion_percentage']}\n'
      '  current_day.id = ${currentDay['id']}\n'
      '  primary_action = ${program.primaryAction}\n'
      '  isEnrolled = ${program.isEnrolled}'
    );
    if (program.isEnrolled) {
      // Already enrolled → navigate to workout player using userProgramDayId
      _navigateToPlayer(
        ctx,
        userProgramId: program.userProgramId,
        userProgramDayId: program.userProgramDayId,
      );
    } else {
      // Not enrolled → call enroll then navigate
      final enrolled = await provider.enrollProgram(routeProgramId);
      if (!ctx.mounted) return;

      if (provider.enrollError != null) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(provider.enrollError!),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }

      // Use the enrolled entity — userProgramId and userProgramDayId are separate
      _navigateToPlayer(
        ctx,
        userProgramId: enrolled?.userProgramId ?? provider.programDetails?.userProgramId,
        userProgramDayId: enrolled?.userProgramDayId ?? provider.programDetails?.userProgramDayId,
      );
    }
  }

  void _navigateToPlayer(
    BuildContext ctx, {
    int? userProgramId,
    int? userProgramDayId,
  }) {
    // Sprint-1: user_program_day_id is the workflow identifier for start.php
    if (userProgramDayId != null) {
      WorkoutLauncher.launch(ctx, userProgramDayId);
    } else {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(ctx.tr('Missing user_program_day_id')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }
}

// ── Stats Card ────────────────────────────────────────────────────────────────

class _StatsCard extends StatelessWidget {
  final ProgramDetailsEntity program;
  const _StatsCard({required this.program});

  static const _cardBg = Color(0xFF021426);
  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cyan, width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              icon: Icons.timer_outlined,
              label: 'Duration',
              value: '${program.durationMinutes}',
              unit: 'Mins',
            ),
          ),
          _Divider(),
          Expanded(
            child: _StatItem(
              icon: Icons.refresh_rounded,
              label: 'Rounds',
              value: '${program.rounds}',
              unit: '',
            ),
          ),
          _Divider(),
          Expanded(
            child: _StatItem(
              icon: Icons.speed_rounded,
              label: 'Difficulty',
              value: program.difficultyLabel.isEmpty
                  ? 'HArd'
                  : program.difficultyLabel,
              unit: '',
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 50,
        color: const Color(0xFF2C4155),
        margin: const EdgeInsets.symmetric(horizontal: 8),
      );
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _cyan, size: 22),
        const SizedBox(height: 6),
        Text(context.tr(label),
            style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 2),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: context.tr(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (unit.isNotEmpty)
                TextSpan(
                  text: ' ${context.tr(unit)}',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 11),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Progress Card ─────────────────────────────────────────────────────────────

class _ProgressCard extends StatelessWidget {
  final ProgramDetailsEntity program;
  const _ProgressCard({required this.program});

  static const _cardBg = Color(0xFF021426);
  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    final progress = (program.progressPercentage / 100.0).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cyan, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Program Progress'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${program.progressPercentage}%',
                style: const TextStyle(
                  color: _cyan,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFF2C4155),
              valueColor: const AlwaysStoppedAnimation<Color>(_cyan),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                context.tr('Time Remaining '),
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              Text(
                '${program.timeRemainingMinutes} ${context.tr('mins')}',
                style: const TextStyle(
                  color: _cyan,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Exercise Row ──────────────────────────────────────────────────────────────

class _ExerciseRow extends StatelessWidget {
  final ProgramExerciseEntity exercise;
  const _ExerciseRow({required this.exercise});

  static const _cardBg = Color(0xFF021426);
  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2C4155), width: 1),
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: exercise.imageUrl != null && exercise.imageUrl!.isNotEmpty
                ? Image.network(
                    exercise.imageUrl!,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imgPlaceholder(),
                  )
                : _imgPlaceholder(),
          ),
          const SizedBox(width: 14),

          // Name + reps
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${exercise.reps}x',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
          ),

          // Duration
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: exercise.formattedDuration,
                  style: const TextStyle(
                    color: _cyan,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: context.tr(' sec'),
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
        width: 60,
        height: 60,
        color: const Color(0xFF0D1F2D),
        child: const Icon(Icons.fitness_center_rounded,
            color: Colors.white24, size: 24),
      );
}

// ── Empty Exercises ───────────────────────────────────────────────────────────

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            context.tr('No exercises found for this program.'),
            style: const TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
      );
}

// ── Bottom Action Button ──────────────────────────────────────────────────────

class _BottomActionButton extends StatelessWidget {
  final ProgramDetailsEntity program;
  final VoidCallback onTap;

  const _BottomActionButton({required this.program, required this.onTap});

  static const _cyan = Color(0xFF1BC7F2);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProgramsProvider>();
    final isEnrolled = program.isEnrolled;
    final label = isEnrolled ? context.tr('Resume Workout') : context.tr('Start Workout');

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: provider.isEnrolling ? null : onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: _cyan,
              disabledBackgroundColor: _cyan.withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: provider.isEnrolling
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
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
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Colors.white38, size: 48),
              const SizedBox(height: 16),
              Text(message,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 16),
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
