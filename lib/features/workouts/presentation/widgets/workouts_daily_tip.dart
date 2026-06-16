import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutsDailyTip extends StatelessWidget {
  final WorkoutDailyTipEntity? tip;
  final bool isRefreshing;
  final VoidCallback? onRefresh;

  const WorkoutsDailyTip({
    super.key,
    required this.tip,
    this.isRefreshing = false,
    this.onRefresh,
  });

  static const _cardBg = Color(0xFF253E54);
  static const _cyan = Color(0xFF1BC7F2);

  static const _defaultTip =
      'Contrary to popular belief, Lorem Ipsum is not simply random text. '
      'It has roots in a piece of classical Latin literature from 45 BC, '
      'making it over 2000 years old.';

  @override
  Widget build(BuildContext context) {
    final displayText =
        (tip?.content.isNotEmpty ?? false) ? tip!.content : _defaultTip;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final borderColor = isDark ? _cardBg : theme.colorScheme.outline.withValues(alpha: 0.25);
    final titleColor = isDark ? Colors.white : theme.colorScheme.onSurface;
    final bodyColor = isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant;
    final iconColor = isDark ? Colors.white54 : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    "assets/icons/daily_tip.svg",
                    colorFilter: !isDark ? ColorFilter.mode(theme.colorScheme.primary, BlendMode.srcIn) : null,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    context.tr('Daily Tip'),
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (onRefresh != null)
                GestureDetector(
                  onTap: isRefreshing ? null : onRefresh,
                  child: isRefreshing
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: iconColor,
                          ),
                        )
                      : Icon(Icons.refresh_rounded,
                          color: iconColor, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            context.tr(displayText),
            style: TextStyle(
              color: bodyColor,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
