import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/forms/date_field.dart';
import 'package:material_ui/material_ui.dart';

/// "Turn off for now", and when on, an optional "Off until" date, as on web.
/// No date means off until the user turns it back on.
class ReminderOffField extends StatelessWidget {
  const ReminderOffField({
    super.key,
    required this.isOff,
    required this.until,
    required this.onChanged,
  });

  final bool isOff;
  final DateTime? until;

  /// Called with the new switch value and date.
  final void Function(bool isOff, DateTime? until) onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      spacing: AppSpace.sm,
      children: [
        SwitchListTile(
          value: isOff,
          onChanged: (value) => onChanged(value, value ? until : null),
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Turn off for now',
            style: AppTextStyles.body.copyWith(color: palette.foreground),
          ),
        ),
        if (isOff)
          DateField(
            label: 'Off until (optional)',
            hint: 'Until you turn it back on',
            date: until,
            firstDate: DateUtils.dateOnly(DateTime.now()),
            onChanged: (date) => onChanged(true, date),
            onClear: () => onChanged(true, null),
          ),
      ],
    );
  }
}
