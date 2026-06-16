import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../providers/programs_provider.dart';
import '../../../../shared/presentation/providers/lookup_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/program_entities.dart';

class WorkoutProgramsScreen extends StatefulWidget {
  const WorkoutProgramsScreen({super.key});

  @override
  State<WorkoutProgramsScreen> createState() => _WorkoutProgramsScreenState();
}

class _WorkoutProgramsScreenState extends State<WorkoutProgramsScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProgramsProvider>().loadPrograms(reset: true);
    });
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<ProgramsProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────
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
                      context.tr('Workout\nPrograms'),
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

            // ── Search bar ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: _SearchBar(
                controller: _searchCtrl,
                onSubmitted: (q) =>
                    context.read<ProgramsProvider>().searchPrograms(q),
                onClear: () {
                  _searchCtrl.clear();
                  context.read<ProgramsProvider>().clearFilters();
                },
              ),
            ),

            const SizedBox(height: 6),

            // ── Body ────────────────────────────────────────────────────────
            Expanded(
              child: Consumer<ProgramsProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.allPrograms.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: _cyan),
                    );
                  }

                  if (provider.hasError && provider.allPrograms.isEmpty) {
                    return _ErrorView(
                      message: provider.errorMessage != null ? context.tr(provider.errorMessage!) : context.tr('Something went wrong'),
                      onRetry: () => provider.loadPrograms(reset: true),
                    );
                  }

                  return RefreshIndicator(
                    color: _cyan,
                    backgroundColor: _cardBg,
                    onRefresh: () => provider.loadPrograms(reset: true),
                    child: ListView(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                      children: [
                        // Recommended Programs
                        if (provider.recommended.isNotEmpty) ...[
                          _SectionTitle('Recommended Programs'),
                          const SizedBox(height: 12),
                          _TwoColumnGrid(
                            programs: provider.recommended,
                            onTap: (id) => _goToDetails(context, id),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Active Workouts
                        if (provider.active.isNotEmpty) ...[
                          _SectionTitle('Active Workouts'),
                          const SizedBox(height: 12),
                          _ActiveProgramCard(
                            program: provider.active.first,
                            onTap: () =>
                                _goToDetails(context, provider.active.first.id),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Categorised sections from API
                        for (final entry in provider.byCategory.entries) ...[
                          _SectionTitle(context.read<LookupProvider>().getLabel('category', entry.key)),
                          const SizedBox(height: 12),
                          _TwoColumnGrid(
                            programs: entry.value,
                            onTap: (id) => _goToDetails(context, id),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // If byCategory is empty, show all programs as a flat grid
                        if (provider.byCategory.isEmpty &&
                            provider.allPrograms.isNotEmpty) ...[
                          _TwoColumnGrid(
                            programs: provider.allPrograms,
                            onTap: (id) => _goToDetails(context, id),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Load-more indicator
                        if (provider.isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child:
                                Center(child: CircularProgressIndicator(color: _cyan)),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToDetails(BuildContext ctx, int programId) {
    ctx.push('/programs/$programId');
  }

  String _humanizeCategory(String code) {
    return code
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ')
        + ' Programs';
  }
}

// ── Search Bar ────────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C4155)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: context.tr('Search programs...'),
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
          prefixIcon:
              const Icon(Icons.search_rounded, color: Colors.white38, size: 20),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, val, __) => val.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white38, size: 18),
                    onPressed: onClear,
                  )
                : const SizedBox.shrink(),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

// ── Section Title ─────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(
        context.tr(text),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      );
}

// ── Two-Column Program Grid ───────────────────────────────────────────────────

class _TwoColumnGrid extends StatelessWidget {
  final List<ProgramEntity> programs;
  final void Function(int id) onTap;

  const _TwoColumnGrid({required this.programs, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.7,
      ),
      itemCount: programs.length,
      itemBuilder: (_, i) => _ProgramCard(
        program: programs[i],
        onTap: () => onTap(programs[i].id),
      ),
    );
  }
}

// ── Program Card (grid tile) ──────────────────────────────────────────────────
class _ProgramCard extends StatelessWidget {
  final ProgramEntity program;
  final VoidCallback onTap;

  const _ProgramCard({
    required this.program,
    required this.onTap,
  });

  static const _cyan = Color(0xFF16D9FF);
  static const _cardBg = Color(0xFF0B2033);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _cyan,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _cyan.withOpacity(0.08),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Top Section ───────────────────────────
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF001426),
                      Color(0xFF03233B),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // ── Title ────────────────────────
                    Positioned(
                      top: 14,
                      left: 14,
                      right: 60,
                      child: Text(
                        program.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _cyan,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                    ),

                    // ── Category Icon ───────────────
                    Positioned(
                      left: 14,
                      bottom: 14,
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7EDB83),
                          borderRadius:
                              BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.directions_run_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),

                    // ── Program Image ───────────────
                    Positioned(
                      right: 0,
                      bottom: 0,
                      left: 100,
                      top: 15,
                      child: program.imageUrl.isNotEmpty
                          ? Image.network(
                              program.imageUrl,
                              width: 130,
                              fit: BoxFit.contain,
                              errorBuilder:
                                  (_, __, ___) =>
                                      _placeholderImage(),
                            )
                          : _placeholderImage(),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom Section ───────────────────────
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFF31475D),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(18),
                  ),
                ),
                child: Column(
                  children: [
                    // ── Stats ──────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _StatItem(
                            icon:
                                Icons.calendar_month_rounded,
                            value:
                                '${program.durationWeeks}',
                            label: 'Weeks',
                          ),
                        ),

                        Expanded(
                          child: _StatItem(
                            icon: Icons.access_time_rounded,
                            value:
                                '${program.daysPerWeek}',
                            label: 'Days',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _StatItem(
                            icon: Icons.timer_outlined,
                            value:
                                '${program.durationMinutes}',
                            label: 'Mins',
                          ),
                        ),

                        Expanded(
                          child: _StatItem(
                            icon: Icons.speed_rounded,
                            value: program.difficultyLabel.isNotEmpty
                                ? program.difficultyLabel
                                : context.read<LookupProvider>().getLabel('difficulty', program.difficultyCode),
                            label: 'Difficulty',
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // ── Button ─────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _cyan,
                          elevation: 0,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          context.tr('Preview'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage() => Container(
        width: 100,
        alignment: Alignment.center,
        child: const Icon(
          Icons.fitness_center_rounded,
          color: Colors.white24,
          size: 50,
        ),
      );
}

// ── Stat Item ──────────────────────────────────────

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  static const _cyan = Color(0xFF16D9FF);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: _cyan,
          size: 16,
        ),

        const SizedBox(width: 6),

        Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              context.tr(label),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ],
    );
  }



  Widget _placeholder() => Container(
        height: 110,
        width: double.infinity,
        color: const Color(0xFF0D1F2D),
        child: const Icon(Icons.fitness_center_rounded,
            color: Colors.white24, size: 36),
      );
}

// ── Meta Row ──────────────────────────────────────────────────────────────────

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 11, color: Colors.white54),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      );
}

