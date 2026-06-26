import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';
import '../utils/workout_launcher.dart';

class CurrentProgramCard extends StatefulWidget {
  final List<CurrentProgramEntity> programs;

  const CurrentProgramCard({super.key, required this.programs});

  @override
  State<CurrentProgramCard> createState() => _CurrentProgramCardState();
}

class _CurrentProgramCardState extends State<CurrentProgramCard> {
  int _currentIndex = 0;

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF022744);

  @override
  Widget build(BuildContext context) {
    if (widget.programs.isEmpty) {
      return const SizedBox.shrink(); // Using an empty state as requested
    }

    final program = widget.programs[_currentIndex];
    return Column(
      children: [
        _buildCard(
          title: program.title,
          description: program.description,
          totalCalories: program.caloriesPerWorkoutAvg,
          durationMinutes: program.durationMinsAvg,
          progressPercentage: program.progressPercentage,
          imageUrl: program.imageUrl,
        ),
        const SizedBox(height: 14),
        // Pagination dots
        if (widget.programs.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: List.generate(
                widget.programs.length, (i) => _dot(context, i == _currentIndex)),
          ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required String description,
    required int totalCalories,
    required int durationMinutes,
    required int progressPercentage,
    required String imageUrl,
  }) {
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

    return GestureDetector(
      onTap: () {
        final p = widget.programs[_currentIndex];
        if (p.userProgramId == null) {
          context.push('/programs/${p.programId}');
        } else if (p.userProgramDayId != null) {
          WorkoutLauncher.launch(context, p.userProgramDayId!);
        }
      },
      onHorizontalDragEnd: (details) {
        if (widget.programs.length <= 1) return;
        if (details.primaryVelocity == null) return;
        if (details.primaryVelocity! < 0) {
          setState(() =>
              _currentIndex = (_currentIndex + 1) % widget.programs.length);
        } else if (details.primaryVelocity! > 0) {
          setState(() => _currentIndex =
              (_currentIndex - 1 + widget.programs.length) %
                  widget.programs.length);
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 18,
            sigmaY: 18,
          ),
          child: Container(
            height: 220,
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
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(21),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _fallbackImage(),
                          )
                        : _fallbackImage(),
                  ),
                ),

                // ── DARK/LIGHT OVERLAY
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.programs[_currentIndex].userProgramId == null ? context.tr('Recommended') : context.tr('Current Programs'),
                        style: TextStyle(
                          color: subtitleColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        context.tr(title),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          height: 0.9,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/kcal.svg',
                            width: 18.5,
                            height: 18.5,
                            colorFilter: ColorFilter.mode(
                              titleColor,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$totalCalories',
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            context.tr('Kcal'),
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.timer_outlined,
                            color: titleColor,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$durationMinutes',
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            context.tr('Mins'),
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              final p = widget.programs[_currentIndex];
                              if (p.userProgramId == null) {
                                // Navigate to program details
                                context.push('/programs/${p.programId}');
                              } else if (p.userProgramDayId != null) {
                                // Program is enrolled, continue day
                                WorkoutLauncher.launch(context, p.userProgramDayId!);
                              }
                            },
                            child: Container(
                              height: 43,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: buttonBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: buttonBorderColor,
                                  width: 1.4,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  widget.programs[_currentIndex].userProgramId == null ? context.tr('Enroll') : context.tr('Continue'),
                                  style: TextStyle(
                                    color: buttonTextColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (widget.programs[_currentIndex].userProgramId != null) ...[
                            const SizedBox(width: 15),
                            _ProgressRing(
                              value: progressPercentage / 100.0,
                              label: '$progressPercentage%',
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fallbackImage() => Image.asset(
        'assets/images/current_programms.png',
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox(height: 160),
      );

  Widget _dot(BuildContext context, bool active) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dotColor = active
        ? (isDark ? _cyan : theme.colorScheme.primary)
        : (isDark ? Colors.white : theme.colorScheme.outline);
    return Container(
      height: 8,
      width: 8,
      margin: const EdgeInsets.symmetric(horizontal: 2.5),
      decoration: BoxDecoration(
        color: dotColor,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final double value;
  final String label;

  const _ProgressRing({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final ringBgColor = isDark ? Colors.white : theme.colorScheme.outline.withValues(alpha: 0.2);
    final ringValueColor = isDark ? const Color(0xFF1BC7F2) : theme.colorScheme.primary;
    final ringTextColor = isDark ? Colors.white : theme.colorScheme.onSurface;

    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0.0, 1.0),
            strokeWidth: 6,
            backgroundColor: ringBgColor,
            valueColor: AlwaysStoppedAnimation<Color>(ringValueColor),
            strokeCap: StrokeCap.butt,
          ),
          Center(
            child: Text(
              label,
              style: TextStyle(
                color: ringTextColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
