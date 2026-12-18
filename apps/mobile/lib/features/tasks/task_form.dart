import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/picker_fields.dart';

/// New or edit task: title, day, start time and status. A task lasts an
/// hour, as on web, so there is no end time to set. An empty time is saved
/// as no time.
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
    text: widget.initial == null ? '9:00 AM' : widget.initial?.start,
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
    _dateText.dispose();
    super.dispose();
  }

  Task _build() => Task(
    id: widget.initial?.id ?? '',
    title: _title.text.trim(),
    date: DateFormatters.dayOf(_date),
    start: _start.text.isEmpty ? null : _start.text,
    status: _status,
    description: widget.initial?.description,
    priority: widget.initial?.priority ?? 'medium',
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
        TimeField(label: 'Time', controller: _start),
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
