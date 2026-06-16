import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutsCompletedSection extends StatelessWidget {
  final List<CompletedWorkoutEntity> completedWorkouts;

  const WorkoutsCompletedSection({super.key, required this.completedWorkouts});

  static const _cyan = Color(0xFF1BC7F2);

  // Format ISO date → "Completed On 24 Oct. 2025 02:30 Pm"
  String _formatDate(String raw, BuildContext context) {
    if (raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final h = dt.hour > 12 ? dt.hour - 12 : dt.hour == 0 ? 12 : dt.hour;
      final m = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'Pm' : 'Am';
      return '${context.tr('completed_on')} ${dt.day} ${context.tr(months[dt.month - 1])}. ${dt.year} $h:$m ${context.tr(period)}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasData = completedWorkouts.isNotEmpty;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final linkColor = isDark ? _cyan : theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('Workouts Completed'),
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Text(
                context.tr('All Workout'),
                style: TextStyle(
                  color: linkColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (!hasData)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              context.tr("No workouts completed yet. Start your fitness journey!"),
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
            ),
          )
        else
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: completedWorkouts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final item = completedWorkouts[i];
                return _CompletedCard(
                  imageUrl: item.imageUrl,
                  title: item.title,
                  stats: '${item.calories} ${context.tr('kcal')} • ${item.durationMins} ${context.tr('mins')}',
                  date: _formatDate(item.completedAt, context),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _CompletedCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String stats;
  final String date;

  const _CompletedCard({
    required this.imageUrl,
    required this.title,
    required this.stats,
    required this.date,
  });

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final borderColor = isDark ? const Color(0xFF2C4155) : theme.colorScheme.outline.withValues(alpha: 0.25);
    final titleColor = isDark ? Colors.white : theme.colorScheme.onSurface;
    final subtitleColor = isDark ? Colors.white54 : theme.colorScheme.onSurfaceVariant;
    final activeColor = isDark ? _cyan : theme.colorScheme.primary;

    return Container(
      width: 210,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: imageUrl.isNotEmpty
                      ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallbackIcon(subtitleColor))
                      : _fallbackIcon(subtitleColor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr(title),
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stats,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      date,
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 10,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: activeColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: activeColor, width: 1.2),
                ),
                child: Icon(Icons.check_rounded, color: activeColor, size: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fallbackIcon(Color color) {
    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: SvgPicture.asset(
          'assets/icons/fitness_icon.svg',
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      ),
    );
  }
}
