import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';

/// Bottom nav row: [Back] on the left, [Next] on the right.
/// Matches the exact button style from login_screen.dart.
class RegisterNavRow extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onNext;
  final String nextLabel;
  final bool isLoading;

  const RegisterNavRow({
    super.key,
    required this.onBack,
    required this.onNext,
    this.nextLabel = 'Next',
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // ── Back ──────────────────────────────────────────────────────────
        TextButton(
          onPressed: onBack,
          style: TextButton.styleFrom(
            backgroundColor: isDark
                ? AppColors.surface
                : colorScheme.primary.withValues(alpha: 0.12),
            fixedSize: const Size(100, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            context.tr('Back'),
            style: TextStyle(
              color: isDark ? Colors.white : colorScheme.primary,
            ),
          ),
        ),

        // ── Next ──────────────────────────────────────────────────────────
        SizedBox(
          width: 100,
          height: 50,
          child: ElevatedButton(
            onPressed: isLoading ? null : onNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : Text(context.tr(nextLabel),
                    style: const TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
