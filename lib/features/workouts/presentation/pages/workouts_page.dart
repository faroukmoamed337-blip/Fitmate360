import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/workouts_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/section_header.dart';

class WorkoutsPage extends StatefulWidget {
  const WorkoutsPage({super.key});

  @override
  State<WorkoutsPage> createState() => _WorkoutsPageState();
}

class _WorkoutsPageState extends State<WorkoutsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<WorkoutsProvider>();
      p.loadCategories();
      p.loadWorkouts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Category Chips ───────────────────────────────────────────────
          if (provider.categories.isNotEmpty) _CategoryChips(provider: provider),
          const SizedBox(height: 8),

          // ── Content ──────────────────────────────────────────────────────
          Expanded(
            child: provider.isLoading && provider.workouts.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : provider.workouts.isEmpty
                    ? _emptyState()
                    : _WorkoutList(provider: provider),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fitness_center_outlined,
                size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text('No workouts found',
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
}

class _CategoryChips extends StatelessWidget {
  final WorkoutsProvider provider;
  const _CategoryChips({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: provider.categories.length,
        itemBuilder: (_, i) {
          final cat = provider.categories[i];
          final selected = (provider.selectedCategory == null && cat == 'All') ||
              provider.selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(cat),
              selected: selected,
              onSelected: (_) => provider.selectCategory(cat),
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
              labelStyle: AppTextStyles.bodyLarge.copyWith(
                color: selected ? AppColors.primary : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WorkoutList extends StatelessWidget {
  final WorkoutsProvider provider;
  const _WorkoutList({required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.workouts.length + (provider.hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == provider.workouts.length) {
          return const Center(
              child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ));
        }
        final workout = provider.workouts[i];
        return _WorkoutCard(
          title: workout.title,
          category: workout.category,
          duration: workout.durationMinutes,
          calories: workout.estimatedCalories,
          difficulty: workout.difficulty,
          isFavorite: workout.isFavorite,
          onTap: () => context.push('/workouts/${workout.id}'),
          onFavorite: () => provider.toggleFavorite(workout.id),
        );
      },
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final String title;
  final String category;
  final int duration;
  final int calories;
  final String difficulty;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const _WorkoutCard({
    required this.title,
    required this.category,
    required this.duration,
    required this.calories,
    required this.difficulty,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  Color get _difficultyColor => switch (difficulty.toLowerCase()) {
        'beginner' => AppColors.success,
        'intermediate' => AppColors.error,
        _ => AppColors.error,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Thumbnail placeholder
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.fitness_center_rounded,
                    color: AppColors.primary, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.toUpperCase(),
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.primary)),
                    const SizedBox(height: 2),
                    Text(title, style: AppTextStyles.bodyMedium),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined,
                            size: 13, color: AppColors.border),
                        const SizedBox(width: 3),
                        Text('$duration min',
                            style: AppTextStyles.bodySmall),
                        const SizedBox(width: 12),
                        const Icon(Icons.local_fire_department_outlined,
                            size: 13, color: AppColors.background),
                        const SizedBox(width: 3),
                        Text('$calories cal',
                            style: AppTextStyles.bodySmall),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _difficultyColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(difficulty,
                              style: AppTextStyles.bodyLarge.copyWith(
                                  color: _difficultyColor,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite_rounded : Icons.favorite_border,
                  color: isFavorite ? AppColors.error : null,
                ),
                onPressed: onFavorite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
