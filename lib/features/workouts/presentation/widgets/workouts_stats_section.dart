import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutsStatsSection extends StatelessWidget {
  final SelectedDaySummaryEntity summary;

  const WorkoutsStatsSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final calories = summary.caloriesBurned;
    final activityMins = summary.durationSpentMins;
    final completed = summary.completedCount;

    // Format activity: e.g., 2.5 → "2h, 30 min"
    final actHours = activityMins ~/ 60;
    final actMins = activityMins % 60;
    final actLabel = (actHours > 0)
        ? '${actHours}${context.tr('h')}, $actMins ${context.tr('min')}'
        : '$actMins ${context.tr('min')}';

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr("Selected Day Summary"),
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _buildStatCard(
              context,
              value: '${calories.toStringAsFixed(0)} ${context.tr('kcal')}',
              label: 'Energy',
              ringColor: const Color(0xFFFF5B12),
              image: "assets/icons/kcal.svg",
              colorimage: const Color(0xFFFF5B12),
              progress: (calories / 1000).clamp(0.0, 1.0),
            ),
            const SizedBox(width: 10),
            _buildStatCard(
              context,
              value: actLabel,
              label: 'Activity',
              ringColor: const Color(0xFF73BE80),
              image: "assets/icons/run.svg",
              colorimage: const Color(0xFF73BE80),
              progress: (activityMins / 60).clamp(0.0, 1.0), // Assuming 1 hour is a good max for progress
            ),
            const SizedBox(width: 10),
            _buildStatCard(
              context,
              value: '$completed / ${summary.workoutCount}',
              label: 'Completed',
              ringColor: const Color(0xFF1BC7F2),
              image: "assets/icons/full_body.svg", // Replaced sleep with workout icon
              colorimage: const Color(0xFF1BC7F2),
              progress: summary.workoutCount > 0 ? (completed / summary.workoutCount).clamp(0.0, 1.0) : 0.0,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String value,
    required String label,
    required Color ringColor,
    required String image,
    required Color colorimage,
    required double progress,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xff253E54) : theme.colorScheme.surface;
    final borderColor = isDark ? const Color(0xFF2C4155) : theme.colorScheme.outline.withValues(alpha: 0.25);
    final textColor = isDark ? Colors.white : theme.colorScheme.onSurface;
    final subtitleColor = isDark ? Colors.white54 : theme.colorScheme.onSurfaceVariant;
    final trackColor = isDark ? Colors.white.withValues(alpha: 0.15) : theme.colorScheme.outline.withValues(alpha: 0.15);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 58,
              height: 58,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 5,
                    backgroundColor: trackColor,
                    valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                    strokeCap: StrokeCap.round,
                  ),
                  Center(
                    child: SvgPicture.asset(
                      image,
                      colorFilter: ColorFilter.mode(colorimage, BlendMode.srcIn),
                      width: 24,
                      height: 24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(label),
              textAlign: TextAlign.center,
              style: TextStyle(color: subtitleColor, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
