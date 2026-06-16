import 'package:flutter/material.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';

class BodyProgressSection extends StatelessWidget {
  final BodyProgressEntity progress;

  const BodyProgressSection({
    super.key,
    required this.progress,
  });

  static const _cyan = Color(0xFF1BC7F2);
  static const _cardBg = Color(0xFF021426);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final cardBorderColor = isDark ? _cyan : theme.colorScheme.primary.withValues(alpha: 0.5);
    final titleColor = theme.colorScheme.onSurface;
    final subtitleColor = theme.colorScheme.onSurfaceVariant;

    final valueColor = isDark ? _cyan : theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Body Progress'),
          style: TextStyle(
            color: titleColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: cardBgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: cardBorderColor,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Weight',
                value: '${progress.weight}',
                unit: progress.weightUnit,
                valueColor: valueColor,
                titleColor: titleColor,
                subtitleColor: subtitleColor,
              ),
              Container(
                height: 40,
                width: 1,
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
              _StatItem(
                label: 'BMI',
                value: '${progress.bmi}',
                unit: '',
                valueColor: valueColor,
                titleColor: titleColor,
                subtitleColor: subtitleColor,
              ),
              Container(
                height: 40,
                width: 1,
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
              _StatItem(
                label: 'Last Update',
                value: progress.progressDate,
                unit: '',
                valueColor: valueColor,
                titleColor: titleColor,
                subtitleColor: subtitleColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color valueColor;
  final Color titleColor;
  final Color subtitleColor;

  const _StatItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.valueColor,
    required this.titleColor,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.tr(label),
          style: TextStyle(
            color: subtitleColor,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                color: titleColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 2),
              Text(
                context.tr(unit),
                style: TextStyle(
                  color: valueColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ]
          ],
        ),
      ],
    );
  }
}
