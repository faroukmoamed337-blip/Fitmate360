import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';

/// Section header with optional 'View All' action.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(context.tr(title), style: AppTextStyles.bodySmall),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              context.tr(actionLabel!),
              style: AppTextStyles.bodyLarge
                  .copyWith(color: AppColors.primary),
            ),
          ),
      ],
    );
  }
}
