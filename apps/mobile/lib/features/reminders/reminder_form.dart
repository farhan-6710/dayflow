import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_off_field.dart';
import 'package:dayflow/features/reminders/reminder_repeat.dart';
import 'package:dayflow/features/reminders/reminder_when_field.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/forms/time_field.dart';
import 'package:material_ui/material_ui.dart';

/// Adds a reminder, or edits [reminder]: when it rings, then how often. One
/// that repeats can be turned off for now; one for a single date can't.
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
  late ReminderRepeat _repeat = ReminderRepeat.of(widget.reminder);

  bool get _isOnce => _repeat == ReminderRepeat.once;

  /// The custom days. They start as the saved ones, or every day.
  late List<bool> _days = _savedDays ?? List.filled(7, true);
  late bool _isOff = widget.reminder?.isDisabled ?? false;
  late DateTime? _offUntil = widget.reminder?.disabledUntil;

  /// Null for a new reminder, or one that rings once and has no days.
  List<bool>? get _savedDays {
    final days = widget.reminder?.days;
    return days != null && days.contains(true) ? days : null;
  }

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
    days: _repeat.days(_days),
    remindOn: _isOnce ? _date : null,
    isDisabled: _isOff && !_isOnce,
    disabledUntil: _isOff && !_isOnce ? _offUntil : null,
  );

  /// Only the phone knows the user's time, so the server can't check this.
  String? _checkTime(String? _) {
    if (!_isOnce || _date == null) return null;
    final hasPassed = _filled.firstAlerts(DateTime.now()).isEmpty;
    return hasPassed ? 'This time has already passed' : null;
  }

  Future<String> _save() async {
    final reminders = AppDataScope.of(context).reminders;
    final isNew = widget.reminder == null;
    final reminder = _filled;
    if (isNew) {
      await createReminder(reminder);
    } else {
      await updateReminder(reminder);
    }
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
        TimeField(label: 'Time', controller: _time, validator: _checkTime),
        ReminderWhenField(
          repeat: _repeat,
          date: _date,
          days: _days,
          onRepeat: (repeat) => setState(() => _repeat = repeat),
          onDate: (date) => setState(() => _date = date),
          onDays: (days) => setState(() => _days = days),
        ),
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
