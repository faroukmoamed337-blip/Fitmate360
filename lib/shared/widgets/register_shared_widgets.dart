import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';
import 'language_toggle_button.dart';

/// Shared screen header: logo image + icon buttons (theme toggle, notification).
/// Matches layout from login_screen.dart exactly.
class RegisterHeader extends StatelessWidget {
  const RegisterHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final iconColor = Theme.of(context).colorScheme.onSurface;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
       Image.asset(
  Theme.of(context).brightness == Brightness.dark
      ? "assets/images/fitmate360.png"
      : "assets/images/logo_light.png",
  height: 60,
),
        Row(
          children: [
            const LanguageToggleButton(),
            IconButton(
              onPressed: () => themeProvider.toggleTheme(),
              icon: Icon(
                themeProvider.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: iconColor,
              ),
            ),
            // IconButton(
            //   onPressed: () {},
            //   icon: Icon(Icons.notifications_none, color: iconColor),
            // ),
          ],
        ),
      ],
    );
  }
}

/// Icon + title block used on Physical Stats, Fitness Level, Workout Preferences.
class RegisterStepTitle extends StatelessWidget {
  final String iconpath;
  final String title;
  final String? subtitle;

  const RegisterStepTitle({
    super.key,
    required this.iconpath,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       SvgPicture.asset(iconpath),
        const SizedBox(height: 8),
        Text(context.tr(title), style: AppTextStyles.h2),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(context.tr(subtitle!), style: AppTextStyles.bodySmall),
        ],
      ],
    );
  }
}

/// Plain text label above a field (e.g. "Date Of Birth", "Gender").
class RegisterFieldLabel extends StatelessWidget {
  final String label;
  const RegisterFieldLabel(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(context.tr(label), style: AppTextStyles.bodyMedium);
  }
}
