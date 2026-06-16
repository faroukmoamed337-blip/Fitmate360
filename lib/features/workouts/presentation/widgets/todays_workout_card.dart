import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';
import '../utils/workout_launcher.dart';

class TodaysWorkoutCard extends StatelessWidget {
  final TodaysWorkoutEntity workout;

  const TodaysWorkoutCard({super.key, required this.workout});

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF022744);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final cardBorderColor = isDark ? _cyan : theme.colorScheme.primary.withValues(alpha: 0.5);
    final shadowColor = isDark ? _cyan.withValues(alpha: 0.18) : Colors.black.withValues(alpha: 0.05);

    final overlayColors = isDark
        ? [const Color(0xFF00000A), const Color(0xFF022744).withValues(alpha: 0.50)]
        : [Colors.white.withValues(alpha: 0.05), theme.colorScheme.surface.withValues(alpha: 0.70)];

    final titleColor = isDark ? Colors.white : theme.colorScheme.onSurface;
    final subtitleColor = isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant;

    final buttonBg = isDark ? Colors.white.withValues(alpha: 0.03) : theme.colorScheme.primary;
    final buttonBorderColor = isDark ? _cyan : theme.colorScheme.primary;
    final buttonTextColor = isDark ? Colors.white : theme.colorScheme.onPrimary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: workout.userProgramDayId != null ? 204 : 148,
          decoration: BoxDecoration(
            color: cardBgColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cardBorderColor, width: 1.3),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: const BorderRadiusDirectional.only(
                    topEnd: Radius.circular(21),
                    bottomEnd: Radius.circular(21),
                  ),
                  child: SizedBox(
                    width: 140,
                    child: workout.imageUrl.isNotEmpty
                        ? Image.network(
                            workout.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _fallbackImage(),
                          )
                        : _fallbackImage(),
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.6,
                      colors: overlayColors,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr("Today's Workout"),
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr(workout.title),
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              height: 0.9,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          workout.difficultyLabel,
                          style: TextStyle(
                            color: _cyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•',
                          style: TextStyle(color: subtitleColor, fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${workout.completedExercises}/${workout.totalExercises} ${context.tr('Exercises')}',
                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/kcal.svg',
                          width: 18.5,
                          height: 18.5,
                          colorFilter: ColorFilter.mode(titleColor, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${workout.calories}',
                          style: TextStyle(color: titleColor, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          context.tr('Kcal'),
                          style: TextStyle(color: subtitleColor, fontSize: 10),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.timer_outlined, color: titleColor, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${workout.durationMins}',
                          style: TextStyle(color: titleColor, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          context.tr('Mins'),
                          style: TextStyle(color: subtitleColor, fontSize: 10),
                        ),
                        if (workout.userProgramDayId == null) ...[
                          const SizedBox(width: 12),
                          _ProgressRing(
                            value: workout.completionPercentage / 100.0,
                            label: '${workout.completionPercentage}%',
                            size: 24,
                            fontSize: 8,
                          ),
                        ]
                      ],
                    ),
                    if (workout.userProgramDayId != null) ...[
                      const Spacer(),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              WorkoutLauncher.launch(context, workout.userProgramDayId);
                            },
                            child: Container(
                              height: 43,
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              decoration: BoxDecoration(
                                color: buttonBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: buttonBorderColor, width: 1.4),
                              ),
                              child: Center(
                                child: Text(
                                  context.tr('Start'),
                                  style: TextStyle(
                                    color: buttonTextColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _ProgressRing(
                            value: workout.completionPercentage / 100.0,
                            label: '${workout.completionPercentage}%',
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackImage() => Container(color: Colors.grey.shade800);
}

class _ProgressRing extends StatelessWidget {
  final double value;
  final String label;
  final double size;
  final double fontSize;

  const _ProgressRing({
    required this.value, 
    required this.label,
    this.size = 40.0,
    this.fontSize = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ringBgColor = isDark ? Colors.white : theme.colorScheme.outline.withValues(alpha: 0.2);
    final ringValueColor = isDark ? const Color(0xFF1BC7F2) : theme.colorScheme.primary;
    final ringTextColor = isDark ? Colors.white : theme.colorScheme.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0.0, 1.0),
            strokeWidth: size > 30 ? 6 : 3,
            backgroundColor: ringBgColor,
            valueColor: AlwaysStoppedAnimation<Color>(ringValueColor),
            strokeCap: StrokeCap.butt,
          ),
          Center(
            child: Text(
              label,
              style: TextStyle(
                color: ringTextColor,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
