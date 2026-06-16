import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/localization/app_localizations.dart';

class AiCoachScreen extends StatelessWidget {
  const AiCoachScreen({super.key});

  static const _cyan = Color(0xFF00CFFF);
  static const _cardBg = Color(0xFF0B2033);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final headerBgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final headerBorderColor = isDark ? _cyan.withOpacity(0.25) : theme.colorScheme.outline.withValues(alpha: 0.25);

    final cardBgColor = isDark ? _cardBg : theme.colorScheme.surface;
    final cardBorderColor = isDark ? _cyan.withOpacity(0.2) : theme.colorScheme.outline.withValues(alpha: 0.25);
    final shadowColor = isDark ? _cyan.withOpacity(0.08) : Colors.black.withValues(alpha: 0.04);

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
                          'assets/icons/ai_icon.svg',
                          width: 24,
                          colorFilter: const ColorFilter.mode(_cyan, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('AI Coach'),
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('Your smart fitness assistant'),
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
                              _cyan.withOpacity(0.35),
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
                                color: _cyan,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: _cyan,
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
                        context.tr('We are building your personal AI-powered fitness coach to help you train smarter, stay motivated, and achieve your goals faster.'),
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
                          _FeatureTile(
                            icon: Icons.fitness_center_rounded,
                            text: 'Smart workout recommendations',
                          ),
                          SizedBox(height: 12),
                          _FeatureTile(
                            icon: Icons.query_stats_rounded,
                            text: 'AI-powered progress insights',
                          ),
                          SizedBox(height: 12),
                          _FeatureTile(
                            icon: Icons.psychology_alt_rounded,
                            text: 'Real-time coaching assistance',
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
                            backgroundColor: _cyan,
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

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureTile({
    required this.icon,
    required this.text,
  });

  static const _cyan = Color(0xFF00CFFF);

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
              color: _cyan.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: _cyan,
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
