import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutsStreakSection extends StatelessWidget {
  final WorkoutStreakEntity streak;

  const WorkoutsStreakSection({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr("Workout's Streak"),
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 150,
          child: Row(
            children: [
              _StreakCard(
                iconPath: 'assets/icons/run.svg',
                title: context.tr("Current Streak"),
                days: streak.currentStreakDays.toString(),
              ),
              const SizedBox(width: 12),
              _StreakCard(
                iconPath: 'assets/icons/weight.svg',
                title: context.tr("Longest Streak"),
                days: streak.longestStreakDays.toString(),
              ),
            ],
          ),
        ),
        if (streak.lastWorkoutDate.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '${context.tr('Last Workout')}: ${streak.lastWorkoutDate}',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
          ),
        ],
      ],
    );
  }
}

class _StreakCard extends StatelessWidget {
  final String iconPath;
  final String title;
  final String days;

  const _StreakCard({
    required this.iconPath,
    required this.title,
    required this.days,
  });

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final cardBorderColor = isDark ? _cyan.withValues(alpha: 0.5) : theme.colorScheme.outline.withValues(alpha: 0.25);
    final gradientColors = isDark
        ? [
            const Color(0xFF063354).withValues(alpha: 0.85),
            const Color(0xFF010E1A).withValues(alpha: 0.95),
          ]
        : [
            theme.colorScheme.surface,
            theme.colorScheme.surface,
          ];
    final cardShadowColor = isDark ? _cyan.withValues(alpha: 0.10) : Colors.black.withValues(alpha: 0.05);

    final titleColor = isDark ? Colors.white : theme.colorScheme.onSurface;
    final bottomContainerColor = isDark ? const Color(0xff253E54) : theme.colorScheme.primary.withValues(alpha: 0.08);
    final streakDaysTextColor = isDark ? Colors.white : theme.colorScheme.onSurface;
    final iconColor = isDark ? const Color(0xff05DFF5) : theme.colorScheme.primary;

    return Container(
      width: 130,
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor, width: 1.2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: cardShadowColor,
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SvgPicture.asset(
                  iconPath,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  width: 24,
                  height: 21,
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Container(
            decoration: BoxDecoration(
                color: bottomContainerColor,
                borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16))),
            height: 65,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SvgPicture.asset('assets/icons/streak.svg',
                        width: 32,
                        height: 40,
                        colorFilter: !isDark ? ColorFilter.mode(theme.colorScheme.primary, BlendMode.srcIn) : null),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          days,
                          style: TextStyle(
                            color: streakDaysTextColor,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                        Text(
                          context.tr('Streak Days'),
                          style: TextStyle(
                              color: isDark ? Colors.white : theme.colorScheme.onSurfaceVariant,
                              fontSize: 15),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
