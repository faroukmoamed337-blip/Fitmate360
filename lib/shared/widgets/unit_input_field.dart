import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/localization/app_localizations.dart';

/// A text input paired with a unit dropdown on the right.
/// Integrates with Flutter's [Form] validation via [TextFormField].
/// Matches the Physical Stats design: [TextField | Unit ▾]
class UnitInputField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final String unitValue;
  final List<String> unitOptions;
  final ValueChanged<String?> onUnitChanged;
  final String? Function(String?)? validator;

  const UnitInputField({
    super.key,
    required this.hintText,
    required this.unitValue,
    required this.unitOptions,
    required this.onUnitChanged,
    this.controller,
    this.keyboardType = TextInputType.number,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Text Input (TextFormField for Form validation) ────────────
            Expanded(
              child: SizedBox(
                height: 56,
                child: TextFormField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: AppTextStyles.bodyMedium.copyWith(color: colorScheme.onSurface),
                  validator: validator,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: InputDecoration(
                    hintText: context.tr(hintText),
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    fillColor: colorScheme.surface,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 18),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(12),
                      ),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(12),
                      ),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(12),
                      ),
                      borderSide:
                          BorderSide(color: colorScheme.primary, width: 2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(12),
                      ),
                      borderSide:
                          BorderSide(color: colorScheme.error, width: 1.5),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(12),
                      ),
                      borderSide:
                          BorderSide(color: colorScheme.error, width: 2),
                    ),
                    // Hide the default error text — Form shows it below
                    errorStyle: const TextStyle(height: 0, fontSize: 0),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // ── Unit Dropdown ─────────────────────────────────────────────
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.15),
                  width: 1,
                ),
                borderRadius: const BorderRadius.all(
                  Radius.circular(12),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: unitValue,
                  dropdownColor: colorScheme.surface,
                  icon: Icon(Icons.keyboard_arrow_down_rounded,
                      color: colorScheme.onSurfaceVariant, size: 20),
                  style: AppTextStyles.bodyMedium.copyWith(color: colorScheme.onSurface),
                  items: unitOptions
                      .map((u) => DropdownMenuItem(value: u, child: Text(context.tr(u))))
                      .toList(),
                  onChanged: onUnitChanged,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
