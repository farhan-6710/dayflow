import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_text_field.dart';

/// "Turn off for now", and when on, an optional "Off until" date, as on web.
/// No date means off until the user turns it back on.
class ReminderOffField extends StatefulWidget {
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
  State<ReminderOffField> createState() => _ReminderOffFieldState();
}

class _ReminderOffFieldState extends State<ReminderOffField> {
  late final _dateText = TextEditingController(text: _text(widget.until));

  static String _text(DateTime? date) =>
      date == null ? '' : DateFormatters.fullDay(date);

  @override
  void didUpdateWidget(ReminderOffField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _dateText.text = _text(widget.until);
  }

  @override
  void dispose() {
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final until = widget.until;
    final picked = await showDatePicker(
      context: context,
      // A date already past can't start the picker.
      initialDate: until != null && until.isAfter(today) ? until : today,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) widget.onChanged(true, picked);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final date = widget.until;
    return Column(
      spacing: AppSpace.sm,
      children: [
        SwitchListTile(
          value: widget.isOff,
          onChanged: (value) => widget.onChanged(value, value ? date : null),
          contentPadding: EdgeInsets.zero,
          activeThumbColor: palette.primaryForeground,
          activeTrackColor: palette.primary,
          title: Text(
            'Turn off for now',
            style: AppTextStyles.body.copyWith(color: palette.foreground),
          ),
        ),
        if (widget.isOff)
          AppTextField(
            label: 'Off until (optional)',
            hint: 'Until you turn it back on',
            controller: _dateText,
            readOnly: true,
            onTap: () => _pickDate(context),
            suffix: date == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(
                    tooltip: 'Clear date',
                    onPressed: () => widget.onChanged(true, null),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
      ],
    );
  }
}
