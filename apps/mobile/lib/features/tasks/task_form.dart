import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/picker_fields.dart';
import 'package:dayflow/widgets/sheet_form.dart';

/// Adds a task, or edits [task]: title, client, day, start time and status.
/// A task lasts an hour, as on web, so there is no end time to set.
class TaskForm extends StatefulWidget {
  const TaskForm({super.key, this.task, required this.day, this.clientId});

  final Task? task;

  /// The day a new task starts on: the day selected in the calendar.
  final DateTime day;

  /// The client of a new task: the one the calendar is filtered by.
  final String? clientId;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  late final _title = TextEditingController(text: widget.task?.title);
  late final _start = TextEditingController(
    text: widget.task == null ? '9:00 AM' : widget.task?.start,
  );
  late DateTime _date = widget.task?.date ?? widget.day;
  late final _dateText = TextEditingController(
    text: DateFormatters.fullDay(_date),
  );
  late TaskStatus _status = widget.task?.status ?? TaskStatus.todo;
  late String? _clientId = widget.task == null
      ? widget.clientId
      : widget.task?.clientId;

  @override
  void dispose() {
    _title.dispose();
    _start.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final tasks = AppDataScope.of(context).tasks;
    final isNew = widget.task == null;
    final task = Task(
      id: widget.task?.id ?? '',
      title: _title.text.trim(),
      date: _date,
      start: _start.text.isEmpty ? null : _start.text,
      status: _status,
      description: widget.task?.description,
      priority: widget.task?.priority ?? 'medium',
      clientId: _clientId,
    );
    await (isNew ? createTask(task) : updateTask(task));
    await tasks.load();
    return isNew ? 'Task added' : 'Task updated';
  }

  @override
  Widget build(BuildContext context) {
    final clients = AppDataScope.of(context).clients;
    return SheetForm(
      onSave: _save,
      fields: [
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        LoadView(
          queries: [clients],
          builder: (context) => AppDropdownField<String?>(
            label: 'Client',
            value: _clientId,
            options: [
              (null, 'No client'),
              // Inactive clients take no new work, but a task keeps its own
              for (final client in clients.data!)
                if (client.isActive || client.id == _clientId)
                  (client.id, client.company),
            ],
            onChanged: (clientId) => setState(() => _clientId = clientId),
          ),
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
