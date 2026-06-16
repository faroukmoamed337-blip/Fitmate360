import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';

/// Date of Birth split input: [MM] [DD] [YYYY]
class DobInputField extends StatelessWidget {
  final TextEditingController mmController;
  final TextEditingController ddController;
  final TextEditingController yyyyController;

  const DobInputField({
    super.key,
    required this.mmController,
    required this.ddController,
    required this.yyyyController,
  });

  Widget _box(BuildContext context, TextEditingController ctrl, String hint, int maxLen) {
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: maxLen,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: AppTextStyles.bodyMedium.copyWith(color: colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodyMedium.copyWith(color: colorScheme.onSurfaceVariant),
            border: InputBorder.none,
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _box(context, mmController, context.tr('MM'), 2),
        const SizedBox(width: 8),
        _box(context, ddController, context.tr('DD'), 2),
        const SizedBox(width: 8),
        _box(context, yyyyController, context.tr('YYYY'), 4),
      ],
    );
  }
}
