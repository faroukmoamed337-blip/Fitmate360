import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_colors_light.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/home_entities.dart';
import '../providers/home_provider.dart';
import '../../../workouts/presentation/utils/workout_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().fetchHomeData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final homeProvider = context.watch<HomeProvider>();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => homeProvider.fetchHomeData(),
          child: _buildBody(context, homeProvider, isDark),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, HomeProvider provider, bool isDark) {
    final theme = Theme.of(context);

    if (provider.isLoading && provider.homeData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.hasError && provider.homeData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              provider.errorMessage ?? context.tr("An error occurred."),
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => provider.fetchHomeData(),
              child: Text(context.tr("Retry")),
            ),
          ],
        ),
      );
    }

    final data = provider.homeData;
    if (data == null) {
      return Center(child: Text(context.tr("No data available.")));
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, data.user, isDark),
          const SizedBox(height: 24),
          _buildTopCards(context, data.progressOverview, isDark),
          const SizedBox(height: 24),
          _buildSectionTitle(context, context.tr("Today's Summary")),
          const SizedBox(height: 16),
          _buildSummary(context, data.todaySummary, isDark),
          const SizedBox(height: 30),
          if (data.dailyChallenge != null) ...[
            _buildSectionTitle(context, context.tr("Daily Challenge")),
            const SizedBox(height: 16),
            _buildDailyChallenge(context, data.dailyChallenge!, isDark),
            const SizedBox(height: 30),
          ],
          _buildSectionTitle(context, context.tr("Today's Workout")),
          const SizedBox(height: 16),
          _buildWorkoutCard(context, data.todayWorkout, isDark),
          const SizedBox(height: 30),
          if (data.activePrograms.isNotEmpty) ...[
            _buildSectionTitle(context, context.tr("Active Programs")),
            const SizedBox(height: 16),
            _buildActivePrograms(context, data.activePrograms, isDark),
            const SizedBox(height: 30),
          ],
          if (data.dailyTip != null) ...[
            _buildSectionTitle(context, context.tr("Daily Tip")),
            const SizedBox(height: 16),
            _buildDailyTip(context, data.dailyTip!, isDark),
            const SizedBox(height: 30),
          ],
          if (data.activityFeed.isNotEmpty) ...[
            _buildSectionTitle(context, context.tr("Activity Feed")),
            const SizedBox(height: 16),
            _buildActivityFeed(context, data.activityFeed, isDark),
            const SizedBox(height: 30),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildHeader(BuildContext context, HomeUserEntity user, bool isDark) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              isDark
                  ? "assets/images/fitmate360.png"
                  : "assets/images/logo_light.png",
              height: 60,
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => themeProvider.toggleTheme(),
                  icon: Icon(
                    isDark ? Icons.light_mode : Icons.dark_mode_outlined,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                // if (user.profilePhotoUrl != null &&
                //     user.profilePhotoUrl!.isNotEmpty)
                //   CircleAvatar(
                //     backgroundImage: NetworkImage(user.profilePhotoUrl!),
                //     radius: 18,
                //   )
                // else
                //   CircleAvatar(
                //     backgroundColor:
                //         Theme.of(context).colorScheme.primary.withOpacity(0.2),
                //     radius: 18,
                //     child: Icon(Icons.person,
                //         color: Theme.of(context).colorScheme.primary),
                //   ),
              ],
            )
          ],
        ),
        const SizedBox(height: 24),
        Text(
          '${context.tr("welcome_back")}, ${user.fullName}',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ],
    );
  }

  Widget _buildTopCards(
      BuildContext context, ProgressOverviewEntity progress, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            context,
            image: "assets/icons/streak.svg",
            value: progress.streakDays.toString(),
            label: 'Streak Days',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: _buildProgressOverviewCard(context, progress, isDark),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context,
      {required String image, required String value, required String label}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : theme.colorScheme.onSurface;

    return SizedBox(
      height: 130,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: SvgPicture.asset(image, fit: BoxFit.contain),
          ),
          Positioned(
            left: 5,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    height: 0.9,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(label),
                  style: TextStyle(
                    color: isDark
                        ? Colors.white70
                        : theme.colorScheme.onSurfaceVariant,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressOverviewCard(
      BuildContext context, ProgressOverviewEntity progress, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;
    final double ratio = progress.targetWeight > 0
        ? (progress.currentWeight / progress.targetWeight)
        : 0.0;
    // Keep it simple for now, since progress percentage isn't explicitly provided, calculate ratio roughly.

    return Container(
      height: 125,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff010211) : colorScheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: isDark
            ? null
            : Border.all(
                color: colorScheme.outline.withOpacity(0.2), width: 1.2),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    spreadRadius: 1)
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr("Progress Overview"),
            style: TextStyle(
              color: isDark ? Colors.white : colorScheme.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${progress.currentWeight.toStringAsFixed(1)} ${context.tr('Kg')}",
                style: TextStyle(
                  color: isDark ? Colors.white : colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "${progress.targetWeight.toStringAsFixed(1)} ${context.tr('Kg')}",
                style: const TextStyle(
                  color: Color(0xff00CFFF),
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor:
                  isDark ? Colors.white : colorScheme.outline.withOpacity(0.15),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xff00CFFF)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (progress.bmi != null)
                Text(
                  "BMI: ${progress.bmi!.toStringAsFixed(1)}",
                  style: TextStyle(
                    color:
                        isDark ? Colors.white54 : colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                )
              else
                const SizedBox(),
              Text(
                context.tr("Target Weight"),
                style: TextStyle(
                  color: isDark ? Colors.white38 : colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(
      BuildContext context, TodaySummaryEntity summary, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xff1BC7F2), width: 1.2),
        borderRadius: BorderRadius.circular(22),
        color: isDark ? const Color(0xff021426) : colorScheme.surface,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 15,
                    spreadRadius: 1)
              ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatTile(
                        image: "assets/icons/footprint_2210375.svg",
                        value: summary.steps.value.toStringAsFixed(0),
                        label: "Steps",
                        color: const Color(0xff7AC284),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatTile(
                        image: "assets/icons/kcal.svg",
                        value: summary.calories.value.toStringAsFixed(0),
                        label: "Kcal",
                        color: const Color(0xffFF5B12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatTile(
                        image: "assets/icons/later.svg",
                        value: summary.water.value.toStringAsFixed(1),
                        label: "Liter",
                        color: const Color(0xff6EA0D7),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatTile(
                        image: "assets/icons/sleep.svg",
                        value:
                            "${(summary.sleep.value / 60).toStringAsFixed(1)}${context.tr('h')}",
                        label: "Sleep",
                        color: const Color(0xff343D9A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 122,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xff253E54)
                    : colorScheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 3),
                  SvgPicture.asset(
                    "assets/icons/timer.svg",
                    colorFilter: ColorFilter.mode(
                      isDark ? Colors.white : colorScheme.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    summary.minutesTracked.value.toStringAsFixed(0),
                    style: TextStyle(
                      color: isDark ? Colors.white : colorScheme.onSurface,
                      fontSize: 31,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    context.tr("Mins Tracked"),
                    style: TextStyle(
                      color: isDark
                          ? Colors.white54
                          : colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(
      {required String image,
      required String value,
      required String label,
      required Color color}) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          SvgPicture.asset(image, width: 25, height: 25, fit: BoxFit.contain),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      height: 1),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w400),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutCard(
      BuildContext context, HomeWorkoutEntity? workout, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;

    if (workout == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff021426) : colorScheme.surface,
          border: Border.all(
            color: isDark
                ? const Color(0xff1BC7F2).withOpacity(0.3)
                : colorScheme.outline.withOpacity(0.25),
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04), blurRadius: 15)
                ],
        ),
        child: Center(
          child: Text(
            context.tr("No workout scheduled for today."),
            style: TextStyle(
                color: isDark ? Colors.white54 : colorScheme.onSurfaceVariant,
                fontSize: 16),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff021426) : colorScheme.surface,
        border: Border.all(
            color: isDark
                ? const Color(0xff1BC7F2)
                : colorScheme.outline.withOpacity(0.25),
            width: 1.2),
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15)
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: colorScheme.surfaceContainerHighest,
                  image: workout.imageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(workout.imageUrl),
                          fit: BoxFit.cover)
                      : null,
                ),
                child: workout.imageUrl.isEmpty
                    ? const Icon(Icons.fitness_center)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      style: TextStyle(
                          color: isDark ? Colors.white : colorScheme.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      workout.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: isDark
                              ? Colors.white70
                              : colorScheme.onSurfaceVariant,
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${workout.durationMins} Mins • ${workout.calories} kcal",
                style: const TextStyle(
                    color: Color(0xff1BC7F2),
                    fontSize: 15,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                "${context.tr('Difficulty')}: ${workout.difficultyLabel}",
                style: TextStyle(
                    color:
                        isDark ? Colors.white70 : colorScheme.onSurfaceVariant,
                    fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: LinearProgressIndicator(
              value: workout.completionPercentage / 100.0,
              minHeight: 8,
              backgroundColor:
                  isDark ? Colors.white : colorScheme.outline.withOpacity(0.15),
              valueColor: const AlwaysStoppedAnimation(Color(0xff1BC7F2)),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "${workout.completedExercises} / ${workout.totalExercises} Exercises",
              style: TextStyle(
                  color: isDark ? Colors.white54 : colorScheme.onSurfaceVariant,
                  fontSize: 13),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (workout.userProgramDayId != null) {
                      WorkoutLauncher.launch(context, workout.userProgramDayId!);
                    }
                  },
                  child: Container(
                    height: 55,
                    decoration: BoxDecoration(
                      color: const Color(0xff2B388F),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        context.tr("Start Workout"),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyChallenge(
      BuildContext context, DailyChallengeEntity challenge, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surfaceContainerHighest.withOpacity(0.3)
            : colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                challenge.title,
                style: TextStyle(
                    color:
                        isDark ? Colors.white : colorScheme.onPrimaryContainer,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text("+${challenge.pointsReward} pts",
                        style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            challenge.description,
            style: TextStyle(
                color: isDark
                    ? Colors.white70
                    : colorScheme.onPrimaryContainer.withOpacity(0.8),
                fontSize: 14),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: challenge.progressPercentage / 100.0,
            backgroundColor: isDark ? Colors.black26 : Colors.white54,
            valueColor: AlwaysStoppedAnimation(colorScheme.primary),
          ),
          const SizedBox(height: 8),
          Text(
            "${challenge.currentValue.toStringAsFixed(0)} / ${challenge.targetValue.toStringAsFixed(0)}",
            style: TextStyle(
                color: isDark
                    ? Colors.white54
                    : colorScheme.onPrimaryContainer.withOpacity(0.6),
                fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildActivePrograms(
      BuildContext context, List<ActiveProgramEntity> programs, bool isDark) {
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: programs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final p = programs[index];
          return GestureDetector(
            onTap: () {
              if (p.userProgramDayId != null) {
                WorkoutLauncher.launch(context, p.userProgramDayId!);
              }
            },
            child: Container(
              width: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: p.imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(p.imageUrl),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                            Colors.black.withOpacity(0.4), BlendMode.darken))
                    : null,
                color: Theme.of(context).colorScheme.primary,
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(p.categoryLabel,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Text(p.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: p.progressPercentage / 100.0,
                  backgroundColor: Colors.white30,
                  valueColor: const AlwaysStoppedAnimation(Color(0xff1BC7F2)),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${p.completedWorkouts}/${p.totalWorkouts} Workouts",
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                    Text(p.currentDayStatus,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      ),
    );
  }

  Widget _buildDailyTip(BuildContext context, DailyTipEntity tip, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surfaceContainerLow
            : colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb, color: Colors.amber, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip.title,
                    style: TextStyle(
                        color: isDark ? Colors.white : colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 6),
                Text(tip.content,
                    style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : colorScheme.onSurfaceVariant,
                        fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityFeed(
      BuildContext context, List<ActivityFeedEntity> feed, bool isDark) {
    return Column(
      children: feed.map((item) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundImage:
                item.imageUrl != null ? NetworkImage(item.imageUrl!) : null,
            child:
                item.imageUrl == null ? const Icon(Icons.notifications) : null,
          ),
          title: Text(item.title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          subtitle: Text(item.subtitle, style: const TextStyle(fontSize: 13)),
          trailing: Text(item.createdAt,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        );
      }).toList(),
    );
  }
}
