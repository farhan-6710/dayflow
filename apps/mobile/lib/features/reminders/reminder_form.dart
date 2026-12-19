import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_off_field.dart';
import 'package:dayflow/features/reminders/repeat_days_field.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/picker_fields.dart';
import 'package:dayflow/widgets/sheet_form.dart';

/// Adds a reminder, or edits [reminder]: title, description, time, repeat days, and
/// "Turn off for now" with an optional end date, as on web.
class ReminderForm extends StatefulWidget {
  const ReminderForm({super.key, this.reminder});

  final Reminder? reminder;

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  late final _title = TextEditingController(text: widget.reminder?.title);
  late final _description = TextEditingController(
    text: widget.reminder?.description,
  );
  late final _time = TextEditingController(
    text: widget.reminder?.time ?? '9:00 AM',
  );
  late List<bool> _days = widget.reminder?.days ?? List.filled(7, true);
  late bool _isOff = widget.reminder?.isDisabled ?? false;
  late DateTime? _offUntil = widget.reminder?.disabledUntil;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final reminders = AppDataScope.of(context).reminders;
    final isNew = widget.reminder == null;
    final reminder = Reminder(
      id: widget.reminder?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      time: _time.text,
      days: _days,
      isDisabled: _isOff,
      disabledUntil: _isOff ? _offUntil : null,
    );
    await (isNew ? createReminder(reminder) : updateReminder(reminder));
    await reminders.load();
    return isNew ? 'Reminder added' : 'Reminder updated';
  }

  @override
  Widget build(BuildContext context) {
    return SheetForm(
      onSave: _save,
      fields: [
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        AppTextField(label: 'Description (optional)', controller: _description),
        TimeField(label: 'Time', controller: _time),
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
