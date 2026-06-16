import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workouts_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutDetailPage extends StatefulWidget {
  final String id;
  const WorkoutDetailPage({super.key, required this.id});

  @override
  State<WorkoutDetailPage> createState() => _WorkoutDetailPageState();
}

class _WorkoutDetailPageState extends State<WorkoutDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutsProvider>().loadDetail(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutsProvider>();
    final workout = provider.selected;

    if (provider.isLoading || workout == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Hero Header ────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    const Icon(Icons.fitness_center_rounded,
                        color: Colors.white, size: 64),
                    const SizedBox(height: 12),
                    Text(workout.title,
                        style: AppTextStyles.bodyLarge
                            .copyWith(color: Colors.white)),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  workout.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border,
                  color: Colors.white,
                ),
                onPressed: () => provider.toggleFavorite(workout.id),
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Info Row ─────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _InfoChip(
                      icon: Icons.timer_outlined,
                      label: '${workout.durationMinutes} ${context.tr('min')}',
                    ),
                    _InfoChip(
                      icon: Icons.local_fire_department_outlined,
                      label: '${workout.estimatedCalories} ${context.tr('kcal')}',
                    ),
                    _InfoChip(
                      icon: Icons.signal_cellular_alt_rounded,
                      label: context.tr(workout.difficulty),
                    ),
                    _InfoChip(
                      icon: Icons.category_outlined,
                      label: context.tr(workout.category),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Description ───────────────────────────────────────────────
                Text(context.tr('About'), style: AppTextStyles.bodySmall),
                const SizedBox(height: 8),
                Text(workout.description, style: AppTextStyles.bodyMedium),
                const SizedBox(height: 24),

                // ── Exercises ─────────────────────────────────────────────────
                Text('${context.tr('exercises')} (${workout.exercises.length})',
                    style: AppTextStyles.bodySmall),
                const SizedBox(height: 12),
                ...workout.exercises.asMap().entries.map(
                  (e) => _ExerciseTile(
                    index: e.key + 1,
                    exercise: e.value,
                  ),
                ),
                const SizedBox(height: 24),

                // ── Start Button ──────────────────────────────────────────────
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(context.tr('Start Workout')),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  final int index;
  final dynamic exercise; // ExerciseEntity

  const _ExerciseTile({required this.index, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('$index',
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: AppColors.primary)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: AppTextStyles.bodyMedium),
                Text(exercise.muscleGroup,
                    style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Text('${exercise.sets}×${exercise.reps}',
              style: AppTextStyles.bodyLarge
                  .copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}
