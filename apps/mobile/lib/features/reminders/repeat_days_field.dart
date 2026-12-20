import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/reminders/weekday_chips.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// "Repeat on" with the seven day chips. A form field, so "no day chosen"
/// fails Save like any other field.
class RepeatDaysField extends StatelessWidget {
  const RepeatDaysField({
    super.key,
    required this.days,
    required this.onChanged,
    this.label = 'Repeat on',
  });

  final String label;

  /// Which days repeat, Monday first.
  final List<bool> days;
  final ValueChanged<List<bool>> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FormField<List<bool>>(
      initialValue: days,
      // The field's own value: it changes before this widget rebuilds.
      validator: (value) =>
          (value ?? days).contains(true) ? null : 'Choose at least one day',
      // Full width, so the label and chips line up with the other fields.
      builder: (field) => SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.sm,
          children: [
            Text(
              label,
              style: AppTextStyles.label.copyWith(color: palette.foreground),
            ),
            WeekdayChips(
              days: days,
              onChanged: (picked) {
                onChanged(picked);
                field.didChange(picked);
              },
            ),
            if (field.hasError)
              Text(
                field.errorText!,
                style: AppTextStyles.caption.copyWith(
                  color: palette.destructive,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
