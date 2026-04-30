import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/stat_card.dart';

/// Home dashboard — shows greeting, today's summary, and quick actions.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Gradient App Bar ────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Hello, ${user?.firstName ?? 'Athlete'} 👋',
                      style: AppTextStyles.bodyLarge
                          .copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ready to crush today\'s workout?',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: Colors.white.withOpacity(0.85)),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Daily Stats ─────────────────────────────────────────────
                const SectionHeader(title: "Today's Stats"),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.local_fire_department_rounded,
                        label: 'Calories',
                        value: '480',
                        unit: 'kcal',
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.timer_rounded,
                        label: 'Duration',
                        value: '42',
                        unit: 'min',
                        color: AppColors.border,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.fitness_center_rounded,
                        label: 'Sets',
                        value: '18',
                        unit: 'done',
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Today's Workout ─────────────────────────────────────────
                const SectionHeader(title: "Today's Workout", actionLabel: 'View All'),
                const SizedBox(height: 12),
                _TodayWorkoutCard(),
                const SizedBox(height: 28),

                // ── Quick Categories ────────────────────────────────────────
                const SectionHeader(title: 'Categories'),
                const SizedBox(height: 12),
                _CategoryGrid(),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Internal Widgets ──────────────────────────────────────────────────────────

class _TodayWorkoutCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.darkGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('CHEST & TRICEPS',
                      style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 10),
                Text('Power Pump\nChest Day',
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: Colors.white, height: 1.3)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        color: Colors.white54, size: 14),
                    const SizedBox(width: 4),
                    Text('45 min',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: Colors.white54)),
                    const SizedBox(width: 16),
                    const Icon(Icons.flash_on_rounded,
                        color: Colors.white54, size: 14),
                    const SizedBox(width: 4),
                    Text('8 exercises',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: Colors.white54)),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  child: const Text('Start Now'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.fitness_center_rounded,
                color: AppColors.primary, size: 40),
          ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final _categories = const [
    ('Strength', Icons.fitness_center_rounded, AppColors.primary),
    ('Cardio', Icons.directions_run_rounded, AppColors.border),
    ('Yoga', Icons.self_improvement_rounded, AppColors.background),
    ('HIIT', Icons.flash_on_rounded, AppColors.cardBg),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: _categories.map((cat) {
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cat.$3.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cat.$3.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(cat.$2, color: cat.$3, size: 28),
                const SizedBox(width: 10),
                Text(cat.$1,
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: cat.$3)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
