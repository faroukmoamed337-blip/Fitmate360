import 'package:fitmate360/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';

class WorkoutsActionButtons extends StatelessWidget {
  const WorkoutsActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final exploreColor =
        isDark ? const Color(0xFF05DFF5) : theme.colorScheme.primary;

    final historyBg = isDark
        ? const Color(0xFF343434)
        : theme.colorScheme.primary.withValues(alpha: 0.12);
    final historyBorder = isDark ? const Color(0xFF343434) : Colors.transparent;
    final historyTextColor =
        isDark ? Colors.white70 : theme.colorScheme.primary;

    return Row(
      children: [
        // Explore Programs – filled cyan → /programs
        Expanded(
          child: GestureDetector(
            onTap: () => context.push(AppConstants.programsRoute),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: exploreColor,
                borderRadius:
                    const BorderRadius.only(bottomRight: Radius.circular(10)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/fitness_icon.svg',
                    width: 20,
                    height: 20,
                    colorFilter:
                        const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('explore_programs'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Workout History – outlined dark
        Expanded(
          child: GestureDetector(
            onTap: () => context.push('/workout-history'),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: historyBg,
                borderRadius:
                    const BorderRadius.only(bottomRight: Radius.circular(10)),
                border: Border.all(color: historyBorder, width: 1.2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded,
                      color: historyTextColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('workout_history'),
                    style: TextStyle(
                      color: historyTextColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