// ── Active Program Banner ─────────────────────────────────────────────────────

class _ActiveProgramCard extends StatelessWidget {
  final ProgramEntity program;
  final VoidCallback onTap;

  const _ActiveProgramCard({required this.program, required this.onTap});

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _cyan, width: 1.2),
          boxShadow: [
            BoxShadow(
                color: _cyan.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.tr('Current Programs'),
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      program.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department,
                            color: Colors.orange, size: 14),
                        const SizedBox(width: 4),
                        Text('${program.estimatedCalories} ${context.tr('Kcal')}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11)),
                        const SizedBox(width: 10),
                        const Icon(Icons.timer_outlined,
                            color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Text('${program.durationMinutes} ${context.tr('Mins')}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _cyan,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                        ),
                        child: Text(context.tr('Continue'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(17),
                    bottomRight: Radius.circular(17)),
                child: program.imageUrl.isNotEmpty
                    ? Image.network(program.imageUrl,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imgPlaceholder())
                    : _imgPlaceholder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Image.asset(
        'assets/images/physical-activity-stats-around-person.png',
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF0D1F2D),
            child: const Icon(Icons.fitness_center_rounded,
                color: Colors.white24, size: 40)),
      );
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
                  style: const TextStyle(color: Colors.white54, fontSize: 14)),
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
