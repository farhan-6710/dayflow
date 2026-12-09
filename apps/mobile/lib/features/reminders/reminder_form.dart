import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/features/reminders/reminder_off_field.dart';
import 'package:dayflow/features/reminders/repeat_days_field.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// New or edit reminder: title, description, time, repeat days, and
/// "Turn off for now" with an optional end date, as on web.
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
  late bool _isOff = widget.initial?.isDisabled ?? false;
  late DateTime? _offUntil = widget.initial?.disabledUntil;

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
    icon: widget.initial?.icon ?? Reminder.defaultIcon,
    iconTurns: widget.initial?.iconTurns ?? 0,
    days: _days,
    isDisabled: _isOff,
    disabledUntil: _isOff ? _offUntil : null,
  );

  @override
  Widget build(BuildContext context) {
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
        RepeatDaysField(
          days: _days,
          onChanged: (days) => setState(() => _days = days),
        ),
        ReminderOffField(
          isOff: _isOff,
          until: _offUntil,
          onChanged: (isOff, until) => setState(() {
            _isOff = isOff;
            _offUntil = until;
          }),
        ),
      ],
    );
  }
}
