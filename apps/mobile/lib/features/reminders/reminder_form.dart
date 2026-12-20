import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_off_field.dart';
import 'package:dayflow/features/reminders/reminder_when_field.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/picker_fields.dart';
import 'package:dayflow/widgets/sheet_form.dart';

/// Adds a reminder, or edits [reminder], as on web. It repeats on weekdays and can
/// be turned off for now, or it rings once on a date.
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
  late DateTime? _date = widget.reminder?.remindOn;
  late bool _isOnce = _date != null;
  late List<bool> _days = widget.reminder == null || _isOnce
      ? List.filled(7, true)
      : widget.reminder!.days;
  late bool _isOff = widget.reminder?.isDisabled ?? false;
  late DateTime? _offUntil = widget.reminder?.disabledUntil;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _time.dispose();
    super.dispose();
  }

  /// What the fields say now.
  Reminder get _filled => Reminder(
    id: widget.reminder?.id ?? '',
    title: _title.text.trim(),
    description: _description.text.trim(),
    time: _time.text,
    days: _isOnce ? List.filled(7, false) : _days,
    remindOn: _isOnce ? _date : null,
    isDisabled: _isOff && !_isOnce,
    disabledUntil: _isOff && !_isOnce ? _offUntil : null,
  );

  /// Only the phone knows the user's time, so the server can't check this.
  String? _checkTime(String? _) =>
      _isOnce && _date != null && _filled.firstAlerts(DateTime.now()).isEmpty
      ? 'This time has already passed'
      : null;

  Future<String> _save() async {
    final reminders = AppDataScope.of(context).reminders;
    final isNew = widget.reminder == null;
    final reminder = _filled;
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
        ReminderWhenField(
          isOnce: _isOnce,
          date: _date,
          days: _days,
          onKind: (isOnce) => setState(() => _isOnce = isOnce),
          onDate: (date) => _date = date,
          onDays: (days) => setState(() => _days = days),
        ),
        TimeField(label: 'Time', controller: _time, validator: _checkTime),
        if (!_isOnce)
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
