import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';

class StreakProgressSection extends StatelessWidget {
  final int streakDays;
  final double currentWeight;
  final double targetWeight;

  const StreakProgressSection({
    super.key,
    required this.streakDays,
    required this.currentWeight,
    required this.targetWeight,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        // LEFT: Streak Days
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outline.withOpacity(0.5)),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFF9800),
                  size: 48,
                ),
                const SizedBox(height: 8),
                Text(
                  streakDays.toString(),
                  style: AppTextStyles.h1.copyWith(
                    fontSize: 40,
                    height: 1.1,
                    color: colorScheme.onSurface,
                    shadows: isDark
                        ? [
                            const Shadow(
                              color: Colors.white24,
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                ),
                Text(
                  'Streak Days',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // RIGHT: Progress Overview
        Expanded(
          flex: 6,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outline.withOpacity(0.5)),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Progress Overview',
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 16,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${currentWeight.toStringAsFixed(1)} kg',
                          style: AppTextStyles.h2.copyWith(
                            fontSize: 24,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Current',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${targetWeight.toStringAsFixed(1)} kg',
                          style: AppTextStyles.h2.copyWith(
                            fontSize: 24,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Target',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: targetWeight > 0 && currentWeight > 0 
                           ? (currentWeight / targetWeight).clamp(0.0, 1.0) 
                           : 0.0,
                    minHeight: 8,
                    backgroundColor: isDark ? const Color(0xFF264156) : colorScheme.onSurface.withOpacity(0.06),
                    valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
