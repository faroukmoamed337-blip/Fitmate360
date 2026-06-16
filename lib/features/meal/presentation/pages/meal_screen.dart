import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/localization/app_localizations.dart';

class MealScreen extends StatelessWidget {
  const MealScreen({super.key});

  static const _green = Color(0xFF7EE081);
  static const _cardBg = Color(0xFF0B2033);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final headerBgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final headerBorderColor = isDark ? _green.withOpacity(0.25) : theme.colorScheme.outline.withValues(alpha: 0.25);

    final cardBgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final cardBorderColor = isDark ? _green.withOpacity(0.2) : theme.colorScheme.outline.withValues(alpha: 0.25);
    final shadowColor = isDark ? _green.withOpacity(0.08) : Colors.black.withValues(alpha: 0.04);

    final titleColor = theme.colorScheme.onSurface;
    final subtitleColor = theme.colorScheme.onSurfaceVariant;

    final circleBgColor = isDark ? const Color(0xFF10293D) : theme.colorScheme.primary.withValues(alpha: 0.08);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ─────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: headerBgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: headerBorderColor,
                        ),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/meal_icon.svg',
                          width: 24,
                          colorFilter: const ColorFilter.mode(_green, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('Meal Planner'),
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('Personalized nutrition & meals'),
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // ── Main Card ─────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardBgColor,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: cardBorderColor,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: shadowColor,
                        blurRadius: 25,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Food Icon
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              _green.withOpacity(0.35),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 74,
                            height: 74,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: circleBgColor,
                              border: Border.all(
                                color: _green,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.restaurant_menu_rounded,
                              color: _green,
                              size: 34,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      Text(
                        context.tr('Coming Soon'),
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        context.tr('We are preparing your personalized meal planner to help you eat healthier, track nutrition, and reach your fitness goals faster.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: subtitleColor,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Features
                      Column(
                        children: const [
                          _MealFeatureTile(
                            icon: Icons.local_fire_department_rounded,
                            text: 'Daily calorie tracking',
                          ),
                          SizedBox(height: 12),
                          _MealFeatureTile(
                            icon: Icons.food_bank_rounded,
                            text: 'Smart meal recommendations',
                          ),
                          SizedBox(height: 12),
                          _MealFeatureTile(
                            icon: Icons.monitor_heart_rounded,
                            text: 'Macro & nutrition insights',
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            context.tr('Notify Me'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MealFeatureTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MealFeatureTile({
    required this.icon,
    required this.text,
  });

  static const _green = Color(0xFF7EE081);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tileBgColor = isDark ? const Color(0xFF10293D) : theme.colorScheme.primary.withValues(alpha: 0.08);
    final textColor = isDark ? Colors.white70 : theme.colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: tileBgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: _green,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              context.tr(text),
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
