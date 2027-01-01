import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/forms/app_dropdown_field.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/picker_fields.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:material_ui/material_ui.dart';

/// Adds a task, or edits [task]: title, project, day, start time and status.
/// A task lasts an hour, as on web, so there is no end time to set.
class TaskForm extends StatefulWidget {
  const TaskForm({super.key, this.task, required this.day, this.projectId});

  final Task? task;

  /// The day a new task starts on: the day selected in the calendar.
  final DateTime day;

  /// The project of a new task, or null for a personal one.
  final String? projectId;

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
  late String? _projectId = widget.task == null
      ? widget.projectId
      : widget.task?.projectId;

  @override
  void dispose() {
    _title.dispose();
    _start.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final data = AppDataScope.of(context);
    final isNew = widget.task == null;
    final task = Task(
      id: widget.task?.id ?? '',
      title: _title.text.trim(),
      date: _date,
      start: _start.text.isEmpty ? null : _start.text,
      status: _status,
      description: widget.task?.description,
      priority: widget.task?.priority ?? 'medium',
      projectId: _projectId,
    );
    if (isNew) {
      await createTask(task);
    } else {
      await updateTask(task);
    }
    await data.loadTasks();
    return isNew ? 'Task added' : 'Task updated';
  }

  @override
  Widget build(BuildContext context) {
    final projects = AppDataScope.of(context).projects;
    final task = widget.task;
    return SheetForm(
      onSave: _save,
      fields: [
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        LoadView(
          queries: [projects],
          builder: (context) => AppDropdownField<String?>(
            label: 'Project',
            value: _projectId,
            options: [
              (null, 'Personal (no project)'),
              // Inactive projects take no new work, but a task keeps its own
              for (final project in projects.data!)
                if (project.isActive || project.id == _projectId)
                  (project.id, '${project.name} · ${project.clientName}'),
              // Made on the web after the app loaded its projects
              if (task?.projectId case final id?
                  when projects.data!.every((project) => project.id != id))
                (id, task!.projectName!),
            ],
            onChanged: (id) => setState(() => _projectId = id),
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
