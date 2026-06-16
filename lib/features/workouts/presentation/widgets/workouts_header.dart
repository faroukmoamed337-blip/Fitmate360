import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutsHeader extends StatelessWidget {
  const WorkoutsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = theme.colorScheme.onSurface;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: SVG icon + title stacked vertically
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                'assets/icons/workouts.svg',
                width: 52,
                height: 52,
                colorFilter: ColorFilter.mode(
                  isDark ? const Color(0xFF1BC7F2) : theme.colorScheme.primary,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('workouts'),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
        // Right: theme toggle + notification
        Row(
          children: [
            IconButton(
              icon: Icon(
                themeProvider.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: iconColor,
                size: 26,
              ),
              onPressed: () => themeProvider.toggleTheme(),
            ),
            // Stack(
            //   children: [
            //     // IconButton(
            //     //   icon: Icon(
            //     //     Icons.notifications_none_rounded,
            //     //     color: iconColor,
            //     //     size: 26,
            //     //   ),
            //     //   onPressed: () {},
            //     // ),
            //     Positioned(
            //       right: 8,
            //       top: 8,
            //       child: Container(
            //         width: 9,
            //         height: 9,
            //         decoration: BoxDecoration(
            //           color: isDark ? const Color(0xFF1BC7F2) : theme.colorScheme.primary,
            //           shape: BoxShape.circle,
            //         ),
            //       ),
            //     ),
            //   ],
            // ),
          ],
        ),
      ],
    );
  }
}
