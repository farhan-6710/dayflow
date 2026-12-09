import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/picker_fields.dart';

/// New or edit task: title, day, start and end time, and status.
class TaskForm extends StatefulWidget {
  const TaskForm({super.key, this.initial, required this.day});

  /// The task being edited, or null for a new one.
  final Task? initial;

  /// The day a new task starts on: the day selected in the calendar.
  final DateTime day;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _start = TextEditingController(
    text: widget.initial?.start ?? '9:00 AM',
  );
  late final _end = TextEditingController(
    text: widget.initial?.end ?? '10:00 AM',
  );
  late DateTime _date = widget.initial?.date ?? widget.day;
  late final _dateText = TextEditingController(
    text: DateFormatters.fullDay(_date),
  );
  late TaskStatus _status = widget.initial?.status ?? TaskStatus.todo;

  @override
  void dispose() {
    _title.dispose();
    _start.dispose();
    _end.dispose();
    _dateText.dispose();
    super.dispose();
  }

  String? _validateEnd(String? end) =>
      TimeText.minutesOf(end ?? '') > TimeText.minutesOf(_start.text)
      ? null
      : 'End must be after start';

  Task _build() => Task(
    id: widget.initial?.id ?? ListStore.newId(),
    title: _title.text.trim(),
    date: DateFormatters.dayOf(_date),
    start: _start.text,
    end: _end.text,
    status: _status,
  );

  @override
  Widget build(BuildContext context) {
    return SheetForm<Task>(
      onSave: _build,
      fields: [
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        DateField(
          label: 'Date',
          date: _date,
          controller: _dateText,
          onChanged: (date) => _date = date,
        ),
        TimeField(label: 'Start time', controller: _start),
        TimeField(label: 'End time', controller: _end, validator: _validateEnd),
        AppDropdownField<TaskStatus>(
          label: 'Status',
          value: _status,
          options: [for (final s in TaskStatus.values) (s, s.label)],
          onChanged: (status) => setState(() => _status = status),
        ),
      ],
    );
  }
}
