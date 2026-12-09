import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// A label above a dropdown, matching `AppTextField`. Each option is a
/// value and its label. A null [onChanged] locks the choice.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final onChanged = this.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.sm,
      children: [
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: palette.foreground),
        ),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: palette.card,
          style: AppTextStyles.body.copyWith(color: palette.foreground),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.md),
          ),
          items: [
            for (final (option, text) in options)
              DropdownMenuItem(
                value: option,
                child: Text(text, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (picked) => onChanged(picked as T),
        ),
      ],
    );
  }
}
