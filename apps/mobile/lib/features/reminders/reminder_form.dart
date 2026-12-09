import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/dummy_data/dummy_reminders.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/features/reminders/weekday_chips.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// New or edit reminder: title, description, time and repeat days.
class ReminderForm extends StatefulWidget {
  const ReminderForm({super.key, this.initial});

  /// The reminder being edited, or null for a new one.
  final Reminder? initial;

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  late final _time = TextEditingController(
    text: widget.initial?.time ?? '9:00 AM',
  );
  late List<bool> _days = widget.initial?.days ?? List.filled(7, true);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeText.parse(_time.text) ?? TimeOfDay.now(),
    );
    if (picked != null) _time.text = TimeText.format(picked);
  }

  Reminder _build() => Reminder(
    id: widget.initial?.id ?? ListStore.newId(),
    title: _title.text.trim(),
    description: _description.text.trim(),
    time: _time.text,
    icon: widget.initial?.icon ?? DummyReminders.newIcon,
    iconTurns: widget.initial?.iconTurns ?? 0,
    days: _days,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SheetForm<Reminder>(
      onSave: _build,
      fields: [
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        AppTextField(label: 'Description (optional)', controller: _description),
        AppTextField(
          label: 'Time',
          controller: _time,
          readOnly: true,
          onTap: _pickTime,
          suffix: const Icon(Icons.schedule_rounded),
        ),
        // A FormField, so "no day chosen" fails Save like any other field.
        FormField<List<bool>>(
          initialValue: _days,
          validator: (_) =>
              _days.contains(true) ? null : 'Choose at least one day',
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.sm,
            children: [
              Text(
                'Repeat on',
                style: AppTextStyles.label.copyWith(color: palette.foreground),
              ),
              WeekdayChips(
                days: _days,
                onChanged: (days) {
                  setState(() => _days = days);
                  field.didChange(days);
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
      ],
    );
  }
}
